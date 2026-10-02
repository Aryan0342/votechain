const voteService = require('../services/voteService');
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
};

module.exports = voteController;
