const CandidateProfile = require('../models/CandidateProfile');
const { User, ROLES, APPROVAL_STATUSES, VERIFICATION_STATUSES } = require('../models/User');
const { Election, ELECTION_STATUSES, ELECTION_PHASES } = require('../models/Election');
const voteRepository = require('../repositories/voteRepository');
const mirrorService = require('./mirrorService');
const { hashPassword, comparePassword } = require('../utils/password');
const AppError = require('../utils/AppError');

const RESULT_PHASES = [ELECTION_PHASES.ENDED, ELECTION_PHASES.CLOSED];
// What a candidate may change about themselves. Name and party identify them on
// ballots and on the blockchain record, so only an admin changes those.
const EDITABLE = ['manifesto', 'symbolImage'];

const same = (a, b) => String(a || '').trim().toLowerCase() === String(b || '').trim().toLowerCase();
const isThem = (candidate, profile) => same(candidate.name, profile.name) && same(candidate.party, profile.party);

/**
 * Logins for candidates, and what a candidate sees of their own campaign.
 *
 * Elections hold their own copy of each candidate, so a candidate is matched to
 * their ballots by name and party (the same rule the admin panel uses when it
 * adds an existing candidate to another election).
 */
class CandidateAccountService {
  /** The login of each candidate profile, by profile id. */
  async accountsByProfile() {
    const users = await User.find({ role: ROLES.CANDIDATE }, { email: 1, candidateProfileId: 1, createdAt: 1 });
    return new Map(users.map((user) => [String(user.candidateProfileId), user]));
  }

  /**
   * Gives a candidate a login, or sets a new password on the existing one.
   * @param {string} profileId
   * @param {{ email: string, password: string }} input
   */
  async saveAccount(profileId, { email, password }) {
    const profile = await CandidateProfile.findById(profileId);
    if (!profile) throw new AppError('Candidate not found', 404);

    const cleanEmail = String(email || '').trim().toLowerCase();
    const existing = await User.findOne({ role: ROLES.CANDIDATE, candidateProfileId: profile._id }).select('+password');
    const taken = await User.findOne({ email: cleanEmail });

    if (taken && (!existing || String(taken._id) !== String(existing._id))) {
      throw new AppError('This email is already used by another account', 409);
    }

    const hash = await hashPassword(password);

    if (existing) {
      existing.email = cleanEmail;
      existing.password = hash;
      existing.fullName = profile.name;
      await existing.save();
      return { email: existing.email, created: false };
    }

    await User.create({
      fullName: profile.name,
      email: cleanEmail,
      password: hash,
      phoneNumber: '0000000000',
      role: ROLES.CANDIDATE,
      candidateProfileId: profile._id,
      approvalStatus: APPROVAL_STATUSES.APPROVED,
      verificationStatus: VERIFICATION_STATUSES.VERIFIED,
    });
    return { email: cleanEmail, created: true };
  }

  async removeAccount(profileId) {
    const user = await User.findOne({ role: ROLES.CANDIDATE, candidateProfileId: profileId });
    if (!user) return;
    await mirrorService.forget('users', { _id: user._id });
    await user.deleteOne();
  }

  async profileFor(userId) {
    const user = await User.findById(userId);
    if (!user || user.role !== ROLES.CANDIDATE) throw new AppError('Candidate account not found', 404);

    const profile = await CandidateProfile.findById(user.candidateProfileId);
    if (!profile) throw new AppError('Your candidate profile was removed. Contact the election office.', 404);

    return { user, profile };
  }

  /** The candidate's profile and how they stand in every election they are on. */
  async getMe(userId) {
    const { user, profile } = await this.profileFor(userId);

    const elections = await Election.find({ status: { $in: [ELECTION_STATUSES.PUBLISHED, ELECTION_STATUSES.CLOSED] } }).sort({
      startDate: -1,
    });

    const mine = [];
    for (const election of elections) {
      const me = election.candidates.find((candidate) => isThem(candidate, profile));
      if (!me) continue;

      const entry = {
        electionId: election._id,
        title: election.title,
        description: election.description || null,
        startDate: election.startDate,
        endDate: election.endDate,
        phase: election.phase,
        candidateId: me._id,
        candidatesCount: election.candidates.length,
        resultsVisible: RESULT_PHASES.includes(election.phase),
        totalVotes: null,
        votes: null,
        percentage: null,
        rank: null,
        won: null,
      };

      // Counts stay hidden while voting is open, as for every voter.
      if (entry.resultsVisible) {
        const counts = new Map(
          (await voteRepository.countByCandidate(election._id)).map((row) => [String(row._id), row.count]),
        );
        const total = [...counts.values()].reduce((sum, n) => sum + n, 0);
        const ranked = election.candidates
          .map((candidate) => ({ id: String(candidate._id), votes: counts.get(String(candidate._id)) || 0 }))
          .sort((a, b) => b.votes - a.votes);
        const votes = counts.get(String(me._id)) || 0;

        entry.totalVotes = total;
        entry.votes = votes;
        entry.percentage = total ? Math.round((votes / total) * 1000) / 10 : 0;
        entry.rank = ranked.filter((row) => row.votes > votes).length + 1;
        const tied = ranked.filter((row) => row.votes === votes).length > 1;
        entry.won = total > 0 && entry.rank === 1 && !tied;
      }

      mine.push(entry);
    }

    return {
      user: user.toJSON(),
      profile: {
        id: profile._id,
        name: profile.name,
        party: profile.party || null,
        symbol: profile.symbol || null,
        symbolImage: profile.symbolImage || null,
        manifesto: profile.manifesto || null,
      },
      elections: mine,
    };
  }

  /** Candidate edits their own manifesto / symbol picture. */
  async updateMe(userId, input) {
    const { profile } = await this.profileFor(userId);
    const before = { name: profile.name, party: profile.party };
    const changes = {};

    EDITABLE.forEach((field) => {
      if (input[field] !== undefined) changes[field] = input[field];
    });

    profile.set(changes);
    await profile.save();

    // Ballots that have not opened yet show the new text. Elections already
    // open or finished keep what voters saw, as the ballot is fixed once voting starts.
    const elections = await Election.find({ status: ELECTION_STATUSES.PUBLISHED });
    for (const election of elections) {
      if (![ELECTION_PHASES.UPCOMING, ELECTION_PHASES.DRAFT].includes(election.phase)) continue;
      const me = election.candidates.find((candidate) => isThem(candidate, before));
      if (!me) continue;
      me.set(changes);
      await election.save();
    }

    return this.getMe(userId);
  }

  async changePassword(userId, { currentPassword, newPassword }) {
    const user = await User.findById(userId).select('+password');
    if (!user) throw new AppError('User not found', 404);

    if (!(await comparePassword(currentPassword, user.password))) {
      throw new AppError('Current password is incorrect', 401);
    }

    user.password = await hashPassword(newPassword);
    await user.save();
  }
}

module.exports = new CandidateAccountService();
