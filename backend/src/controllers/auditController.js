const auditService = require('../services/auditService');
const auditExport = require('../services/auditExport');
const complaintService = require('../services/complaintService');
const { sendSuccess } = require('../utils/apiResponse');
const asyncHandler = require('../utils/asyncHandler');

const fileName = (report, extension) =>
  `audit-${report.election.title.replace(/[^a-z0-9]+/gi, '-').replace(/^-|-$/g, '').toLowerCase() || 'election'}.${extension}`;

function sendFile(res, { type, name, body }) {
  res.setHeader('Content-Type', type);
  res.setHeader('Content-Disposition', `attachment; filename="${name}"`);
  res.setHeader('Cache-Control', 'no-store');
  return res.send(body);
}

/** @param {boolean} forCandidate candidates may only audit finished elections they stood in */
function auditHandlers(forCandidate) {
  const guard = async (req) => {
    if (forCandidate) await complaintService.assertCandidateMayAudit(req.auth.sub, req.params.id);
    return { requireFinished: forCandidate };
  };

  return {
    json: asyncHandler(async (req, res) => {
      const options = await guard(req);
      return sendSuccess(res, { message: 'Audit report', data: { report: await auditService.build(req.params.id, options) } });
    }),
    pdf: asyncHandler(async (req, res) => {
      const options = await guard(req);
      const report = await auditService.build(req.params.id, options);
      return sendFile(res, { type: 'application/pdf', name: fileName(report, 'pdf'), body: await auditExport.toPdf(report) });
    }),
    csv: asyncHandler(async (req, res) => {
      const options = await guard(req);
      const report = await auditService.build(req.params.id, options);
      const rows = await auditService.ledgerRows(req.params.id);
      return sendFile(res, { type: 'text/csv; charset=utf-8', name: fileName(report, 'csv'), body: auditExport.toCsv(rows) });
    }),
  };
}

module.exports = {
  candidateAudit: auditHandlers(true),
  adminAudit: auditHandlers(false),

  // Candidate concerns
  listMine: asyncHandler(async (req, res) =>
    sendSuccess(res, { message: 'Concerns', data: { complaints: await complaintService.listForCandidate(req.auth.sub) } }),
  ),
  create: asyncHandler(async (req, res) =>
    sendSuccess(res, { statusCode: 201, message: 'Concern sent', data: { complaint: await complaintService.create(req.auth.sub, req.body) } }),
  ),

  reopen: asyncHandler(async (req, res) =>
    sendSuccess(res, { message: 'Concern reopened', data: { complaint: await complaintService.reopen(req.auth.sub, req.params.id, req.body.note) } }),
  ),
  markRead: asyncHandler(async (req, res) => {
    await complaintService.markRead(req.auth.sub);
    return sendSuccess(res, { message: 'OK' });
  }),

  // Admin
  adminList: asyncHandler(async (req, res) =>
    sendSuccess(res, { message: 'Concerns', data: await complaintService.listForAdmin({ status: req.query.status }) }),
  ),
  adminGet: asyncHandler(async (req, res) =>
    sendSuccess(res, { message: 'Concern', data: { complaint: await complaintService.get(req.params.id) } }),
  ),
  adminRespond: asyncHandler(async (req, res) =>
    sendSuccess(res, {
      message: 'Concern updated',
      data: { complaint: await complaintService.respond(req.params.id, req.auth.sub, req.body) },
    }),
  ),
};
