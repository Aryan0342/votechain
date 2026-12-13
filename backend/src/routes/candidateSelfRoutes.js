const express = require('express');
const { body, param } = require('express-validator');
const controller = require('../controllers/candidateSelfController');
const audit = require('../controllers/auditController');
const { COMPLAINT_CATEGORIES } = require('../models/Complaint');
const { authenticate, authorize } = require('../middlewares/auth');
const validate = require('../middlewares/validate');
const { ROLES } = require('../models/User');

const router = express.Router();

router.use(authenticate, authorize(ROLES.CANDIDATE));

router.get('/me', controller.getMe);

router.patch(
  '/me',
  validate([
    body('manifesto').optional().trim().isLength({ max: 2000 }).withMessage('Manifesto must not exceed 2000 characters'),
    body('symbolImage').optional().isString().isLength({ max: 150000 }).withMessage('Picture is too large'),
  ]),
  controller.updateMe,
);

router.patch(
  '/password',
  validate([
    body('currentPassword').notEmpty().withMessage('Current password is required'),
    body('newPassword').isLength({ min: 8 }).withMessage('New password must be at least 8 characters'),
  ]),
  controller.changePassword,
);

// Concerns a candidate raises with the election office.
router.get('/complaints', audit.listMine);
router.post(
  '/complaints',
  validate([
    body('category').isIn(Object.values(COMPLAINT_CATEGORIES)).withMessage('Choose what the concern is about'),
    body('subject').trim().isLength({ min: 3, max: 120 }).withMessage('Subject must be 3-120 characters'),
    body('description').trim().isLength({ min: 10, max: 2000 }).withMessage('Describe the concern in 10-2000 characters'),
    body('electionId').optional({ nullable: true, checkFalsy: true }).isMongoId().withMessage('Invalid election'),
  ]),
  audit.create,
);

router.post('/complaints/read', audit.markRead);
router.post('/complaints/:id/reopen', validate([param('id').isMongoId().withMessage('Invalid id')]), audit.reopen);

// Audit report of a finished election the candidate stood in ("verify the result").
const electionId = validate([param('id').isMongoId().withMessage('Invalid election id')]);
router.get('/elections/:id/audit', electionId, audit.candidateAudit.json);
router.get('/elections/:id/audit.pdf', electionId, audit.candidateAudit.pdf);
router.get('/elections/:id/audit.csv', electionId, audit.candidateAudit.csv);

module.exports = router;
