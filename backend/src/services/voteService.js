const crypto = require('crypto');
const voteRepository = require('../repositories/voteRepository');
const electionRepository = require('../repositories/electionRepository');
const authRepository = require('../repositories/authRepository');
const registryService = require('./registryService');
const adminRepository = require('../repositories/adminRepository');
const mongoose = require('mongoose');
const blockchainService = require('./blockchainService');
const AppError = require('../utils/AppError');
const { GENESIS_HASH } = require('../models/Vote');
const { ELECTION_PHASES } = require('../models/Election');
const {
  ROLES,
  APPROVAL_STATUSES,
  VERIFICATION_STATUSES,
} = require('../models/User');

const ADMIN_ROLES = [ROLES.ADMIN, ROLES.SUPER_ADMIN];
const RESULT_PHASES = [ELECTION_PHASES.ENDED, ELECTION_PHASES.CLOSED];
const MAX_APPEND_ATTEMPTS = 25;
const RETRY_INTERVAL_MS = 30 * 1000;
const RETRY_BATCH = 20;
const STUCK_AFTER_MS = 2 * 60 * 1000;

/**
 * Business logic for casting votes and reading results.
 */
class VoteService {
  /**
   * Casts the authenticated voter's single vote in an active election.
   * @param {string} electionId
   * @param {string} voterId
   * @param {string} candidateId
   * @returns {Promise<object>} receipt
   */
  async castVote(electionId, voterId, candidateId) {
    const voter = await authRepository.findById(voterId);

    if (!voter) {
      throw new AppError('User not found', 404);
    }

    if (
      voter.role !== ROLES.VOTER ||
      voter.approvalStatus !== APPROVAL_STATUSES.APPROVED ||
      voter.verificationStatus !== VERIFICATION_STATUSES.VERIFIED
    ) {
      throw new AppError('Only verified and approved voters can vote', 403);
    }

    const election = await electionRepository.findById(electionId);

    if (!election || election.status === 'draft') {
      throw new AppError('Election not found', 404);
    }

    if (election.phase !== ELECTION_PHASES.ACTIVE) {
      throw new AppError('Voting is not open for this election', 409);
    }

    const candidate = election.candidates.id(candidateId);

    if (!candidate) {
      throw new AppError('Candidate not found', 404);
    }

    // Elections limited to some voter-list groups: the voter must be in one.
    if (
      !registryService.isEligible(
        election.eligibleGroups,
        await registryService.groupsOfEntry(voter.registryId),
      )
    ) {
      throw new AppError('You are not eligible to vote in this election', 403);
    }

    if (await voteRepository.findByElectionAndVoter(electionId, voterId)) {
      throw new AppError('You have already voted in this election', 409);
    }

    const vote = await this.appendToChain(electionId, voterId, candidateId);
    await this.recordOnBlockchain(vote);
    return toReceipt(vote, election);
  }

  /**
   * Writes a saved vote to Ethereum. The vote is already safely stored, so a
   * blockchain failure never fails the voter's request: the vote is left
   * 'pending' and can be pushed later with syncPending.
   * @param {import('mongoose').Document} vote
   * @param {{ quiet?: boolean }} [options] quiet: do not log failures (the
   *   retry loop reports them once per cycle)
   * @returns {Promise<string|null>} failure reason, or null on success
   */
  async recordOnBlockchain(vote, { quiet = false } = {}) {
    if (!blockchainService.enabled) return null;

    try {
      const { txHash, wait } = await this.sendVote(vote);
      blockchainService.noteSuccess();

      vote.chainStatus = 'submitted';
      vote.txHash = txHash;
      await vote.save();

      // Confirm in the background; the voter already has the txHash.
      wait()
        .then(async (blockNumber) => {
          if (blockNumber === null) {
            vote.chainStatus = 'pending';
            vote.txHash = undefined;
          } else {
            vote.chainStatus = 'confirmed';
            vote.blockNumber = blockNumber;
          }
          await vote.save();
        })
        .catch((error) => {
          console.error('[Blockchain] Confirmation failed:', error.shortMessage || error.message);
        });
      return null;
    } catch (error) {
      // The contract refuses a second vote per voter: this vote is already on
      // the chain (e.g. we missed the confirmation), so there is nothing to retry.
      const revertName = blockchainService.revertName(error);

      if (revertName === 'AlreadyVoted') {
        vote.chainStatus = 'confirmed';
        await vote.save();
        return null;
      }

      const reason = blockchainService.describeFailure(error);
      blockchainService.noteFailure(reason);
      if (!quiet) console.error('[Blockchain] Could not record vote:', reason);
      vote.chainStatus = 'pending';
      await vote.save();
      return reason;
    }
  }

