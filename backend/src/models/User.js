const mongoose = require('mongoose');

const ROLES = Object.freeze({
  VOTER: 'voter',
  CANDIDATE: 'candidate',
  ADMIN: 'admin',
  SUPER_ADMIN: 'super_admin',
});

const APPROVAL_STATUSES = Object.freeze({
  PENDING: 'pending',
  APPROVED: 'approved',
  REJECTED: 'rejected',
});

const VERIFICATION_STATUSES = Object.freeze({
  NOT_STARTED: 'not_started',
  PENDING: 'pending',
  VERIFIED: 'verified',
  REJECTED: 'rejected',
});

const userSchema = new mongoose.Schema(
  {
    fullName: {
      type: String,
      required: [true, 'Full name is required'],
      trim: true,
      maxlength: 120,
    },
    email: {
      type: String,
      required: [true, 'Email is required'],
      unique: true,
      lowercase: true,
      trim: true,
      maxlength: 255,
    },
    // false: must still verify. Missing (older accounts): counts as verified.
    emailVerified: {
      type: Boolean,
    },
    // The current verification code (see emailVerificationService).
    emailCode: {
      type: new mongoose.Schema(
        {
          hash: String,
          expiresAt: Date,
          attempts: Number,
          sentAt: Date,
          sends: Number,
          dayStartedAt: Date,
        },
        { _id: false },
      ),
      select: false,
    },
    password: {
      type: String,
      required: [true, 'Password is required'],
      minlength: 8,
      select: false,
    },
    phoneNumber: {
      type: String,
      required: [true, 'Phone number is required'],
      trim: true,
      maxlength: 20,
    },
    cnic: {
      type: String,
      trim: true,
      unique: true,
      sparse: true,
      maxlength: 15,
    },
    role: {
      type: String,
      enum: Object.values(ROLES),
      default: ROLES.VOTER,
    },
    approvalStatus: {
      type: String,
      enum: Object.values(APPROVAL_STATUSES),
      default: APPROVAL_STATUSES.PENDING,
    },
    verificationStatus: {
      type: String,
      enum: Object.values(VERIFICATION_STATUSES),
      default: VERIFICATION_STATUSES.NOT_STARTED,
    },
    faceRegistered: {
      type: Boolean,
      default: false,
    },
    // Selfie compared with the voter-list photo (see faceMatchService). For
    // admins only: the score would help someone trying to fool the check.
    faceMatch: {
      type: new mongoose.Schema(
        {
          status: String,
          score: Number,
          // Different selfies that did not match.
          attempts: Number,
          selfieHash: String,
          checkedAt: Date,
        },
        { _id: false },
      ),
    },
    cnicFrontImageUrl: {
      type: String,
      trim: true,
      maxlength: 500,
    },
    cnicBackImageUrl: {
      type: String,
      trim: true,
      maxlength: 500,
    },
    // The voter-list entry this account was registered against.
    registryId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'VoterRegistry',
    },
    // Candidate accounts: the candidate profile this login belongs to.
    candidateProfileId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'CandidateProfile',
    },
    verificationSubmittedAt: {
      type: Date,
    },
    rejectionReason: {
      type: String,
      trim: true,
      maxlength: 500,
    },
    reviewedAt: {
      type: Date,
    },
    reviewedBy: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
    },
  },
  {
    timestamps: true,
    toJSON: {
      transform(_doc, ret) {
        delete ret.password;
        delete ret.emailCode;
        delete ret.faceMatch;
        delete ret.__v;
        return ret;
      },
    },
  },
);

const User = mongoose.model('User', userSchema);

module.exports = {
  User,
  ROLES,
  APPROVAL_STATUSES,
  VERIFICATION_STATUSES,
};
