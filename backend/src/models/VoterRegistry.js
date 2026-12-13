const mongoose = require('mongoose');

/**
 * The official voter list ("electoral roll") the app checks every new
 * registration against. A person can only create a voter account when their CNIC
 * is on this list and the name they enter matches the list.
 */
const voterRegistrySchema = new mongoose.Schema(
  {
    cnic: {
      type: String,
      required: [true, 'CNIC is required'],
      unique: true,
      trim: true,
      maxlength: 15,
    },
    fullName: { type: String, required: [true, 'Name is required'], trim: true, maxlength: 120 },
    fatherName: { type: String, trim: true, maxlength: 120 },
    dateOfBirth: { type: String, trim: true, maxlength: 30 },
    gender: { type: String, trim: true, maxlength: 12 },
    // Groups decide which elections this person may vote in (an election can be
    // limited to some groups). No group: only elections open to everyone.
    groups: { type: [{ type: String, trim: true, maxlength: 60 }], default: [] },
    city: { type: String, trim: true, maxlength: 80 },
    constituency: { type: String, trim: true, maxlength: 80 },
    // True when a portrait photo is stored for this person (see RegistryPortrait).
    hasPortrait: { type: Boolean, default: false },
    // Set when someone has registered with this entry: one entry, one account.
    claimedBy: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
    claimedAt: { type: Date },
  },
  { timestamps: true },
);

module.exports = mongoose.model('VoterRegistry', voterRegistrySchema);
