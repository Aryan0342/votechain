const mongoose = require('mongoose');

const COMPLAINT_STATUSES = Object.freeze({
  OPEN: 'open',
  UNDER_REVIEW: 'under_review',
  RESOLVED: 'resolved',
  REJECTED: 'rejected',
});

const COMPLAINT_CATEGORIES = Object.freeze({
  RESULT_COUNT: 'result_count',
  INELIGIBLE_VOTER: 'ineligible_voter',
  VOTERS_BLOCKED: 'voters_blocked',
  VOTES_MISSING: 'votes_missing',
  OTHER: 'other',
});

const historySchema = new mongoose.Schema(
  {
    status: { type: String, enum: Object.values(COMPLAINT_STATUSES), required: true },
    note: { type: String },
    by: { type: String },
    at: { type: Date, default: Date.now },
  },
  { _id: false },
);

/**
 * A concern raised by a candidate (for example "the count looks wrong").
 * When an admin resolves or rejects it, an audit of the election is run and its
 * verdict is stored with the answer, so the candidate sees the evidence.
 */
const complaintSchema = new mongoose.Schema(
  {
    candidateUser: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true, index: true },
    candidateName: { type: String, required: true },
    election: { type: mongoose.Schema.Types.ObjectId, ref: 'Election' },
    electionTitle: { type: String },
    category: { type: String, enum: Object.values(COMPLAINT_CATEGORIES), required: true },
    subject: { type: String, required: true, trim: true, maxlength: 120 },
    description: { type: String, required: true, trim: true, maxlength: 2000 },
    status: { type: String, enum: Object.values(COMPLAINT_STATUSES), default: COMPLAINT_STATUSES.OPEN },
    response: { type: String, trim: true, maxlength: 2000 },
    respondedBy: { type: String },
    respondedAt: { type: Date },
    auditVerdict: { type: String },
    auditHash: { type: String },
    auditAt: { type: Date },
    evidence: { type: mongoose.Schema.Types.Mixed },
    autoResolved: { type: Boolean, default: false },
    escalated: { type: Boolean, default: false },
    reopened: { type: Boolean, default: false },
    answerUnread: { type: Boolean, default: false },
    history: [historySchema],
  },
  {
    timestamps: true,
    toJSON: {
      transform(_doc, ret) {
        delete ret.__v;
        return ret;
      },
    },
  },
);

complaintSchema.index({ status: 1, createdAt: -1 });

module.exports = {
  Complaint: mongoose.model('Complaint', complaintSchema),
  COMPLAINT_STATUSES,
  COMPLAINT_CATEGORIES,
};
