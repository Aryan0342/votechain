const registryService = require('../services/registryService');
const { sendSuccess } = require('../utils/apiResponse');
const asyncHandler = require('../utils/asyncHandler');

/** HTTP handlers for the voter list (admin only). */
module.exports = {
  list: asyncHandler(async (req, res) =>
    sendSuccess(res, { message: 'Voter list retrieved', data: await registryService.list(req.query) }),
  ),
  create: asyncHandler(async (req, res) =>
    sendSuccess(res, { statusCode: 201, message: 'Added to the voter list', data: { entry: await registryService.create(req.body) } }),
  ),
  update: asyncHandler(async (req, res) =>
    sendSuccess(res, { message: 'Voter list updated', data: { entry: await registryService.update(req.params.id, req.body) } }),
  ),
  remove: asyncHandler(async (req, res) => {
    await registryService.remove(req.params.id);
    return sendSuccess(res, { message: 'Removed from the voter list', data: {} });
  }),
  groups: asyncHandler(async (_req, res) =>
    sendSuccess(res, { message: 'Groups retrieved', data: { groups: await registryService.groupNames() } }),
  ),
  importMany: asyncHandler(async (req, res) =>
    sendSuccess(res, { message: 'Import finished', data: await registryService.importMany(req.body.rows) }),
  ),
};
