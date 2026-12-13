const { Complaint, COMPLAINT_STATUSES, COMPLAINT_CATEGORIES } = require('../models/Complaint');
const { User } = require('../models/User');
const candidateAccountService = require('./candidateAccountService');
const auditService = require('./auditService');
const blockchainService = require('./blockchainService');
const { Election } = require('../models/Election');
const { Vote } = require('../models/Vote');
const CandidateProfile = require('../models/CandidateProfile');
const AppError = require('../utils/AppError');

const MAX_OPEN_PER_CANDIDATE = 5;
const FINAL = [COMPLAINT_STATUSES.RESOLVED, COMPLAINT_STATUSES.REJECTED];

/** What a candidate sees about one of their concerns. */
const forCandidate = (complaint) => ({
  id: complaint._id,
  electionId: complaint.election || null,
  electionTitle: complaint.electionTitle || null,
  category: complaint.category,
  subject: complaint.subject,
  description: complaint.description,
  status: complaint.status,
  response: complaint.response || null,
  respondedAt: complaint.respondedAt || null,
  auditVerdict: complaint.auditVerdict || null,
  evidence: complaint.evidence || null,
  autoResolved: Boolean(complaint.autoResolved),
  escalated: Boolean(complaint.escalated),
  reopened: Boolean(complaint.reopened),
  unread: Boolean(complaint.answerUnread),
  createdAt: complaint.createdAt,
  history: complaint.history.map((entry) => ({ status: entry.status, note: entry.note || null, at: entry.at })),
});

const AUTO_CHECKABLE = [
  COMPLAINT_CATEGORIES.RESULT_COUNT,
  COMPLAINT_CATEGORIES.VOTES_MISSING,
  COMPLAINT_CATEGORIES.INELIGIBLE_VOTER,
];

/** Plain-language answer built from the audit and the candidate's own numbers. */
function autoAnswer(category, report, entry) {
  const total = report.totalVotes;
  const tail = ' If you still disagree, press "I am not satisfied" and the election office will review it by hand.';
  if (category === COMPLAINT_CATEGORIES.RESULT_COUNT) {
    const mine = entry && entry.votes !== null && entry.votes !== undefined
      ? ` You received ${entry.votes} vote(s) (${entry.percentage}%), position ${entry.rank} of ${entry.candidatesCount}.`
      : '';
    return `We re-checked "${report.election.title}" automatically just now. ${total} votes were cast and every one is accounted for.${mine} The same numbers are saved on the public blockchain, and no vote was changed or removed. The proof is attached below: you can open each of your votes on the blockchain yourself.${tail}`;
  }
  if (category === COMPLAINT_CATEGORIES.VOTES_MISSING) {
    return `Nothing is missing. The app and the public blockchain both hold exactly ${total} votes for "${report.election.title}", and no vote was removed or changed.${tail}`;
  }
  return `We checked every voter of "${report.election.title}". Everyone who voted was an approved voter, was allowed to vote in this election, and nobody voted twice.${tail}`;
}

const same = (a, b) => String(a || '').trim().toLowerCase() === String(b || '').trim().toLowerCase();

/**
 * The proof attached to an automatic answer: public contract, totals on the
 * blockchain next to the database, and transaction links for the candidate's own
 * votes. Votes are anonymous: only a receipt hash and a transaction are shown.
 */
async function buildEvidence(report, userId, electionId) {
  const chain = report.blockchain;
  const evidence = {
    checkedAt: report.generatedAt,
    reportHash: report.reportHash,
    ledgerLength: report.ledger.length,
    ledgerHash: report.ledger.latestHash,
    network: chain.network,
    contractAddress: chain.contractAddress,
    contractUrl: chain.explorerUrl,
    onChainTotal: chain.onChainTotal,
    databaseTotal: chain.databaseTotal,
    tally: report.tally.map((row) => ({ name: row.name, votes: row.votes, onChain: row.onChain })),
    myVotes: null,
    proofs: [],
  };

  const user = await User.findById(userId);
  const profile = user && user.candidateProfileId ? await CandidateProfile.findById(user.candidateProfileId) : null;
  const election = await Election.findById(electionId);
  const me = profile && election ? election.candidates.find((c) => same(c.name, profile.name) && same(c.party, profile.party)) : null;
  if (me) {
    const mine = report.tally.find((row) => row.candidateId === String(me._id));
    evidence.myVotes = mine ? { database: mine.votes, onChain: mine.onChain } : null;
    const votes = await Vote.find({ election: electionId, candidateId: me._id, txHash: { $exists: true, $ne: null } })
      .sort({ sequence: 1 })
      .limit(5)
      .lean();
    evidence.proofs = votes.map((vote) => ({
      receiptHash: vote.receiptHash,
      blockNumber: vote.blockNumber || null,
      txHash: vote.txHash,
      txUrl: blockchainService.explorerTxUrl(vote.txHash),
    }));
  }
  return evidence;
}

