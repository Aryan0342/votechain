const express = require('express');
const adminController = require('../controllers/adminController');
const { authenticate, authorize } = require('../middlewares/auth');
const validate = require('../middlewares/validate');
const { ROLES } = require('../models/User');
const {
  listVotersValidator,
  voterIdValidator,
  voterDocumentValidator,
  rejectVoterValidator,
  setVoterStatusValidator,
} = require('../validators/adminValidator');

const registryController = require('../controllers/registryController');
const audit = require('../controllers/auditController');
const { param } = require('express-validator');

const router = express.Router();

router.use(authenticate, authorize(ROLES.ADMIN, ROLES.SUPER_ADMIN));

router.get('/stats', adminController.getStats);

// Candidate concerns and election audits.
router.get('/complaints', audit.adminList);
router.get('/complaints/:id', validate([param('id').isMongoId().withMessage('Invalid id')]), audit.adminGet);
router.patch('/complaints/:id', validate([param('id').isMongoId().withMessage('Invalid id')]), audit.adminRespond);
const auditId = validate([param('id').isMongoId().withMessage('Invalid election id')]);
router.get('/elections/:id/audit', auditId, audit.adminAudit.json);
router.get('/elections/:id/audit.pdf', auditId, audit.adminAudit.pdf);
router.get('/elections/:id/audit.csv', auditId, audit.adminAudit.csv);

// The voter list new registrations are checked against.
router.get('/registry', registryController.list);
router.get('/registry/groups', registryController.groups);
const registryId = validate([param('id').isMongoId().withMessage('Invalid id')]);
router.put('/registry/portrait-by-cnic', registryController.setPortraitByCnic);
router.put('/registry/:id/portrait', registryId, registryController.setPortrait);
router.delete('/registry/:id/portrait', registryId, registryController.clearPortrait);
router.get('/registry/:id/portrait', registryId, registryController.portrait);
router.get('/voters/:id/registry-portrait', registryId, registryController.voterPortrait);
router.post('/registry', registryController.create);
router.post('/registry/import', registryController.importMany);
router.patch(
  '/registry/:id',
  validate([param('id').isMongoId().withMessage('Invalid id')]),
  registryController.update,
);
router.delete(
  '/registry/:id',
  validate([param('id').isMongoId().withMessage('Invalid id')]),
  registryController.remove,
);

router.get('/voters', validate(listVotersValidator), adminController.listVoters);

router.get('/voters/:id', validate(voterIdValidator), adminController.getVoter);

router.get(
  '/voters/:id/documents/:document',
  validate(voterDocumentValidator),
  adminController.getVoterDocument,
);

router.patch(
  '/voters/:id/approve',
  validate(voterIdValidator),
  adminController.approveVoter,
);

router.patch(
  '/voters/:id/reject',
  validate(rejectVoterValidator),
  adminController.rejectVoter,
);

router.patch(
  '/voters/:id/status',
  validate(setVoterStatusValidator),
  adminController.setVoterStatus,
);

router.delete(
  '/voters/:id',
  validate(voterIdValidator),
  adminController.deleteVoter,
);

module.exports = router;
