const { Complaint, COMPLAINT_STATUSES, COMPLAINT_CATEGORIES } = require('../models/Complaint');
const { User } = require('../models/User');
const candidateAccountService = require('./candidateAccountService');
const auditService = require('./auditService');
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
  createdAt: complaint.createdAt,
  history: complaint.history.map((entry) => ({ status: entry.status, note: entry.note || null, at: entry.at })),
});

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

    const complaint = await Complaint.create({
      candidateUser: userId,
      candidateName: user.fullName,
      election: electionId,
      electionTitle,
      category: input.category,
      subject: input.subject,
      description: input.description,
      history: [{ status: COMPLAINT_STATUSES.OPEN, note: 'Concern raised', by: user.fullName }],
    });
    return forCandidate(complaint);
  }

  async listForCandidate(userId) {
    const items = await Complaint.find({ candidateUser: userId }).sort({ createdAt: -1 });
    return items.map(forCandidate);
  }

  /** Admin list with counts per status. */
  async listForAdmin({ status } = {}) {
    const filter = status ? { status } : {};
    const [items, grouped] = await Promise.all([
      Complaint.find(filter).sort({ createdAt: -1 }).limit(200),
      Complaint.aggregate([{ $group: { _id: '$status', count: { $sum: 1 } } }]),
    ]);
    const counts = Object.fromEntries(Object.values(COMPLAINT_STATUSES).map((key) => [key, 0]));
    grouped.forEach((row) => { counts[row._id] = row.count; });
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