  /**
   * Broadcasts the vote. When the election is not on the contract yet (it was
   * just published, or the contract is new) the relayer creates it first, so
   * nobody has to record elections by hand.
   */
  async sendVote(vote) {
    const send = () =>
      blockchainService.recordVote(vote.election, vote.candidateId, vote.voter);

    try {
      return await send();
    } catch (error) {
      if (blockchainService.revertName(error) !== 'ElectionNotFound') throw error;

      const election = await electionRepository.findById(vote.election);
      if (!election) throw error;

      await blockchainService.ensureElection(election);
      return send();
    }
  }

  /**
   * One pass of the background retry: settles votes whose transaction was
   * never confirmed, then sends votes that never reached the blockchain
   * (RPC outage, election not yet on-chain, ...).
   * @returns {Promise<{ sent: number, waiting: number, reason: string|null }>}
   */
  async retryPendingVotes() {
    const summary = { sent: 0, waiting: 0, reason: null };
    if (!blockchainService.enabled) return summary;

    const stuck = await voteRepository.findStuckSubmitted(
      new Date(Date.now() - STUCK_AFTER_MS),
      RETRY_BATCH,
    );

    for (const vote of stuck) {
      try {
        const status = vote.txHash
          ? await blockchainService.getTxStatus(vote.txHash)
          : { success: false };

        if (status.success) {
          vote.chainStatus = 'confirmed';
          vote.blockNumber = status.blockNumber;
        } else {
          // Reverted, dropped or never recorded: send it again from scratch.
          vote.chainStatus = 'pending';
          vote.txHash = undefined;
        }
        await vote.save();
      } catch (error) {
        // One bad vote must not block the others; it is retried next cycle.
        console.error('[Blockchain] Could not settle vote:', error.shortMessage || error.message);
      }
    }

    const pending = await voteRepository.findAllPending(RETRY_BATCH);

    for (const vote of pending) {
      const reason = await this.recordOnBlockchain(vote, { quiet: true });

      if (reason === null) {
        summary.sent += 1;
      } else {
        summary.waiting += 1;
        summary.reason = reason;
      }
    }

    return summary;
  }

  /**
   * Chain health for the admin panel: relayer balance, last error and how many
   * votes are still waiting to be written.
   * @returns {Promise<object>}
   */
  async blockchainHealth() {
    const health = await blockchainService.getHealth();
    if (!health.enabled) return health;
    return {
      ...health,
      pendingVotes: await voteRepository.countPending(),
      integrity: this.integrity,
    };
  }

  /** Result of the latest database-versus-blockchain check (see checkIntegrity). */
  integrity = { checkedAt: null, issues: [] };

