const express = require('express');
const authController = require('../controllers/authController');
const validate = require('../middlewares/validate');
const { authenticate } = require('../middlewares/auth');
const {
  registerValidator,
  loginValidator,
  emailCodeValidator,
  changeEmailValidator,
} = require('../validators/authValidator');

const router = express.Router();

router.post(
  '/register',
  validate(registerValidator),
  authController.register,
);

router.post('/login', validate(loginValidator), authController.login);

router.get('/me', authenticate, authController.getMe);

router.post('/email/send-code', authenticate, authController.sendEmailCode);
router.post('/email/verify', authenticate, validate(emailCodeValidator), authController.verifyEmail);
router.post('/email/change', authenticate, validate(changeEmailValidator), authController.changeEmail);

module.exports = router;
