const voteService = require('../services/voteService');
const blockchainService = require('../services/blockchainService');
const mirrorService = require('../services/mirrorService');
const { sendSuccess } = require('../utils/apiResponse');
const asyncHandler = require('../utils/asyncHandler');

/**
 * HTTP handlers for voting and results.
 */
const voteController = {
  /**
   * POST /api/v1/elections/:id/votes
   */
  castVote: asyncHandler(async (req, res) => {
    const receipt = await voteService.castVote(
      req.params.id,
      req.auth.sub,
      req.body.candidateId,
    );

    return sendSuccess(res, {
      statusCode: 201,
      message: 'Vote recorded',
      data: { receipt },
    });
  }),

  /**
   * GET /api/v1/elections/:id/votes/me
   */
  getMyReceipt: asyncHandler(async (req, res) => {
    const receipt = await voteService.getMyReceipt(req.params.id, req.auth.sub);

    return sendSuccess(res, {
      message: 'Receipt retrieved successfully',
      data: { receipt },
    });
  }),

  /**
   * GET /api/v1/elections/:id/results
   */
  getResults: asyncHandler(async (req, res) => {
    const results = await voteService.getResults(req.params.id, req.auth.role);

    return sendSuccess(res, {
      message: 'Results retrieved successfully',
      data: { results },
    });
  }),

  /**
   * POST /api/v1/elections/:id/blockchain/sync (admin)
   */
  syncBlockchain: asyncHandler(async (req, res) => {
    const summary = await voteService.syncPending(req.params.id);

    return sendSuccess(res, {
      message: 'Pending votes sent to the blockchain',
      data: { summary },
    });
  }),

  /**
   * POST /api/v1/elections/:id/blockchain/restore (admin)
   */
  restoreFromBlockchain: asyncHandler(async (req, res) => {
    const summary = await voteService.restoreFromBlockchain(req.params.id);

    return sendSuccess(res, {
      message: summary.message,
      data: { summary },
    });
  }),

  /**
   * GET /api/v1/blockchain/status (admin)
   */
  getBlockchainStatus: asyncHandler(async (_req, res) => {
    return sendSuccess(res, {
      message: 'Blockchain status retrieved successfully',
      data: {
        status: {
          ...(await voteService.blockchainHealth()),
          backup: mirrorService.status,
        },
      },
    });
  }),

  /**
   * GET /api/v1/blockchain/config
   */
  getBlockchainConfig: asyncHandler(async (_req, res) => {
    return sendSuccess(res, {
      message: 'Blockchain configuration retrieved successfully',
      data: { blockchain: blockchainService.getConfig() },
    });
  }),
};

module.exports = voteController;
