const express = require('express');
const { param } = require('express-validator');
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
router.delete('/:id', validate([idParam]), candidateController.remove);

module.exports = router;
