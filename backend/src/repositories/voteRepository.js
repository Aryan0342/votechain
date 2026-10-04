const mongoose = require('mongoose');
const { Vote } = require('../models/Vote');
const mirrorService = require('../services/mirrorService');

/**
 * Data access layer for cast votes.
 */
class VoteRepository {
  /**
   * @param {string} electionId
   * @param {string} voterId
   * @returns {Promise<import('mongoose').Document|null>}
   */
  async findByElectionAndVoter(electionId, voterId) {
    return Vote.findOne({ election: electionId, voter: voterId });
  }

  /**
   * @param {string} voterId
   * @returns {Promise<import('mongoose').Document[]>}
   */
  async findByVoter(voterId) {
    return Vote.find({ voter: voterId }).select('election');
  }

  /**
   * Last vote in an election's chain.
   * @param {string} electionId
   * @returns {Promise<import('mongoose').Document|null>}
   */
  async findLatest(electionId) {
    return Vote.findOne({ election: electionId }).sort({ sequence: -1 });
  }

  /**
   * @param {object} data
   * @returns {Promise<import('mongoose').Document>}
   */
  async create(data) {
    return Vote.create(data);
  }

  /**
   * Full chain in order, for ledger verification.
   * @param {string} electionId
   * @returns {Promise<import('mongoose').Document[]>}
   */
  async findChain(electionId) {
    return Vote.find({ election: electionId }).sort({ sequence: 1 });
  }

  /**
   * Replaces every vote of an election in one go (used only to rebuild the
   * ledger from the blockchain). The model blocks deletes on purpose, so this
   * talks to the collection directly; if the new votes cannot be written the
   * old ones are put back.
   * @param {string} electionId
   * @param {object[]} docs plain vote documents with ObjectId fields
   * @returns {Promise<void>}
   */
  async replaceAllForElection(electionId, docs) {
    const filter = { election: new mongoose.Types.ObjectId(String(electionId)) };
    const previous = await Vote.collection.find(filter).toArray();
    // These rows are replaced on purpose: the backup must not bring the old ones back.
    await mirrorService.forget('votes', filter);

    await Vote.collection.deleteMany(filter);

    try {
      if (docs.length) await Vote.collection.insertMany(docs);
    } catch (error) {
      await Vote.collection.deleteMany(filter);
      if (previous.length) await Vote.collection.insertMany(previous);
      throw error;
    }
  }

  /**
   * Votes still waiting to be written to the blockchain, oldest first.
   * @param {string} electionId
   * @returns {Promise<import('mongoose').Document[]>}
   */
  async findPending(electionId) {
    return Vote.find({ election: electionId, chainStatus: 'pending' }).sort({ sequence: 1 });
  }

  /**
   * Votes still waiting for the blockchain across all elections, oldest first.
   * @param {number} limit
   * @returns {Promise<import('mongoose').Document[]>}
   */
  async countPending() {
    return Vote.countDocuments({ chainStatus: 'pending' });
  }

  /**
   * @param {number} limit
   * @returns {Promise<import('mongoose').Document[]>}
   */
  async findAllPending(limit) {
    return Vote.find({ chainStatus: 'pending' }).sort({ castAt: 1 }).limit(limit);
  }

  /**
   * Votes whose transaction was broadcast long ago but never confirmed
   * (for example the server restarted before the confirmation arrived).
   * @param {Date} before
   * @param {number} limit
   * @returns {Promise<import('mongoose').Document[]>}
   */
  async findStuckSubmitted(before, limit) {
    return Vote.find({ chainStatus: 'submitted', castAt: { $lt: before } })
      .sort({ castAt: 1 })
      .limit(limit);
  }

  /**
   * Vote counts per candidate.
   * @param {string} electionId
   * @returns {Promise<Array<{ _id: import('mongoose').Types.ObjectId, count: number }>>}
   */
  async countByCandidate(electionId) {
    return Vote.aggregate([
      { $match: { election: new mongoose.Types.ObjectId(electionId) } },
      { $group: { _id: '$candidateId', count: { $sum: 1 } } },
    ]);
  }

  /**
   * Vote counts per election.
   * @returns {Promise<Array<{ _id: import('mongoose').Types.ObjectId, count: number }>>}
   */
  async countByElection() {
    return Vote.aggregate([{ $group: { _id: '$election', count: { $sum: 1 } } }]);
  }

  /**
   * @returns {Promise<number>}
   */
  async countAll() {
    return Vote.countDocuments();
  }
}

module.exports = new VoteRepository();
