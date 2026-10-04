const { body, param, query } = require('express-validator');
const {
  APPROVAL_STATUSES,
  VERIFICATION_STATUSES,
} = require('../models/User');

const voterIdParam = param('id').isMongoId().withMessage('Invalid voter id');

const listVotersValidator = [
  query('verificationStatus')
    .optional({ values: 'falsy' })
    .isIn(Object.values(VERIFICATION_STATUSES))
    .withMessage('Invalid verification status'),
  query('approvalStatus')
    .optional({ values: 'falsy' })
    .isIn(Object.values(APPROVAL_STATUSES))
    .withMessage('Invalid approval status'),
  query('search')
    .optional({ values: 'falsy' })
    .isString()
    .isLength({ max: 120 })
    .withMessage('Search must not exceed 120 characters'),
  query('page')
    .optional({ values: 'falsy' })
    .isInt({ min: 1 })
    .withMessage('Page must be a positive integer'),
  query('limit')
    .optional({ values: 'falsy' })
    .isInt({ min: 1, max: 100 })
    .withMessage('Limit must be between 1 and 100'),
];

const voterIdValidator = [voterIdParam];

const voterDocumentValidator = [
  voterIdParam,
  param('document')
    .isIn(['cnicFront', 'cnicBack', 'selfie'])
    .withMessage('Unknown document'),
];

const rejectVoterValidator = [
  voterIdParam,
  body('reason')
    .trim()
    .notEmpty()
    .withMessage('A rejection reason is required')
    .isLength({ max: 500 })
    .withMessage('Reason must not exceed 500 characters'),
];

const setVoterStatusValidator = [
  voterIdParam,
  body('status')
    .isIn(['approved', 'rejected', 'pending', 'not_started'])
    .withMessage('Status must be approved, rejected, pending or not_started'),
  body('reason')
    .if(body('status').equals('rejected'))
    .trim()
    .notEmpty()
    .withMessage('A rejection reason is required')
    .isLength({ max: 500 })
    .withMessage('Reason must not exceed 500 characters'),
];

module.exports = {
  setVoterStatusValidator,
  listVotersValidator,
  voterIdValidator,
  voterDocumentValidator,
  rejectVoterValidator,
};
