const mongoose = require('mongoose');
const { VerificationDocument } = require('../models/VerificationDocument');
const mirrorService = require('../services/mirrorService');

/**
 * Data access layer for stored verification images.
 */
class DocumentRepository {
  /**
   * Inserts or replaces the user's image of one kind.
   * @param {string} userId
   * @param {string} kind
   * @param {{ contentType: string, data: Buffer }} file
   */
  async upsert(userId, kind, file) {
    await VerificationDocument.updateOne(
      { user: userId, kind },
      {
        contentType: file.contentType,
        size: file.data.length,
        data: file.data,
        uploadedAt: new Date(),
      },
      { upsert: true },
    );
  }

  /**
   * Metadata (no binary data) of all of the user's images.
   * @param {string} userId
   * @returns {Promise<import('mongoose').Document[]>}
   */
  async deleteForUser(userId) {
    await mirrorService.forget('verificationdocuments', { user: new mongoose.Types.ObjectId(String(userId)) });
    await VerificationDocument.deleteMany({ user: userId });
  }

  async listForUser(userId) {
    return VerificationDocument.find({ user: userId }).select('kind size uploadedAt');
  }

  /**
   * @param {string} userId
   * @param {string} kind
   * @returns {Promise<import('mongoose').Document|null>} including binary data
   */
  async findWithData(userId, kind) {
    return VerificationDocument.findOne({ user: userId, kind }).select('+data');
  }
}

module.exports = new DocumentRepository();
