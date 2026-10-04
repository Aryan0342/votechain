const mongoose = require('mongoose');

/**
 * A candidate kept on their own, before (or without) being put on any ballot.
 * Adding one to an election copies these fields into the election, exactly like
 * "add existing candidate" always did, so elections stay self-contained.
 */
const candidateProfileSchema = new mongoose.Schema(
  {
    name: { type: String, required: [true, 'Candidate name is required'], trim: true, maxlength: 120 },
    party: { type: String, trim: true, maxlength: 120 },
    symbol: { type: String, trim: true, maxlength: 60 },
    symbolImage: { type: String, maxlength: 150000 },
    manifesto: { type: String, trim: true, maxlength: 2000 },
  },
  { timestamps: true },
);

module.exports = mongoose.model('CandidateProfile', candidateProfileSchema);
