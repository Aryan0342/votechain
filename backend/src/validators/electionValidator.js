const { body, param } = require('express-validator');
const { ELECTION_STATUSES } = require('../models/Election');

const electionIdParam = param('id').isMongoId().withMessage('Invalid election id');
const candidateIdParam = param('candidateId')
  .isMongoId()
  .withMessage('Invalid candidate id');

/**
 * @param {boolean} required
 */
function electionFields(required) {
  const field = (name) => (required ? body(name) : body(name).optional());

  return [
    field('title')
      .trim()
      .notEmpty()
      .withMessage('Title is required')
      .isLength({ max: 160 })
      .withMessage('Title must not exceed 160 characters'),
    body('description')
      .optional()
      .trim()
      .isLength({ max: 2000 })
      .withMessage('Description must not exceed 2000 characters'),
    field('startDate')
      .isISO8601()
      .withMessage('Start date must be a valid date')
      .toDate(),
    field('endDate')
      .isISO8601()
      .withMessage('End date must be a valid date')
      .toDate(),
    body('eligibleGroups')
      .optional()
      .isArray({ max: 50 })
      .withMessage('Eligible groups must be a list'),
    body('eligibleGroups.*')
      .isString()
      .trim()
      .isLength({ min: 1, max: 60 })
      .withMessage('Each group name must be 1-60 characters'),
  ];
}

const SYMBOL_IMAGE_PATTERN = /^data:image\/(png|jpeg|webp);base64,[A-Za-z0-9+/]+=*$/;

/**
 * @param {boolean} required
 */
function candidateFields(required) {
  const name = required ? body('name') : body('name').optional();

  return [
    name
      .trim()
      .notEmpty()
      .withMessage('Candidate name is required')
      .isLength({ max: 120 })
      .withMessage('Name must not exceed 120 characters'),
    body('party')
      .optional()
      .trim()
      .isLength({ max: 120 })
      .withMessage('Party must not exceed 120 characters'),
    body('symbol')
      .optional()
      .trim()
      .isLength({ max: 60 })
      .withMessage('Symbol must not exceed 60 characters'),
    body('manifesto')
      .optional()
      .trim()
      .isLength({ max: 2000 })
      .withMessage('Manifesto must not exceed 2000 characters'),
    // Empty string removes the picture.
    body('symbolImage')
      .optional()
      .isString()
      .isLength({ max: 150000 })
      .withMessage('Symbol image is too large')
      .custom((value) => value === '' || SYMBOL_IMAGE_PATTERN.test(value))
      .withMessage('Symbol image must be a PNG, JPEG or WebP picture'),
  ];
}

const electionIdValidator = [electionIdParam];
const createElectionValidator = electionFields(true);
const updateElectionValidator = [electionIdParam, ...electionFields(false)];

const changeStatusValidator = [
  electionIdParam,
  body('status')
    .isIn(Object.values(ELECTION_STATUSES))
    .withMessage('Status must be draft, published or closed'),
];

const addCandidateValidator = [electionIdParam, ...candidateFields(true)];
const updateCandidateValidator = [
  electionIdParam,
  candidateIdParam,
  ...candidateFields(false),
];
const candidateIdValidator = [electionIdParam, candidateIdParam];

const castVoteValidator = [
  electionIdParam,
  body('candidateId').isMongoId().withMessage('A valid candidate is required'),
];

module.exports = {
  candidateFields,
  electionIdValidator,
  createElectionValidator,
  updateElectionValidator,
  changeStatusValidator,
  addCandidateValidator,
  updateCandidateValidator,
  candidateIdValidator,
  castVoteValidator,
};
