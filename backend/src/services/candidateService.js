const mongoose = require('mongoose');
const CandidateProfile = require('../models/CandidateProfile');
const mirrorService = require('./mirrorService');
const AppError = require('../utils/AppError');
const accounts = require('./candidateAccountService');

const FIELDS = ['name', 'party', 'symbol', 'symbolImage', 'manifesto'];

function pick(input) {
  const fields = {};
  FIELDS.forEach((field) => {
    if (input[field] !== undefined) fields[field] = input[field];
  });
  return fields;
}

const same = (a, b) => String(a || '').trim().toLowerCase() === String(b || '').trim().toLowerCase();

/** Candidates that are not (yet) on any election. */
class CandidateService {
  async list() {
    const [profiles, logins] = await Promise.all([CandidateProfile.find().sort({ name: 1 }), accounts.accountsByProfile()]);
    return profiles.map((profile) => ({
      ...profile.toJSON(),
      account: logins.has(String(profile._id)) ? { email: logins.get(String(profile._id)).email } : null,
    }));
  }

  async assertNotDuplicate(fields, exceptId) {
    // The list is small, so compare in code instead of building a regex.
    const all = await CandidateProfile.find({}, { name: 1, party: 1 });
    const clash = all.some(
      (item) =>
        String(item._id) !== String(exceptId) &&
        same(item.name, fields.name) &&
        same(item.party, fields.party),
    );
    if (clash) throw new AppError('This candidate is already in your candidate list', 409);
  }

  async create(input) {
    const fields = pick(input);
    await this.assertNotDuplicate(fields);
    return CandidateProfile.create(fields);
  }

  async update(id, input) {
    const profile = await CandidateProfile.findById(id);
    if (!profile) throw new AppError('Candidate not found', 404);
    const fields = pick(input);
    await this.assertNotDuplicate({ ...profile.toObject(), ...fields }, id);
    profile.set(fields);
    return profile.save();
  }

  async remove(id) {
    const profile = await CandidateProfile.findById(id);
    if (!profile) throw new AppError('Candidate not found', 404);
    await mirrorService.forget('candidateprofiles', { _id: new mongoose.Types.ObjectId(String(id)) });
    await accounts.removeAccount(id);
    await profile.deleteOne();
  }
}

module.exports = new CandidateService();