  /**
   * Compares, for every published election, the votes in the database with the
   * votes the blockchain holds. A vote that was deleted from the database still
   * counts on the blockchain, so "blockchain has more" means votes went missing.
   * Runs by itself on a timer; the admin panel shows the result on every page.
   * @returns {Promise<object>}
   */
  async checkIntegrity() {
    if (!blockchainService.enabled) return this.integrity;

    const elections = await electionRepository.findPublished();
    const databaseCounts = await this.countsByElection();
    const issues = [];

    for (const election of elections) {
      try {
        const onChain = await blockchainService.getChainTotal(String(election._id));
        const inDatabase = databaseCounts.get(String(election._id)) || 0;

        if (onChain > inDatabase) {
          issues.push({
            electionId: String(election._id),
            title: election.title,
            onChain,
            inDatabase,
            missing: onChain - inDatabase,
          });
        } else if (onChain > 0) {
          // Same total, but a vote may have been swapped for another candidate
          // (deleted, then cast again: the blockchain refuses the second one).
          const perCandidate = new Map(
            (await voteRepository.countByCandidate(election._id)).map((row) => [String(row._id), row.count]),
          );
          const tallies = await blockchainService.getTallies(
            String(election._id),
            election.candidates.map((candidate) => String(candidate._id)),
          );
          const missing = election.candidates.reduce((sum, candidate) => {
            const id = String(candidate._id);
            return sum + Math.max(0, (tallies.byCandidate[id] ?? 0) - (perCandidate.get(id) || 0));
          }, 0);

          if (tallies.exists && missing > 0) {
            issues.push({
              electionId: String(election._id),
              title: election.title,
              onChain,
              inDatabase,
              missing,
            });
          }
        }
      } catch (error) {
        // One unreadable election must not hide the others; it is checked again next time.
        console.error(`[Integrity] Could not check "${election.title}": ${error.shortMessage || error.message}`);
      }
    }

    this.integrity = { checkedAt: new Date(), issues };

    if (issues.length) {
      console.error(
        `[Integrity] Votes are missing from the database: ${issues
          .map((issue) => `${issue.title} (blockchain ${issue.onChain}, database ${issue.inDatabase})`)
          .join('; ')}`,
      );
    }

    return this.integrity;
  }

  /**
   * Starts the periodic integrity check (first run shortly after boot).
   * @returns {() => void} stop function
   */
  startIntegrityMonitor(everyMs = 5 * 60 * 1000) {
    if (!blockchainService.enabled) return () => {};

    let running = false;
    const run = async () => {
      if (running) return;
      running = true;
      try {
        await this.checkIntegrity();
      } catch (error) {
        console.error('[Integrity] Check failed:', error.shortMessage || error.message);
      } finally {
        running = false;
      }
    };

    const first = setTimeout(run, 20 * 1000);
    const timer = setInterval(run, everyMs);
    first.unref();
    timer.unref();
    return () => {
      clearTimeout(first);
      clearInterval(timer);
    };
  }

  /**
   * Starts the background retry. Safe to call once at boot; cycles never
   * overlap and a failing cycle never stops the loop.
   * @returns {() => void} stop function
   */
  startBlockchainRetry() {
    if (!blockchainService.enabled) return () => {};

    let running = false;
    const timer = setInterval(async () => {
      if (running) return;
      running = true;

      try {
        const { sent, waiting, reason } = await this.retryPendingVotes();
        if (sent) console.log(`[Blockchain] Retry sent ${sent} pending vote(s) to the chain`);
        if (waiting) console.warn(`[Blockchain] ${waiting} vote(s) still pending: ${reason}`);
      } catch (error) {
        console.error('[Blockchain] Retry failed:', error.shortMessage || error.message);
      } finally {
        running = false;
      }
    }, RETRY_INTERVAL_MS);

    timer.unref();
    return () => clearInterval(timer);
  }

  /**
   * Pushes votes that never reached the blockchain (RPC down, election not
   * yet created on-chain, ...). Safe to run repeatedly.
   * @param {string} electionId
   * @returns {Promise<{ attempted: number, submitted: number, failed: number }>}
   */
  async syncPending(electionId) {
    if (!blockchainService.enabled) {
      throw new AppError('Blockchain is not configured on the server', 409);
    }

    const pending = await voteRepository.findPending(electionId);
    let submitted = 0;

    for (const vote of pending) {
      await this.recordOnBlockchain(vote);
      if (vote.chainStatus !== 'pending') submitted += 1;
    }

    return { attempted: pending.length, submitted, failed: pending.length - submitted };
  }

