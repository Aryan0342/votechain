const mongoose = require('mongoose');

/**
 * The portrait photo of a person on the voter list. Kept apart from the list
 * entry so listing the voter list never loads images. The admin compares it with
 * the live selfie before approving a voter.
 */
const registryPortraitSchema = new mongoose.Schema(
  {
    registry: { type: mongoose.Schema.Types.ObjectId, ref: 'VoterRegistry', required: true, unique: true },
    contentType: { type: String, required: true, enum: ['image/jpeg', 'image/png', 'image/webp'] },
    data: { type: Buffer, required: true },
  },
  { timestamps: true },
);

module.exports = mongoose.model('RegistryPortrait', registryPortraitSchema);
