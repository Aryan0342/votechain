const authService = require('../services/authService');
const { sendSuccess } = require('../utils/apiResponse');
const asyncHandler = require('../utils/asyncHandler');

/**
 * HTTP handlers for authentication endpoints.
 */
const authController = {
  /**
   * POST /api/v1/auth/register
   */
  register: asyncHandler(async (req, res) => {
    const user = await authService.register(req.body);

    return sendSuccess(res, {
      statusCode: 201,
      message: 'Registration successful',
      data: { user },
    });
  }),

  /**
   * POST /api/v1/auth/login
   */
  login: asyncHandler(async (req, res) => {
    const { user, token } = await authService.login(req.body);

    return sendSuccess(res, {
      message: 'Login successful',
      data: { user, token },
    });
  }),

  /**
   * GET /api/v1/auth/me
   */
  getMe: asyncHandler(async (req, res) => {
    const user = await authService.getProfile(req.auth.sub);

    return sendSuccess(res, {
      message: 'Profile retrieved successfully',
      data: { user },
    });
  }),

  /**
   * POST /api/v1/auth/email/send-code
   */
  sendEmailCode: asyncHandler(async (req, res) => {
    const data = await authService.sendEmailCode(req.auth.sub);

    return sendSuccess(res, {
      message: data.sent ? 'Verification code sent' : 'No new code was sent',
      data,
    });
  }),

  /**
   * POST /api/v1/auth/email/verify
   */
  verifyEmail: asyncHandler(async (req, res) => {
    const user = await authService.verifyEmail(req.auth.sub, req.body.code);

    return sendSuccess(res, { message: 'Email verified', data: { user } });
  }),

  /**
   * POST /api/v1/auth/email/change
   */
  changeEmail: asyncHandler(async (req, res) => {
    const user = await authService.changeEmail(req.auth.sub, req.body.email);

    return sendSuccess(res, { message: 'Email address changed', data: { user } });
  }),
};

module.exports = authController;