  /**
   * Returns the voter's receipt for an election.
   * @param {string} electionId
   * @param {string} voterId
   * @returns {Promise<object>}
   */
  async getMyReceipt(electionId, voterId) {
    const vote = await voteRepository.findByElectionAndVoter(electionId, voterId);

    if (!vote) {
      throw new AppError('You have not voted in this election', 404);
    }

    const election = await electionRepository.findById(electionId);
    return toReceipt(vote, election);
  }

  /**
   * Election ids the voter has already voted in.
   * @param {string} voterId
   * @returns {Promise<Set<string>>}
   */
  async votedElectionIds(voterId) {
    const votes = await voteRepository.findByVoter(voterId);
    return new Set(votes.map((vote) => vote.election.toString()));
  }

  /**
   * Vote counts per election id.
   * @returns {Promise<Map<string, number>>}
   */
  async countsByElection() {
    const rows = await voteRepository.countByElection();
    return new Map(rows.map((row) => [row._id.toString(), row.count]));
  }

  /**
   * @returns {Promise<number>}
   */
  async totalVotes() {
    return voteRepository.countAll();
  }

  /**
   * Per-candidate results. Admins can always see them; voters only after
   * voting has ended.
   * @param {string} electionId
   * @param {string} role
   * @returns {Promise<object>}
   */
  async getResults(electionId, role) {
    const election = await electionRepository.findById(electionId);
    const isAdmin = ADMIN_ROLES.includes(role);

    if (!election || (!isAdmin && election.status === 'draft')) {
      throw new AppError('Election not found', 404);
    }

    if (!isAdmin && !RESULT_PHASES.includes(election.phase)) {
      throw new AppError('Results are available after voting ends', 403);
    }

    const counts = new Map(
      (await voteRepository.countByCandidate(electionId)).map((row) => [
        row._id.toString(),
        row.count,
      ]),
    );
    const totalVotes = [...counts.values()].reduce((sum, n) => sum + n, 0);

    const candidates = election.candidates
      .map((candidate) => {
        const votes = counts.get(candidate._id.toString()) || 0;
        return {
          candidateId: candidate._id,
          name: candidate.name,
          party: candidate.party || null,
          votes,
          percentage: totalVotes ? Math.round((votes / totalVotes) * 1000) / 10 : 0,
        };
      })
      .sort((a, b) => b.votes - a.votes);

    const results = {
      electionId: election._id,
      title: election.title,
      phase: election.phase,
      totalVotes,
      candidates,
    };

    if (isAdmin) {
      results.ledger = await this.verifyLedger(electionId);
      results.blockchain = await this.compareWithBlockchain(election, counts);
    }

    return results;
  }

  /**
   * Checks the database against the blockchain. A vote that was deleted from
   * the database still counts on the blockchain, so the chain having MORE votes
   * than the database means records are missing.
   * @param {import('mongoose').Document} election
   * @param {Map<string, number>} counts database votes per candidate id
   * @returns {Promise<object>}
   */
  async compareWithBlockchain(election, counts) {
    if (!blockchainService.enabled) return { enabled: false };

    try {
      const ids = election.candidates.map((candidate) => String(candidate._id));
      const chain = await blockchainService.getTallies(String(election._id), ids);

      if (!chain.exists) return { enabled: true, recorded: false };

      const dbTotal = [...counts.values()].reduce((sum, n) => sum + n, 0);
      const missing = Math.max(0, chain.totalVotes - dbTotal);
      const candidates = election.candidates.map((candidate) => {
        const id = String(candidate._id);
        const onChain = chain.byCandidate[id] ?? 0;
        const inDatabase = counts.get(id) || 0;
        return { candidateId: id, onChain, inDatabase, missing: Math.max(0, onChain - inDatabase) };
      });

      return {
        enabled: true,
        recorded: true,
        onChainTotal: chain.totalVotes,
        databaseTotal: dbTotal,
        missing,
        // Fewer votes in the database than on the blockchain: tampering or loss.
        matches: missing === 0 && candidates.every((entry) => entry.missing === 0),
        candidates,
      };
    } catch (error) {
      return { enabled: true, unavailable: true };
    }
  }

