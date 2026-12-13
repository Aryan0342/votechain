const candidateAccountService = require('../services/candidateAccountService');
const { sendSuccess } = require('../utils/apiResponse');
const asyncHandler = require('../utils/asyncHandler');

/** HTTP handlers for a signed-in candidate. */
module.exports = {
  getMe: asyncHandler(async (req, res) =>
    sendSuccess(res, { message: 'Candidate retrieved', data: await candidateAccountService.getMe(req.auth.sub) }),
  ),
  updateMe: asyncHandler(async (req, res) =>
    sendSuccess(res, {
      message: 'Profile updated',
      data: await candidateAccountService.updateMe(req.auth.sub, req.body),
    }),
  ),
  changePassword: asyncHandler(async (req, res) => {
    await candidateAccountService.changePassword(req.auth.sub, req.body);
    return sendSuccess(res, { message: 'Password changed', data: {} });
  }),
};
