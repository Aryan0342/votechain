const electionService = require('../services/electionService');
const { sendSuccess } = require('../utils/apiResponse');
const asyncHandler = require('../utils/asyncHandler');

/**
 * HTTP handlers for election and candidate endpoints.
 */
const electionController = {
  /**
   * GET /api/v1/elections
   */
  list: asyncHandler(async (req, res) => {
    const elections = await electionService.list(req.auth.role, req.auth.sub);

    return sendSuccess(res, {
      message: 'Elections retrieved successfully',
      data: { elections },
    });
  }),

  /**
   * GET /api/v1/elections/:id
   */
  get: asyncHandler(async (req, res) => {
    const election = await electionService.get(req.params.id, req.auth.role, req.auth.sub);

    return sendSuccess(res, {
      message: 'Election retrieved successfully',
      data: { election },
    });
  }),

  /**
   * POST /api/v1/elections
   */
  create: asyncHandler(async (req, res) => {
    const election = await electionService.create(req.body, req.auth.sub);

    return sendSuccess(res, {
      statusCode: 201,
      message: 'Election created',
      data: { election },
    });
  }),

  /**
   * PATCH /api/v1/elections/:id
   */
  update: asyncHandler(async (req, res) => {
    const election = await electionService.update(req.params.id, req.body);

    return sendSuccess(res, {
      message: 'Election updated',
      data: { election },
    });
  }),

  /**
   * PATCH /api/v1/elections/:id/status
   */
  changeStatus: asyncHandler(async (req, res) => {
    const election = await electionService.changeStatus(
      req.params.id,
      req.body.status,
    );

    return sendSuccess(res, {
      message: 'Election status updated',
      data: { election },
    });
  }),

  /**
   * DELETE /api/v1/elections/:id
   */
  remove: asyncHandler(async (req, res) => {
    await electionService.remove(req.params.id);

    return sendSuccess(res, { message: 'Election deleted' });
  }),

  /**
   * POST /api/v1/elections/:id/candidates
   */
  addCandidate: asyncHandler(async (req, res) => {
    const election = await electionService.addCandidate(req.params.id, req.body);

    return sendSuccess(res, {
      statusCode: 201,
      message: 'Candidate added',
      data: { election },
    });
  }),

  /**
   * PATCH /api/v1/elections/:id/candidates/:candidateId
   */
  updateCandidate: asyncHandler(async (req, res) => {
    const election = await electionService.updateCandidate(
      req.params.id,
      req.params.candidateId,
      req.body,
    );

    return sendSuccess(res, {
      message: 'Candidate updated',
      data: { election },
    });
  }),

  /**
   * DELETE /api/v1/elections/:id/candidates/:candidateId
   */
  removeCandidate: asyncHandler(async (req, res) => {
    const election = await electionService.removeCandidate(
      req.params.id,
      req.params.candidateId,
    );

    return sendSuccess(res, {
      message: 'Candidate removed',
      data: { election },
    });
  }),
};

module.exports = electionController;