  /**
   * Rebuilds an election's votes from the blockchain, for when votes were lost
   * from the database. The blockchain holds, for every vote, a hash of the voter
   * and of the candidate: matching those hashes to the voters and candidates
   * that still exist gives the votes back.
   *
   * Votes that are in the database but not yet on the blockchain are kept.
   * Receipt hashes are new (the blockchain's timestamp replaces the original
   * cast time), the transaction hashes are the real ones.
   * @param {string} electionId
   * @returns {Promise<object>} summary
   */
  async restoreFromBlockchain(electionId) {
    if (!blockchainService.enabled) {
      throw new AppError('Blockchain is not configured on the server', 409);
    }

    const election = await electionRepository.findById(electionId);
    if (!election || election.status === 'draft') {
      throw new AppError('Election not found', 404);
    }

    const events = await blockchainService.getVoteEvents(electionId, election.createdAt);
    const existing = await voteRepository.findChain(electionId);

    const candidateByHash = new Map(
      election.candidates.map((candidate) => [blockchainService.chainId(candidate._id), candidate._id]),
    );
    const voterIds = await adminRepository.findAllVoterIds();
    const voterByHash = new Map(
      voterIds.map((id) => [blockchainService.voterHash(id, electionId), id]),
    );

    const summary = { onChain: events.length, inDatabase: existing.length, restored: 0, unknownVoter: 0, unknownCandidate: 0, keptPending: 0 };

    if (events.length <= existing.filter((vote) => vote.txHash).length && existing.length >= events.length) {
      return { ...summary, message: 'Nothing to restore: the database already has every vote on the blockchain.' };
    }

    const fromChain = [];
    const seenVoters = new Set();
    for (const event of events) {
      const voter = voterByHash.get(event.voterHash);
      const candidate = candidateByHash.get(event.candidateHash);
      if (!voter) { summary.unknownVoter += 1; continue; }
      if (!candidate) { summary.unknownCandidate += 1; continue; }
      if (seenVoters.has(String(voter))) continue;
      seenVoters.add(String(voter));
      fromChain.push({ voter: String(voter), candidateId: String(candidate), castAt: event.castAt, txHash: event.txHash, blockNumber: event.blockNumber });
    }

    // Votes cast but not yet written to the blockchain stay, after the others.
    const pending = existing
      .filter((vote) => !seenVoters.has(String(vote.voter)))
      .map((vote) => ({
        voter: String(vote.voter),
        candidateId: String(vote.candidateId),
        castAt: vote.castAt,
        chainStatus: vote.chainStatus,
        txHash: vote.txHash,
        blockNumber: vote.blockNumber,
      }));
    summary.keptPending = pending.length;

    const docs = [];
    let previousHash = GENESIS_HASH;
    [...fromChain.map((vote) => ({ ...vote, chainStatus: 'confirmed' })), ...pending].forEach((vote, index) => {
      const sequence = index + 1;
      const receiptHash = computeHash({
        previousHash,
        electionId,
        voterId: vote.voter,
        candidateId: vote.candidateId,
        sequence,
        castAt: vote.castAt,
      });
      const doc = {
        _id: new mongoose.Types.ObjectId(),
        election: new mongoose.Types.ObjectId(String(electionId)),
        voter: new mongoose.Types.ObjectId(vote.voter),
        candidateId: new mongoose.Types.ObjectId(vote.candidateId),
        sequence,
        previousHash,
        receiptHash,
        castAt: new Date(vote.castAt),
        chainStatus: vote.chainStatus,
      };
      if (vote.txHash) doc.txHash = vote.txHash;
      if (vote.blockNumber) doc.blockNumber = vote.blockNumber;
      docs.push(doc);
      previousHash = receiptHash;
    });

    await voteRepository.replaceAllForElection(electionId, docs);
    summary.restored = fromChain.length;
    await this.checkIntegrity().catch(() => {});

    return { ...summary, message: `Restored ${fromChain.length} votes from the blockchain.` };
  }

