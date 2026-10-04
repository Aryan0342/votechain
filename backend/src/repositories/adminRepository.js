const mongoose = require('mongoose');
const { User, ROLES } = require('../models/User');
const mirrorService = require('../services/mirrorService');

/**
 * Data access layer for admin voter review.
 */
class AdminRepository {
  /**
   * @param {object} filters
   * @param {string} [filters.verificationStatus]
   * @param {string} [filters.approvalStatus]
   * @param {string} [filters.search]
   * @param {number} filters.page
   * @param {number} filters.limit
   * @returns {Promise<{ items: import('mongoose').Document[], total: number }>}
   */
  async findVoters({ verificationStatus, approvalStatus, search, page, limit }) {
    const query = { role: ROLES.VOTER };

    if (verificationStatus) {
      query.verificationStatus = verificationStatus;
    }

    if (approvalStatus) {
      query.approvalStatus = approvalStatus;
    }

    if (search) {
      const pattern = new RegExp(escapeRegex(search), 'i');
      query.$or = [{ fullName: pattern }, { email: pattern }, { cnic: pattern }];
    }

    const [items, total] = await Promise.all([
      User.find(query)
        .sort({ verificationSubmittedAt: -1, createdAt: -1 })
        .skip((page - 1) * limit)
        .limit(limit),
      User.countDocuments(query),
    ]);

    return { items, total };
  }

  /**
   * @param {string} id
   * @returns {Promise<import('mongoose').Document|null>}
   */
  async findVoterById(id) {
    return User.findOne({ _id: id, role: ROLES.VOTER });
  }

  /**
   * @param {string} id
   * @param {object} update
   * @returns {Promise<import('mongoose').Document|null>}
   */
  async updateVoter(id, update) {
    return User.findOneAndUpdate({ _id: id, role: ROLES.VOTER }, update, {
      new: true,
      runValidators: true,
    });
  }

  /**
   * Ids of every voter account.
   * @returns {Promise<string[]>}
   */
  async findAllVoterIds() {
    const voters = await User.find({ role: ROLES.VOTER }).select('_id').lean();
    return voters.map((voter) => String(voter._id));
  }

  /**
   * @param {string} id
   * @returns {Promise<void>}
   */
  async deleteVoter(id) {
    await mirrorService.forget('users', { _id: new mongoose.Types.ObjectId(String(id)) });
    await User.deleteOne({ _id: id, role: ROLES.VOTER });
  }

  /**
   * Counts voters grouped by verification and approval status.
   * @returns {Promise<object>}
   */
  async countVoters() {
    const [total, pendingReview, approved, rejected, notStarted] =
      await Promise.all([
        User.countDocuments({ role: ROLES.VOTER }),
        User.countDocuments({ role: ROLES.VOTER, verificationStatus: 'pending' }),
        User.countDocuments({ role: ROLES.VOTER, approvalStatus: 'approved' }),
        User.countDocuments({ role: ROLES.VOTER, approvalStatus: 'rejected' }),
        User.countDocuments({
          role: ROLES.VOTER,
          verificationStatus: 'not_started',
        }),
      ]);

    return { total, pendingReview, approved, rejected, notStarted };
  }
}

/**
 * @param {string} value
 * @returns {string}
 */
function escapeRegex(value) {
  return value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

module.exports = new AdminRepository();
