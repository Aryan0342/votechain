const express = require('express');
const electionController = require('../controllers/electionController');
const voteController = require('../controllers/voteController');
const { authenticate, authorize } = require('../middlewares/auth');
const validate = require('../middlewares/validate');
const { ROLES } = require('../models/User');
const {
  electionIdValidator,
  createElectionValidator,
  updateElectionValidator,
  changeStatusValidator,
  addCandidateValidator,
  updateCandidateValidator,
  candidateIdValidator,
  castVoteValidator,
} = require('../validators/electionValidator');

const router = express.Router();
const adminOnly = authorize(ROLES.ADMIN, ROLES.SUPER_ADMIN);

router.use(authenticate);

router.get('/', electionController.list);

router.get('/:id', validate(electionIdValidator), electionController.get);

router.post(
  '/',
  adminOnly,
  validate(createElectionValidator),
  electionController.create,
);

router.patch(
  '/:id',
  adminOnly,
  validate(updateElectionValidator),
  electionController.update,
);

router.patch(
  '/:id/status',
  adminOnly,
  validate(changeStatusValidator),
  electionController.changeStatus,
);

router.delete(
  '/:id',
  adminOnly,
  validate(electionIdValidator),
  electionController.remove,
);

router.post(
  '/:id/candidates',
  adminOnly,
  validate(addCandidateValidator),
  electionController.addCandidate,
);

router.patch(
  '/:id/candidates/:candidateId',
  adminOnly,
  validate(updateCandidateValidator),
  electionController.updateCandidate,
);

router.delete(
  '/:id/candidates/:candidateId',
  adminOnly,
  validate(candidateIdValidator),
  electionController.removeCandidate,
);

router.post(
  '/:id/votes',
  validate(castVoteValidator),
  voteController.castVote,
);

router.get(
  '/:id/votes/me',
  validate(electionIdValidator),
  voteController.getMyReceipt,
);

router.post(
  '/:id/blockchain/sync',
  adminOnly,
  validate(electionIdValidator),
  voteController.syncBlockchain,
);

router.post(
  '/:id/blockchain/restore',
  adminOnly,
  validate(electionIdValidator),
  voteController.restoreFromBlockchain,
);

router.get(
  '/:id/results',
  validate(electionIdValidator),
  voteController.getResults,
);

module.exports = router;