  /**
   * Recomputes every hash in the election's chain.
   * @param {string} electionId
   * @returns {Promise<{ valid: boolean, length: number, latestHash: string|null, brokenAt: number|null }>}
   */
  async verifyLedger(electionId) {
    const chain = await voteRepository.findChain(electionId);
    let previousHash = GENESIS_HASH;

    for (let i = 0; i < chain.length; i += 1) {
      const vote = chain[i];
      const expected = computeHash({
        previousHash,
        electionId,
        voterId: vote.voter.toString(),
        candidateId: vote.candidateId.toString(),
        sequence: vote.sequence,
        castAt: vote.castAt,
      });

      if (
        vote.sequence !== i + 1 ||
        vote.previousHash !== previousHash ||
        vote.receiptHash !== expected
      ) {
        return { valid: false, length: chain.length, latestHash: null, brokenAt: i + 1 };
      }

      previousHash = vote.receiptHash;
    }

    return {
      valid: true,
      length: chain.length,
      latestHash: chain.length ? previousHash : null,
      brokenAt: null,
    };
  }

  /**
   * Appends a vote to the chain; retries if another vote took the same slot.
   */
  async appendToChain(electionId, voterId, candidateId) {
    for (let attempt = 1; attempt <= MAX_APPEND_ATTEMPTS; attempt += 1) {
      const latest = await voteRepository.findLatest(electionId);
      const sequence = latest ? latest.sequence + 1 : 1;
      const previousHash = latest ? latest.receiptHash : GENESIS_HASH;
      const castAt = new Date();

      try {
        return await voteRepository.create({
          election: electionId,
          voter: voterId,
          candidateId,
          sequence,
          previousHash,
          castAt,
          receiptHash: computeHash({
            previousHash,
            electionId,
            voterId,
            candidateId,
            sequence,
            castAt,
          }),
        });
      } catch (error) {
        if (error.code !== 11000) throw error;

        if (error.keyPattern?.voter) {
          throw new AppError('You have already voted in this election', 409);
        }
        // Sequence collision with a concurrent vote: retry on the new tip
        // after a short random pause so competing writers spread out.
        await new Promise((resolve) => {
          setTimeout(resolve, 5 + Math.floor(Math.random() * 20 * attempt));
        });
      }
    }

    throw new AppError('The ledger is busy, please try again', 503);
  }
}

/**
 * @returns {string} hex SHA-256 over the vote and the previous hash
 */
function computeHash({ previousHash, electionId, voterId, candidateId, sequence, castAt }) {
  return crypto
    .createHash('sha256')
    .update(
      [previousHash, String(electionId), String(voterId), String(candidateId), sequence, castAt.toISOString()].join('|'),
    )
    .digest('hex');
}

/**
 * @param {import('mongoose').Document} vote
 * @param {import('mongoose').Document|null} election
 * @returns {object}
 */
function toReceipt(vote, election) {
  const candidate = election?.candidates.id(vote.candidateId);

  return {
    receiptId: vote._id,
    electionId: vote.election,
    electionTitle: election?.title ?? null,
    candidateId: vote.candidateId,
    candidateName: candidate?.name ?? null,
    candidateParty: candidate?.party ?? null,
    sequence: vote.sequence,
    receiptHash: vote.receiptHash,
    previousHash: vote.previousHash,
    castAt: vote.castAt,
    blockchain: {
      status: vote.chainStatus || 'none',
      txHash: vote.txHash || null,
      blockNumber: vote.blockNumber || null,
      explorerUrl: blockchainService.explorerTxUrl(vote.txHash),
    },
  };
}

module.exports = new VoteService();
