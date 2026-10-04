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

const router = express.Router();

router.use(authenticate, authorize(ROLES.ADMIN, ROLES.SUPER_ADMIN));

router.get('/stats', adminController.getStats);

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
