const crypto = require('crypto');
const voteRepository = require('../repositories/voteRepository');
const electionRepository = require('../repositories/electionRepository');
const authRepository = require('../repositories/authRepository');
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

    if (await voteRepository.findByElectionAndVoter(electionId, voterId)) {
      throw new AppError('You have already voted in this election', 409);
    }

    const vote = await this.appendToChain(electionId, voterId, candidateId);
    return toReceipt(vote, election);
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
    }

    return results;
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
  };
}

module.exports = new VoteService();
