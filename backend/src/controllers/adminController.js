const adminService = require('../services/adminService');
const { sendSuccess } = require('../utils/apiResponse');
const asyncHandler = require('../utils/asyncHandler');

/**
 * HTTP handlers for admin voter review endpoints.
 */
const adminController = {
  /**
   * GET /api/v1/admin/stats
   */
  getStats: asyncHandler(async (_req, res) => {
    const stats = await adminService.getStats();

    return sendSuccess(res, {
      message: 'Stats retrieved successfully',
      data: { stats },
    });
  }),

  /**
   * GET /api/v1/admin/voters
   */
  listVoters: asyncHandler(async (req, res) => {
    const result = await adminService.listVoters(req.query);

    return sendSuccess(res, {
      message: 'Voters retrieved successfully',
      data: result,
    });
  }),

  /**
   * GET /api/v1/admin/voters/:id
   */
  getVoter: asyncHandler(async (req, res) => {
    const voter = await adminService.getVoter(req.params.id);

    return sendSuccess(res, {
      message: 'Voter retrieved successfully',
      data: { voter },
    });
  }),

  /**
   * GET /api/v1/admin/voters/:id/documents/:document
   */
  getVoterDocument: asyncHandler(async (req, res) => {
    const { contentType, data } = await adminService.getVoterDocument(
      req.params.id,
      req.params.document,
    );

    res.set({
      'Content-Type': contentType,
      'Cache-Control': 'private, no-store',
    });
    return res.send(data);
  }),

  /**
   * PATCH /api/v1/admin/voters/:id/approve
   */
  approveVoter: asyncHandler(async (req, res) => {
    const voter = await adminService.approveVoter(req.params.id, req.auth.sub);

    return sendSuccess(res, {
      message: 'Voter approved',
      data: { voter },
    });
  }),

  /**
   * PATCH /api/v1/admin/voters/:id/status
   */
  setVoterStatus: asyncHandler(async (req, res) => {
    const voter = await adminService.setVoterStatus(
      req.params.id,
      req.auth.sub,
      req.body,
    );

    return sendSuccess(res, {
      message: 'Voter status updated',
      data: { voter },
    });
  }),

  /**
   * DELETE /api/v1/admin/voters/:id
   */
  deleteVoter: asyncHandler(async (req, res) => {
    await adminService.deleteVoter(req.params.id);

    return sendSuccess(res, { message: 'Voter deleted' });
  }),

  /**
   * PATCH /api/v1/admin/voters/:id/reject
   */
  rejectVoter: asyncHandler(async (req, res) => {
    const voter = await adminService.rejectVoter(
      req.params.id,
      req.auth.sub,
      req.body.reason,
    );

    return sendSuccess(res, {
      message: 'Voter rejected',
      data: { voter },
    });
  }),
};

module.exports = adminController;
