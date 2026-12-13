const mongoose = require('mongoose');

const ELECTION_STATUSES = Object.freeze({
  DRAFT: 'draft',
  PUBLISHED: 'published',
  CLOSED: 'closed',
});

/** Time-based phase of a published election, derived from its dates. */
const ELECTION_PHASES = Object.freeze({
  DRAFT: 'draft',
  UPCOMING: 'upcoming',
  ACTIVE: 'active',
  ENDED: 'ended',
  CLOSED: 'closed',
});

const candidateSchema = new mongoose.Schema(
  {
    name: {
      type: String,
      required: [true, 'Candidate name is required'],
      trim: true,
      maxlength: 120,
    },
    party: {
      type: String,
      trim: true,
      maxlength: 120,
    },
    symbol: {
      type: String,
      trim: true,
      maxlength: 60,
    },
    // The election symbol as a small picture: a "data:image/...;base64,..."
    // string (the admin panel shrinks it to about 256 px before sending).
    symbolImage: {
      type: String,
      maxlength: 150000,
    },
    manifesto: {
      type: String,
      trim: true,
      maxlength: 2000,
    },
  },
  { timestamps: true },
);

const electionSchema = new mongoose.Schema(
  {
    title: {
      type: String,
      required: [true, 'Election title is required'],
      trim: true,
      maxlength: 160,
    },
    description: {
      type: String,
      trim: true,
      maxlength: 2000,
    },
    startDate: {
      type: Date,
      required: [true, 'Start date is required'],
    },
    endDate: {
      type: Date,
      required: [true, 'End date is required'],
    },
    status: {
      type: String,
      enum: Object.values(ELECTION_STATUSES),
      default: ELECTION_STATUSES.DRAFT,
    },
    // Only voters in one of these groups may vote. Empty: every registered voter.
    eligibleGroups: {
      type: [{ type: String, trim: true, maxlength: 60 }],
      default: [],
    },
    candidates: {
      type: [candidateSchema],
      default: [],
    },
    createdBy: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
    },
  },
  {
    timestamps: true,
    toJSON: {
      virtuals: true,
      transform(_doc, ret) {
        delete ret.__v;
        delete ret.id;
        return ret;
      },
    },
  },
);

electionSchema.index({ status: 1, startDate: -1 });

/**
 * Lifecycle phase combining the stored status with the current time.
 */
electionSchema.virtual('phase').get(function getPhase() {
  if (this.status === ELECTION_STATUSES.DRAFT) {
    return ELECTION_PHASES.DRAFT;
  }

  if (this.status === ELECTION_STATUSES.CLOSED) {
    return ELECTION_PHASES.CLOSED;
  }

  const now = Date.now();

  if (now < this.startDate.getTime()) {
    return ELECTION_PHASES.UPCOMING;
  }

  if (now <= this.endDate.getTime()) {
    return ELECTION_PHASES.ACTIVE;
  }

  return ELECTION_PHASES.ENDED;
});

const Election = mongoose.model('Election', electionSchema);

module.exports = {
  Election,
  ELECTION_STATUSES,
  ELECTION_PHASES,
};
