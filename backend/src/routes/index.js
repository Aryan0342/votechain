const express = require('express');
const { sendSuccess } = require('../utils/apiResponse');
const asyncHandler = require('../utils/asyncHandler');
const authRoutes = require('./authRoutes');
const verificationRoutes = require('./verificationRoutes');
const adminRoutes = require('./adminRoutes');
const electionRoutes = require('./electionRoutes');
const voteController = require('../controllers/voteController');
const { authenticate } = require('../middlewares/auth');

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
router.get('/blockchain/config', authenticate, voteController.getBlockchainConfig);

module.exports = router;
