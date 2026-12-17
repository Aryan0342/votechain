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
const registryService = require('./registryService');
const VoterRegistry = require('../models/VoterRegistry');
const voteRepository = require('../repositories/voteRepository');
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
    const entry = voter.registryId ? await VoterRegistry.findById(voter.registryId, { hasPortrait: 1 }).lean() : null;
    const { status, score, attempts } = voter.faceMatch || {};
    return {
      ...voter.toJSON(),
      documents,
      registryHasPortrait: Boolean(entry && entry.hasPortrait),
      faceMatch: status ? { status, score, attempts } : null,
    };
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
   * Sets a voter's verification state by hand: approve, reject (with a
   * reason), send back for review, or reset so the voter can start again.
   * @param {string} voterId
   * @param {string} adminId
   * @param {{ status: string, reason?: string }} input
   * @returns {Promise<object>}
   */
  async setVoterStatus(voterId, adminId, { status, reason }) {
    const voter = await adminRepository.findVoterById(voterId);

    if (!voter) {
      throw new AppError('Voter not found', 404);
    }

    const updates = {
      approved: {
        approvalStatus: APPROVAL_STATUSES.APPROVED,
        verificationStatus: VERIFICATION_STATUSES.VERIFIED,
        $unset: { rejectionReason: 1 },
      },
      rejected: {
        approvalStatus: APPROVAL_STATUSES.REJECTED,
        verificationStatus: VERIFICATION_STATUSES.REJECTED,
        rejectionReason: reason,
      },
      pending: {
        approvalStatus: APPROVAL_STATUSES.PENDING,
        verificationStatus: VERIFICATION_STATUSES.PENDING,
        $unset: { rejectionReason: 1 },
      },
      not_started: {
        approvalStatus: APPROVAL_STATUSES.PENDING,
        verificationStatus: VERIFICATION_STATUSES.NOT_STARTED,
        $unset: { rejectionReason: 1, faceMatch: 1 },
      },
    }[status];

    if (!updates) {
      throw new AppError('Unknown status', 422);
    }

    if (status === 'pending' && !voter.cnic) {
      throw new AppError(
        'This voter has not submitted a CNIC yet, so there is nothing to review',
        409,
      );
    }

    const updated = await adminRepository.updateVoter(voterId, {
      ...updates,
      reviewedAt: new Date(),
      reviewedBy: adminId,
    });

    return updated.toJSON();
  }

  /**
   * Deletes a voter account and its uploaded documents. A voter who has cast
   * votes is kept: the vote ledger must stay complete and verifiable.
   * @param {string} voterId
   * @returns {Promise<void>}
   */
  async deleteVoter(voterId) {
    const voter = await adminRepository.findVoterById(voterId);

    if (!voter) {
      throw new AppError('Voter not found', 404);
    }

    const votes = await voteRepository.findByVoter(voterId);

    if (votes.length > 0) {
      throw new AppError(
        'This voter has already voted, so the account must stay for the vote ledger. Reject the verification instead.',
        409,
      );
    }

    await documentRepository.deleteForUser(voterId);
    await adminRepository.deleteVoter(voterId);
    await registryService.release(voter.registryId);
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
