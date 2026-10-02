const mongoose = require('mongoose');

const DOCUMENT_KINDS = Object.freeze({
  CNIC_FRONT: 'cnic_front',
  CNIC_BACK: 'cnic_back',
  SELFIE: 'selfie',
});

/**
 * Identity image (CNIC sides, liveness selfie) stored in MongoDB so that it
 * survives redeploys. One document per user and kind; re-uploads replace it.
 * Only admins can read the binary data.
 */
const verificationDocumentSchema = new mongoose.Schema({
  user: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
  },
  kind: {
    type: String,
    enum: Object.values(DOCUMENT_KINDS),
    required: true,
  },
  contentType: {
    type: String,
    required: true,
  },
  size: {
    type: Number,
    required: true,
  },
  data: {
    type: Buffer,
    required: true,
    select: false,
  },
  uploadedAt: {
    type: Date,
    required: true,
  },
});

verificationDocumentSchema.index({ user: 1, kind: 1 }, { unique: true });

const VerificationDocument = mongoose.model(
  'VerificationDocument',
  verificationDocumentSchema,
);

module.exports = { VerificationDocument, DOCUMENT_KINDS };
