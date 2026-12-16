const express = require('express');
const verificationController = require('../controllers/verificationController');
const { authenticate, requireVerifiedEmail } = require('../middlewares/auth');
const validate = require('../middlewares/validate');
const { upload, imageUpload } = require('../middlewares/upload');
const { submitVerificationValidator } = require('../validators/verificationValidator');

const router = express.Router();

router.post(
  '/extract',
  authenticate,
  requireVerifiedEmail,
  upload.single('image'),
  verificationController.extractCnic,
);

router.post(
  '/documents',
  authenticate,
  requireVerifiedEmail,
  imageUpload.fields([
    { name: 'cnicFront', maxCount: 1 },
    { name: 'cnicBack', maxCount: 1 },
    { name: 'selfie', maxCount: 1 },
  ]),
  verificationController.uploadDocuments,
);

router.get('/documents', authenticate, verificationController.listDocuments);

router.post(
  '/submit',
  authenticate,
  requireVerifiedEmail,
  validate(submitVerificationValidator),
  verificationController.submitVerification,
);

router.post(
  '/cnic/check',
  authenticate,
  requireVerifiedEmail,
  validate(submitVerificationValidator),
  verificationController.checkCnic,
);

router.get('/status', authenticate, verificationController.getStatus);

module.exports = router;
