const candidateService = require('../services/candidateService');
const accounts = require('../services/candidateAccountService');
const { sendSuccess } = require('../utils/apiResponse');
const asyncHandler = require('../utils/asyncHandler');

/** HTTP handlers for the standalone candidate list. */
module.exports = {
  list: asyncHandler(async (_req, res) =>
    sendSuccess(res, { message: 'Candidates retrieved', data: { candidates: await candidateService.list() } }),
  ),
  create: asyncHandler(async (req, res) =>
    sendSuccess(res, {
      statusCode: 201,
      message: 'Candidate saved',
      data: { candidate: await candidateService.create(req.body) },
    }),
  ),
  update: asyncHandler(async (req, res) =>
    sendSuccess(res, {
      message: 'Candidate updated',
      data: { candidate: await candidateService.update(req.params.id, req.body) },
    }),
  ),
  saveAccount: asyncHandler(async (req, res) => {
    const account = await accounts.saveAccount(req.params.id, req.body);
    return sendSuccess(res, {
      statusCode: account.created ? 201 : 200,
      message: account.created ? 'Candidate login created' : 'Candidate login updated',
      data: { account: { email: account.email } },
    });
  }),
  removeAccount: asyncHandler(async (req, res) => {
    await accounts.removeAccount(req.params.id);
    return sendSuccess(res, { message: 'Candidate login removed', data: {} });
  }),
  remove: asyncHandler(async (req, res) => {
    await candidateService.remove(req.params.id);
    return sendSuccess(res, { message: 'Candidate deleted', data: {} });
  }),
};