class ComplaintService {
  /** Elections a candidate is on the ballot of (id and title). */
  async electionsOf(userId) {
    const { elections } = await candidateAccountService.getMe(userId);
    return elections.map((entry) => ({ id: String(entry.electionId), title: entry.title, phase: entry.phase, resultsVisible: entry.resultsVisible }));
  }

  async create(userId, input) {
    const user = await User.findById(userId);
    if (!user) throw new AppError('Candidate not found', 404);

    const open = await Complaint.countDocuments({
      candidateUser: userId,
      status: { $in: [COMPLAINT_STATUSES.OPEN, COMPLAINT_STATUSES.UNDER_REVIEW] },
    });
    if (open >= MAX_OPEN_PER_CANDIDATE) {
      throw new AppError(`You already have ${MAX_OPEN_PER_CANDIDATE} concerns waiting for an answer. Please wait for a reply first.`, 429);
    }

    let electionId = null;
    let electionTitle = null;
    if (input.electionId) {
      const mine = await this.electionsOf(userId);
      const found = mine.find((entry) => entry.id === String(input.electionId));
      if (!found) throw new AppError('You can only raise a concern about an election you stand in', 403);
      electionId = found.id;
      electionTitle = found.title;
    }

    const complaint = new Complaint({
      candidateUser: userId,
      candidateName: user.fullName,
      election: electionId,
      electionTitle,
      category: input.category,
      subject: input.subject,
      description: input.description,
      history: [{ status: COMPLAINT_STATUSES.OPEN, note: 'Concern raised', by: user.fullName }],
    });

    if (electionId) await this.autoCheck(complaint, userId);
    await complaint.save();
    return forCandidate(complaint);
  }

  /**
   * Instant check: re-runs the audit when the election is finished. A clean
   * audit answers the candidate on the spot; a problem alerts the office.
   */
  async autoCheck(complaint, userId) {
    const mine = await this.electionsOf(userId);
    const entry = mine.find((item) => item.id === String(complaint.election));
    if (!entry || !entry.resultsVisible) {
      complaint.status = COMPLAINT_STATUSES.UNDER_REVIEW;
      complaint.history.push({ status: COMPLAINT_STATUSES.UNDER_REVIEW, note: 'Voting is not over yet: the election office will look at it', by: 'System' });
      return;
    }

    let report;
    try {
      report = await auditService.build(complaint.election);
    } catch (error) {
      if (!(error instanceof AppError)) throw error;
      return;
    }
    complaint.auditVerdict = report.verdict;
    complaint.auditHash = report.reportHash;
    complaint.auditAt = new Date();
    complaint.evidence = await buildEvidence(report, userId, complaint.election);

    if (report.verdict === 'discrepancy') {
      complaint.escalated = true;
      complaint.status = COMPLAINT_STATUSES.UNDER_REVIEW;
      complaint.response = 'Our automatic check found something that does not add up. The election office has been alerted and is investigating. We will update this concern.';
      complaint.respondedBy = 'System';
      complaint.respondedAt = new Date();
      complaint.history.push({ status: COMPLAINT_STATUSES.UNDER_REVIEW, note: 'Automatic check found a discrepancy: escalated to the office', by: 'System' });
      return;
    }

    if (report.verdict === 'verified' && AUTO_CHECKABLE.includes(complaint.category)) {
      const full = (await candidateAccountService.getMe(userId)).elections.find((item) => String(item.electionId) === String(complaint.election));
      complaint.autoResolved = true;
      complaint.status = COMPLAINT_STATUSES.RESOLVED;
      complaint.response = autoAnswer(complaint.category, report, full);
      complaint.respondedBy = 'System';
      complaint.respondedAt = new Date();
      complaint.history.push({ status: COMPLAINT_STATUSES.RESOLVED, note: 'Answered automatically after a clean audit', by: 'System' });
      return;
    }

    complaint.status = COMPLAINT_STATUSES.UNDER_REVIEW;
    complaint.history.push({ status: COMPLAINT_STATUSES.UNDER_REVIEW, note: 'Needs a person: sent to the election office', by: 'System' });
  }

