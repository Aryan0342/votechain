const express = require('express');
const { sendSuccess } = require('../utils/apiResponse');
const asyncHandler = require('../utils/asyncHandler');
const authRoutes = require('./authRoutes');
const verificationRoutes = require('./verificationRoutes');
const adminRoutes = require('./adminRoutes');
const electionRoutes = require('./electionRoutes');
const candidateRoutes = require('./candidateRoutes');
const candidateSelfRoutes = require('./candidateSelfRoutes');
const voteController = require('../controllers/voteController');
const { authenticate, authorize } = require('../middlewares/auth');
const { ROLES } = require('../models/User');

const router = express.Router();

/**
 * Infrastructure health probe — not a business API endpoint.
 */
router.get(
  '/health',
  asyncHandler(async (_req, res) => {
    return sendSuccess(res, {
      message: 'VoteChain API is running',
      data: {
        status: 'ok',
        timestamp: new Date().toISOString(),
      },
    });
  }),
);

router.use('/auth', authRoutes);
router.use('/verification', verificationRoutes);
router.use('/admin', adminRoutes);
router.use('/elections', electionRoutes);
router.use('/candidates', candidateRoutes);
router.use('/candidate', candidateSelfRoutes);
router.get('/blockchain/config', authenticate, voteController.getBlockchainConfig);
router.get(
  '/blockchain/status',
  authenticate,
  authorize(ROLES.ADMIN, ROLES.SUPER_ADMIN),
  voteController.getBlockchainStatus,
);

module.exports = router;
