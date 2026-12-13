const mongoose = require('mongoose');
const { Election } = require('../models/Election');
const mirrorService = require('../services/mirrorService');

/**
 * Data access layer for elections and their candidates.
 */
class ElectionRepository {
  /**
   * @param {object} query
   * @returns {Promise<import('mongoose').Document[]>}
   */
  async findAll(query = {}) {
    return Election.find(query).sort({ startDate: -1 });
  }

  /**
   * @param {string} id
   * @returns {Promise<import('mongoose').Document|null>}
   */
  async findById(id) {
    return Election.findById(id);
  }

  /**
   * @param {object} data
   * @returns {Promise<import('mongoose').Document>}
   */
  async create(data) {
    return Election.create(data);
  }

  /**
   * Persists in-memory changes (including candidate subdocuments).
   * @param {import('mongoose').Document} election
   * @returns {Promise<import('mongoose').Document>}
   */
  async save(election) {
    return election.save();
  }

  /**
   * @param {string} id
   * @returns {Promise<import('mongoose').Document|null>}
   */
  async deleteById(id) {
    await mirrorService.forget('elections', { _id: new mongoose.Types.ObjectId(String(id)) });
    return Election.findByIdAndDelete(id);
  }

  /**
   * @returns {Promise<import('mongoose').Document[]>}
   */
  async findPublished() {
    return Election.find({ status: { $in: ['published', 'closed'] } }).select('title status candidates._id');
  }

  async findAllForStats() {
    return Election.find().select('status startDate endDate');
  }
}

module.exports = new ElectionRepository();
