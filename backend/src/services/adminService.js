const adminRepository = require('../repositories/adminRepository');
const electionRepository = require('../repositories/electionRepository');
const voteService = require('./voteService');
const verificationService = require('./verificationService');
const documentRepository = require('../repositories/documentRepository');
const { DOCUMENT_KINDS } = require('../models/VerificationDocument');

/** URL segment → stored document kind. */
const DOCUMENT_PATHS = Object.freeze({
  cnicFront: DOCUMENT_KINDS.CNIC_FRONT,
  cnicBack: DOCUMENT_KINDS.CNIC_BACK,
  selfie: DOCUMENT_KINDS.SELFIE,
});
const AppError = require('../utils/AppError');
const {
  APPROVAL_STATUSES,
  VERIFICATION_STATUSES,
} = require('../models/User');
const { ELECTION_PHASES } = require('../models/Election');

const MAX_PAGE_SIZE = 100;

/**
 * Business logic for admin review of voter verification submissions.
 */
class AdminService {
  /**
   * @param {object} params
   * @returns {Promise<object>}
   */
  async listVoters(params) {
    const page = Math.max(Number(params.page) || 1, 1);
    const limit = Math.min(Math.max(Number(params.limit) || 20, 1), MAX_PAGE_SIZE);

    const { items, total } = await adminRepository.findVoters({
      verificationStatus: params.verificationStatus,
      approvalStatus: params.approvalStatus,
      search: params.search?.trim(),
      page,
      limit,
    });

    return {
      items: items.map((user) => user.toJSON()),
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.max(Math.ceil(total / limit), 1),
      },
    };
  }

  /**
   * @param {string} voterId
   * @returns {Promise<object>}
   */
  async getVoter(voterId) {
    const voter = await adminRepository.findVoterById(voterId);

    if (!voter) {
      throw new AppError('Voter not found', 404);
    }

    const documents = await verificationService.listDocuments(voterId);
    return { ...voter.toJSON(), documents };
  }

  /**
   * Binary image of a voter's identity document.
   * @param {string} voterId
   * @param {string} documentName cnicFront | cnicBack | selfie
   * @returns {Promise<{ contentType: string, data: Buffer }>}
   */
  async getVoterDocument(voterId, documentName) {
    const kind = DOCUMENT_PATHS[documentName];

    if (!kind || !(await adminRepository.findVoterById(voterId))) {
      throw new AppError('Document not found', 404);
    }

    const document = await documentRepository.findWithData(voterId, kind);

    if (!document) {
      throw new AppError('Document not found', 404);
    }

    return { contentType: document.contentType, data: document.data };
  }

  /**
   * Approves a voter whose verification is awaiting review.
   * @param {string} voterId
   * @param {string} adminId
   * @returns {Promise<object>}
   */
  async approveVoter(voterId, adminId) {
    await this.assertAwaitingReview(voterId);

    const voter = await adminRepository.updateVoter(voterId, {
      approvalStatus: APPROVAL_STATUSES.APPROVED,
      verificationStatus: VERIFICATION_STATUSES.VERIFIED,
      reviewedAt: new Date(),
      reviewedBy: adminId,
      $unset: { rejectionReason: 1 },
    });

    return voter.toJSON();
  }

  /**
   * Rejects a voter's verification; the voter may resubmit afterwards.
   * @param {string} voterId
   * @param {string} adminId
   * @param {string} reason
   * @returns {Promise<object>}
   */
  async rejectVoter(voterId, adminId, reason) {
    await this.assertAwaitingReview(voterId);

    const voter = await adminRepository.updateVoter(voterId, {
      approvalStatus: APPROVAL_STATUSES.REJECTED,
      verificationStatus: VERIFICATION_STATUSES.REJECTED,
      rejectionReason: reason,
      reviewedAt: new Date(),
      reviewedBy: adminId,
    });

    return voter.toJSON();
  }

  /**
   * Dashboard summary counts.
   * @returns {Promise<object>}
   */
  async getStats() {
    const [voters, elections, votesCast] = await Promise.all([
      adminRepository.countVoters(),
      electionRepository.findAllForStats(),
      voteService.totalVotes(),
    ]);

    const electionCounts = Object.values(ELECTION_PHASES).reduce(
      (counts, phase) => ({ ...counts, [phase]: 0 }),
      { total: elections.length },
    );

    elections.forEach((election) => {
      electionCounts[election.phase] += 1;
    });

    return { voters, elections: electionCounts, votesCast };
  }

  /**
   * @param {string} voterId
   */
  async assertAwaitingReview(voterId) {
    const voter = await adminRepository.findVoterById(voterId);

    if (!voter) {
      throw new AppError('Voter not found', 404);
    }

    if (voter.verificationStatus !== VERIFICATION_STATUSES.PENDING) {
      throw new AppError('Only submitted verifications can be reviewed', 409);
    }
  }
}

module.exports = new AdminService();
