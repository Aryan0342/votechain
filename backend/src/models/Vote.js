const mongoose = require('mongoose');

/** previousHash of the first vote in each election's ledger. */
const GENESIS_HASH = '0'.repeat(64);

/**
 * One cast vote. Votes of an election form a hash chain: each receiptHash
 * covers the previous vote's hash, so altering any vote breaks the chain.
 */
const voteSchema = new mongoose.Schema(
  {
    election: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Election',
      required: true,
    },
    voter: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    candidateId: {
      type: mongoose.Schema.Types.ObjectId,
      required: true,
    },
    sequence: {
      type: Number,
      required: true,
      min: 1,
    },
    previousHash: {
      type: String,
      required: true,
    },
    receiptHash: {
      type: String,
      required: true,
    },
    castAt: {
      type: Date,
      required: true,
    },
    // Ethereum record of this vote (see blockchainService). 'none' means the
    // vote was cast while the blockchain was not configured.
    chainStatus: {
      type: String,
      enum: ['none', 'pending', 'submitted', 'confirmed'],
      default: 'none',
    },
    txHash: {
      type: String,
    },
    blockNumber: {
      type: Number,
    },
  },
  {
    toJSON: {
      transform(_doc, ret) {
        delete ret.__v;
        return ret;
      },
    },
  },
);

voteSchema.index({ election: 1, voter: 1 }, { unique: true });
voteSchema.index({ election: 1, sequence: 1 }, { unique: true });
voteSchema.index({ voter: 1 });

const Vote = mongoose.model('Vote', voteSchema);

module.exports = { Vote, GENESIS_HASH };
