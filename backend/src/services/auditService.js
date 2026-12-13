const crypto = require('crypto');
const { Election, ELECTION_PHASES } = require('../models/Election');
const { User, ROLES, APPROVAL_STATUSES } = require('../models/User');
const { Vote } = require('../models/Vote');
const VoterRegistry = require('../models/VoterRegistry');
const voteRepository = require('../repositories/voteRepository');
const registryService = require('./registryService');
const voteService = require('./voteService');
const blockchainService = require('./blockchainService');
const AppError = require('../utils/AppError');

const RESULT_PHASES = [ELECTION_PHASES.ENDED, ELECTION_PHASES.CLOSED];

const round1 = (n) => Math.round(n * 10) / 10;

/**
 * Independent re-check of an election, following the usual post-election audit
 * steps: reconcile voters against votes, re-compute the hash chain, compare the
 * database with the public blockchain, and look for votes that should not exist.
 * The same report is used by the admin, by the candidates ("verify results") and
 * for the downloadable PDF/CSV.
 */
class AuditService {
  /**
   * @param {string} electionId
   * @param {{ requireFinished?: boolean }} [options] candidates may only audit a
   *   finished election; admins can audit at any time after publishing.
   */
  async build(electionId, { requireFinished = false } = {}) {
    const election = await Election.findById(electionId);
    if (!election || election.status === 'draft') throw new AppError('Election not found', 404);

    if (requireFinished && !RESULT_PHASES.includes(election.phase)) {
      throw new AppError('The audit report is available after voting ends', 403);
    }

    const votes = await Vote.find({ election: election._id }).sort({ sequence: 1 }).lean();
    const findings = [];
    const add = (level, title, detail, code, plainTitle, plain) =>
      findings.push({ code, level, title, detail, plainTitle, plain });

    // --- Reconciliation: who could vote, who did. ---
    const approvedVoters = await User.find(
      { role: ROLES.VOTER, approvalStatus: APPROVAL_STATUSES.APPROVED },
      { registryId: 1 },
    ).lean();
    const registryIds = approvedVoters.map((voter) => voter.registryId).filter(Boolean);
    const entries = await VoterRegistry.find({ _id: { $in: registryIds } }, { groups: 1 }).lean();
    const groupsByEntry = new Map(entries.map((entry) => [String(entry._id), entry.groups || []]));
    const groupsOfVoter = (voter) => groupsByEntry.get(String(voter.registryId)) || [];
    const eligible = approvedVoters.filter((voter) =>
      registryService.isEligible(election.eligibleGroups, groupsOfVoter(voter)),
    ).length;

    const voterIds = votes.map((vote) => vote.voter);
    const voters = await User.find({ _id: { $in: voterIds } }, { approvalStatus: 1, registryId: 1, role: 1 }).lean();
    const voterById = new Map(voters.map((voter) => [String(voter._id), voter]));
    const registryOfVoters = await VoterRegistry.find(
      { _id: { $in: voters.map((v) => v.registryId).filter(Boolean) } },
      { groups: 1 },
    ).lean();
    const voterGroups = new Map(registryOfVoters.map((entry) => [String(entry._id), entry.groups || []]));

    let notApproved = 0;
    let notInGroup = 0;
    let wrongRole = 0;
    let outsideWindow = 0;
    const seen = new Set();
    let duplicates = 0;
    for (const vote of votes) {
      const voter = voterById.get(String(vote.voter));
      if (!voter) {
        wrongRole += 1;
      } else {
        if (voter.role !== ROLES.VOTER) wrongRole += 1;
        if (voter.approvalStatus !== APPROVAL_STATUSES.APPROVED) notApproved += 1;
        if (!registryService.isEligible(election.eligibleGroups, voterGroups.get(String(voter.registryId)) || [])) {
          notInGroup += 1;
        }
      }
      if (vote.castAt < election.startDate || vote.castAt > election.endDate) outsideWindow += 1;
      const key = String(vote.voter);
      if (seen.has(key)) duplicates += 1;
      seen.add(key);
    }

    const reconciliation = {
      eligibleVoters: eligible,
      votesCast: votes.length,
      turnoutPercent: eligible ? round1((votes.length / eligible) * 100) : 0,
      duplicateVoters: duplicates,
      votesFromNonVoters: wrongRole,
      votesFromUnapproved: notApproved,
      votesOutsideGroups: notInGroup,
      votesOutsideWindow: outsideWindow,
    };

    if (duplicates === 0) add('ok', 'One vote per voter', 'No voter appears more than once in this election.', 'one_vote', 'Nobody voted twice', 'Every person voted only once.');
    else add('fail', 'One vote per voter', `${duplicates} voter(s) appear more than once.`, 'one_vote', 'Nobody voted twice', 'Some people appear to have voted more than once.');

    if (outsideWindow === 0) add('ok', 'Votes cast within the voting period', 'Every vote was cast between the start and end time.', 'window', 'All votes were on time', 'Every vote was cast while voting was open.');
    else add('fail', 'Votes cast within the voting period', `${outsideWindow} vote(s) have a time outside the voting period.`, 'window', 'All votes were on time', 'Some votes were recorded outside the voting time.');

    if (wrongRole === 0) add('ok', 'Only voter accounts voted', 'No admin or candidate account has a vote.', 'roles', 'Only voters voted', 'No admin or candidate cast a vote.');
    else add('fail', 'Only voter accounts voted', `${wrongRole} vote(s) are not from a voter account.`, 'roles', 'Only voters voted', 'Some votes came from accounts that are not voters.');

    if (notApproved === 0) add('ok', 'Voters were approved', 'Every voter is currently an approved voter.', 'approved', 'Every voter was verified', 'All voters had their identity checked and approved.');
    else add('warn', 'Voters were approved', `${notApproved} voter(s) are no longer approved (their approval may have been changed after voting). Review them.`, 'approved', 'Every voter was verified', `${notApproved} voter(s) are not approved any more. The election office will look at them.`);

    if (!election.eligibleGroups.length) {
      add('ok', 'Eligibility', 'This election is open to everyone on the voter list.', 'eligibility', 'Only allowed people voted', 'Everyone on the voter list was allowed to vote in this election.');
    } else if (notInGroup === 0) {
      add('ok', 'Eligibility', `Every vote is from a voter in the allowed groups (${election.eligibleGroups.join(', ')}).`, 'eligibility', 'Only allowed people voted', 'Every vote came from someone in the groups allowed to vote.');
    } else {
      add('warn', 'Eligibility', `${notInGroup} vote(s) are from voters who are not (now) in the allowed groups. A voter's group may have been edited after voting.`, 'eligibility', 'Only allowed people voted', `${notInGroup} vote(s) are from people who are not in the allowed groups now. The office will check why.`);
    }

    // --- Tally. ---
    const counts = new Map(
      (await voteRepository.countByCandidate(election._id)).map((row) => [String(row._id), row.count]),
    );
    const totalVotes = [...counts.values()].reduce((sum, n) => sum + n, 0);

    // --- Hash chain. ---
    const ledger = await voteService.verifyLedger(String(election._id));
    if (ledger.valid) add('ok', 'Hash chain', `All ${ledger.length} votes are linked and unaltered (every hash re-computed).`, 'ledger', 'No vote was changed', 'No vote has been changed or removed since it was cast.');
    else add('fail', 'Hash chain', `The chain is broken at vote #${ledger.brokenAt}: a vote was changed or removed in the database.`, 'ledger', 'No vote was changed', 'A vote was changed or removed after it was cast. This must be investigated.');

    // --- Blockchain. ---
    const config = blockchainService.getConfig();
    const blockchain = {
      enabled: Boolean(config.enabled),
      network: 'Ethereum Sepolia (testnet)',
      contractAddress: config.contractAddress,
      explorerUrl: config.contractAddress ? `${config.explorerUrl}/address/${config.contractAddress}` : null,
      recorded: null,
      onChainTotal: null,
      databaseTotal: totalVotes,
      matches: null,
      confirmedVotes: votes.filter((vote) => vote.chainStatus === 'confirmed').length,
      pendingVotes: votes.filter((vote) => ['pending', 'submitted'].includes(vote.chainStatus)).length,
      unavailable: false,
    };
    let chainByCandidate = null;

    if (!config.enabled) {
      add('warn', 'Blockchain', 'The blockchain is not configured on the server, so votes could not be compared with it.', 'chain_off', 'Public record', 'The public record is not switched on, so votes could not be compared with it.');
    } else {
      const comparison = await voteService.compareWithBlockchain(election, counts);
      if (comparison.unavailable) {
        blockchain.unavailable = true;
        add('warn', 'Blockchain', 'The blockchain could not be reached just now. Run the audit again in a few minutes.', 'chain_down', 'Public record', 'The public record could not be reached right now. Please try again in a few minutes.');
      } else if (!comparison.recorded) {
        blockchain.recorded = false;
        add('warn', 'Blockchain', 'This election is not recorded on the blockchain.', 'chain_missing', 'Public record', 'This election was not saved on the public record.');
      } else {
        blockchain.recorded = true;
        blockchain.onChainTotal = comparison.onChainTotal;
        blockchain.matches = comparison.matches && comparison.onChainTotal === totalVotes;
        chainByCandidate = new Map(comparison.candidates.map((entry) => [entry.candidateId, entry.onChain]));
        if (blockchain.matches) {
          add('ok', 'Database matches the blockchain', `The public blockchain holds exactly the same ${comparison.onChainTotal} votes, candidate by candidate.`, 'chain_match', 'Matches the public record', 'The same votes are also saved on a public record (blockchain) that nobody at VoteChain can edit, and the numbers are identical.');
        } else {
          add('fail', 'Database matches the blockchain', `The blockchain holds ${comparison.onChainTotal} votes, the database ${totalVotes}. The difference or a changed candidate is shown below.`, 'chain_match', 'Matches the public record', 'The public record shows different votes than the app. This must be investigated.');
        }
        if (blockchain.pendingVotes) {
          add('warn', 'Waiting for the blockchain', `${blockchain.pendingVotes} vote(s) are saved but not yet confirmed on the blockchain.`, 'chain_pending', 'Still being saved', `${blockchain.pendingVotes} vote(s) are still being copied to the public record.`);
        }
      }
    }

    const tally = election.candidates
      .map((candidate) => {
        const id = String(candidate._id);
        const votesFor = counts.get(id) || 0;
        const onChain = chainByCandidate ? chainByCandidate.get(id) ?? 0 : null;
        return {
          candidateId: id,
          name: candidate.name,
          party: candidate.party || null,
          votes: votesFor,
          percentage: totalVotes ? round1((votesFor / totalVotes) * 100) : 0,
          onChain,
          matchesChain: onChain === null ? null : onChain === votesFor,
        };
      })
      .sort((a, b) => b.votes - a.votes);

    const verdict = findings.some((f) => f.level === 'fail')
      ? 'discrepancy'
      : findings.some((f) => f.level === 'warn')
        ? 'review'
        : 'verified';

    const summary = {
      verified: `Your result is verified. ${totalVotes} people voted, every vote is accounted for, and the public record agrees with the app.`,
      review: `No cheating was found, but a few points need a look by the election office (see the notes).`,
      discrepancy: `Something does not add up. The election office must investigate before this result is trusted.`,
    }[verdict];

    const report = {
      summary,
      generatedAt: new Date().toISOString(),
      election: {
        id: String(election._id),
        title: election.title,
        description: election.description || null,
        phase: election.phase,
        startDate: election.startDate,
        endDate: election.endDate,
        eligibleGroups: election.eligibleGroups || [],
      },
      verdict,
      findings,
      reconciliation,
      totalVotes,
      tally,
      ledger: { valid: ledger.valid, length: ledger.length, latestHash: ledger.latestHash, brokenAt: ledger.brokenAt },
      blockchain,
    };

    // A fingerprint of the facts in the report, so a printed copy can be compared with a later run.
    const facts = JSON.stringify({
      e: report.election.id,
      v: totalVotes,
      t: tally.map((row) => [row.candidateId, row.votes]),
      h: ledger.latestHash,
      c: blockchain.onChainTotal,
    });
    report.reportHash = crypto.createHash('sha256').update(facts).digest('hex');
    return report;
  }

  /**
   * One line per vote with no voter name and no time, in an order unrelated to
   * when people voted (sorted by receipt hash), so the list proves the count
   * without revealing who voted for whom. Each line can be looked up by its
   * transaction hash on the blockchain.
   */
  async ledgerRows(electionId) {
    const election = await Election.findById(electionId);
    if (!election || election.status === 'draft') throw new AppError('Election not found', 404);
    const names = new Map(election.candidates.map((candidate) => [String(candidate._id), candidate.name]));
    const votes = await Vote.find({ election: election._id }).lean();

    return votes
      .map((vote) => ({
        receiptHash: vote.receiptHash,
        candidate: names.get(String(vote.candidateId)) || 'Unknown',
        chainStatus: vote.chainStatus,
        txHash: vote.txHash || '',
        blockNumber: vote.blockNumber || '',
      }))
      .sort((a, b) => a.receiptHash.localeCompare(b.receiptHash));
  }
}

module.exports = new AuditService();
