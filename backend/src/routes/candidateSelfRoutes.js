const express = require('express');
const { body } = require('express-validator');
const controller = require('../controllers/candidateSelfController');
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

module.exports = router;