  /** Candidate is not satisfied with the (automatic) answer: a person must look at it. */
  async reopen(userId, id, note) {
    const complaint = await Complaint.findOne({ _id: id, candidateUser: userId });
    if (!complaint) throw new AppError('Concern not found', 404);
    if (!FINAL.includes(complaint.status)) throw new AppError('This concern is still being handled', 409);
    complaint.status = COMPLAINT_STATUSES.UNDER_REVIEW;
    complaint.reopened = true;
    complaint.escalated = true;
    complaint.answerUnread = false;
    complaint.history.push({ status: COMPLAINT_STATUSES.UNDER_REVIEW, note: String(note || 'Candidate is not satisfied').slice(0, 500), by: complaint.candidateName });
    await complaint.save();
    return forCandidate(complaint);
  }

  async markRead(userId) {
    await Complaint.updateMany({ candidateUser: userId, answerUnread: true }, { answerUnread: false });
  }

  async listForCandidate(userId) {
    const items = await Complaint.find({ candidateUser: userId }).sort({ createdAt: -1 });
    return items.map(forCandidate);
  }

  /** Admin list with counts per status. */
  async listForAdmin({ status } = {}) {
    const filter = status === 'escalated' ? { escalated: true } : status ? { status } : {};
    const [items, grouped] = await Promise.all([
      Complaint.find(filter).sort({ createdAt: -1 }).limit(200),
      Complaint.aggregate([{ $group: { _id: '$status', count: { $sum: 1 } } }]),
    ]);
    const counts = Object.fromEntries(Object.values(COMPLAINT_STATUSES).map((key) => [key, 0]));
    grouped.forEach((row) => { counts[row._id] = row.count; });
    counts.escalated = await Complaint.countDocuments({ escalated: true });
    return { items: items.map((item) => item.toJSON()), counts };
  }

  async get(id) {
    const complaint = await Complaint.findById(id);
    if (!complaint) throw new AppError('Concern not found', 404);
    return complaint.toJSON();
  }

  /**
   * Admin moves a concern forward. Resolving or rejecting needs an answer, and
   * runs an audit of the election so the verdict is stored with the answer.
   */
  async respond(id, adminId, { status, response }) {
    const adminUser = (await User.findById(adminId)) || { fullName: 'Admin' };
    const complaint = await Complaint.findById(id);
    if (!complaint) throw new AppError('Concern not found', 404);

    if (!Object.values(COMPLAINT_STATUSES).includes(status)) throw new AppError('Invalid status', 422);
    const answer = String(response || '').trim();

    if (FINAL.includes(status) && answer.length < 10) {
      throw new AppError('Write an answer of at least 10 characters before closing a concern', 422);
    }

    if (FINAL.includes(status) && complaint.election) {
      try {
        const report = await auditService.build(complaint.election);
        complaint.auditVerdict = report.verdict;
        complaint.auditHash = report.reportHash;
        complaint.auditAt = new Date();
      } catch (error) {
        // An election that no longer exists must not block the answer.
        if (!(error instanceof AppError)) throw error;
      }
    }

    complaint.status = status;
    complaint.answerUnread = true;
    if (FINAL.includes(status)) complaint.escalated = false;
    if (answer) {
      complaint.response = answer;
      complaint.respondedBy = adminUser.fullName || 'Admin';
      complaint.respondedAt = new Date();
    }
    complaint.history.push({ status, note: answer || undefined, by: adminUser.fullName || 'Admin' });
    await complaint.save();
    return complaint.toJSON();
  }

  /** Candidate may open the audit report of finished elections they stand in. */
  async assertCandidateMayAudit(userId, electionId) {
    const mine = await this.electionsOf(userId);
    const found = mine.find((entry) => entry.id === String(electionId));
    if (!found) throw new AppError('You did not stand in this election', 403);
    if (!found.resultsVisible) throw new AppError('The audit report is available after voting ends', 403);
  }
}

module.exports = new ComplaintService();
module.exports.COMPLAINT_CATEGORIES = COMPLAINT_CATEGORIES;
module.exports.COMPLAINT_STATUSES = COMPLAINT_STATUSES;
