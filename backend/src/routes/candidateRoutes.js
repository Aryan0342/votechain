const express = require('express');
const { param, body } = require('express-validator');
const candidateController = require('../controllers/candidateController');
const { authenticate, authorize } = require('../middlewares/auth');
const validate = require('../middlewares/validate');
const { ROLES } = require('../models/User');
const { candidateFields } = require('../validators/electionValidator');

const router = express.Router();
const idParam = param('id').isMongoId().withMessage('Invalid candidate id');

router.use(authenticate, authorize(ROLES.ADMIN, ROLES.SUPER_ADMIN));

router.get('/', candidateController.list);
router.post('/', validate(candidateFields(true)), candidateController.create);
router.patch('/:id', validate([idParam, ...candidateFields(false)]), candidateController.update);
router.put(
  '/:id/account',
  validate([
    idParam,
    body('email').trim().isEmail().withMessage('A valid email address is required').normalizeEmail(),
    body('password').isLength({ min: 8 }).withMessage('Password must be at least 8 characters'),
  ]),
  candidateController.saveAccount,
);
router.delete('/:id/account', validate([idParam]), candidateController.removeAccount);
router.delete('/:id', validate([idParam]), candidateController.remove);

module.exports = router;
