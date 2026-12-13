const electionRepository = require('../repositories/electionRepository');
const voteService = require('./voteService');
const blockchainService = require('./blockchainService');
const AppError = require('../utils/AppError');
const authRepository = require('../repositories/authRepository');
const registryService = require('./registryService');
const {
  ELECTION_STATUSES,
  ELECTION_PHASES,
} = require('../models/Election');
const { ROLES } = require('../models/User');

const ADMIN_ROLES = [ROLES.ADMIN, ROLES.SUPER_ADMIN];
const MIN_CANDIDATES_TO_PUBLISH = 2;

/**
 * Business logic for election and candidate management.
 */
class ElectionService {
  /**
   * Admins see every election with vote counts; voters only see published or
   * closed ones, each flagged with whether they have voted.
   * @param {string} role
   * @param {string} userId
   * @returns {Promise<object[]>}
   */
  async list(role, userId) {
    const isAdmin = ADMIN_ROLES.includes(role);
    const query = isAdmin
      ? {}
      : { status: { $in: [ELECTION_STATUSES.PUBLISHED, ELECTION_STATUSES.CLOSED] } };

    const elections = await electionRepository.findAll(query);

    if (isAdmin) {
      const counts = await voteService.countsByElection();
      return elections.map((election) => ({
        ...election.toJSON(),
        votesCast: counts.get(election._id.toString()) || 0,
      }));
    }

    const voted = await voteService.votedElectionIds(userId);
    const myGroups = await this.groupsOf(userId);
    return elections.map((election) => ({
      ...election.toJSON(),
      hasVoted: voted.has(election._id.toString()),
      eligible: registryService.isEligible(election.eligibleGroups, myGroups),
    }));
  }

  /**
   * @param {string} id
   * @param {string} role
   * @param {string} userId
   * @returns {Promise<object>}
   */
  async get(id, role, userId) {
    const election = await electionRepository.findById(id);
    const isAdmin = ADMIN_ROLES.includes(role);

    if (!election || (!isAdmin && election.status === ELECTION_STATUSES.DRAFT)) {
      throw new AppError('Election not found', 404);
    }

    if (isAdmin) {
      const counts = await voteService.countsByElection();
      return { ...election.toJSON(), votesCast: counts.get(id) || 0 };
    }

    const voted = await voteService.votedElectionIds(userId);
    const myGroups = await this.groupsOf(userId);
    return {
      ...election.toJSON(),
      hasVoted: voted.has(id),
      eligible: registryService.isEligible(election.eligibleGroups, myGroups),
    };
  }

  /** The voter-list groups of a signed-in voter. */
  async groupsOf(userId) {
    const user = await authRepository.findById(userId);
    return registryService.groupsOfEntry(user?.registryId);
  }

  /**
   * @param {object} input
   * @param {string} adminId
   * @returns {Promise<object>}
   */
  async create(input, adminId) {
    const { title, description, startDate, endDate } = input;
    assertDateRange(startDate, endDate);
    const eligibleGroups = registryService.cleanGroups(input.eligibleGroups);

    const election = await electionRepository.create({
      title,
      description,
      startDate,
      endDate,
      eligibleGroups,
      status: ELECTION_STATUSES.DRAFT,
      createdBy: adminId,
    });

    return election.toJSON();
  }

  /**
   * Updates election details. Start date is fixed once voting has begun.
   * @param {string} id
   * @param {object} input
   * @returns {Promise<object>}
   */
  async update(id, input) {
    const election = await this.findEditable(id);
    const started = hasStarted(election);

    if (
      started &&
      input.startDate !== undefined &&
      new Date(input.startDate).getTime() !== election.startDate.getTime()
    ) {
      throw new AppError('Start date cannot change after voting has started', 409);
    }

    if (input.eligibleGroups !== undefined) {
      const groups = registryService.cleanGroups(input.eligibleGroups);
      const changed =
        groups.length !== election.eligibleGroups.length ||
        groups.some((group) => !election.eligibleGroups.includes(group));

      // Like a frozen voter roll: who may vote cannot change once the election is public.
      if (changed && election.status !== ELECTION_STATUSES.DRAFT) {
        throw new AppError('Who can vote cannot change after the election is published', 409);
      }
      election.eligibleGroups = groups;
    }

    ['title', 'description', 'startDate', 'endDate'].forEach((field) => {
      if (input[field] !== undefined) {
        election[field] = input[field];
      }
    });

    assertDateRange(election.startDate, election.endDate);

    const saved = await electionRepository.save(election);
    return saved.toJSON();
  }

  /**
   * Moves an election between draft, published and closed.
   * @param {string} id
   * @param {string} status
   * @returns {Promise<object>}
   */
  async changeStatus(id, status) {
    const election = await this.findEditable(id);

    if (status === election.status) {
      return election.toJSON();
    }

    if (status === ELECTION_STATUSES.PUBLISHED) {
      if (election.candidates.length < MIN_CANDIDATES_TO_PUBLISH) {
        throw new AppError(
          `An election needs at least ${MIN_CANDIDATES_TO_PUBLISH} candidates to be published`,
          409,
        );
      }

      if (election.endDate.getTime() <= Date.now()) {
        throw new AppError('Cannot publish an election whose end date has passed', 409);
      }

      await this.assertMatchesBlockchain(election);
    }

    if (status === ELECTION_STATUSES.DRAFT && hasStarted(election)) {
      throw new AppError('Cannot unpublish an election after voting has started', 409);
    }

    if (
      status === ELECTION_STATUSES.CLOSED &&
      election.status !== ELECTION_STATUSES.PUBLISHED
    ) {
      throw new AppError('Only published elections can be closed', 409);
    }

    election.status = status;
    const saved = await electionRepository.save(election);

    if (status === ELECTION_STATUSES.PUBLISHED) {
      // Record the election on the blockchain in the background. A failure
      // never blocks publishing: the first vote (or the retry loop) tries again.
      blockchainService.ensureElection(saved).catch((error) => {
        console.error('[Blockchain] Could not record election:', blockchainService.describeFailure(error));
      });
    }

    return saved.toJSON();
  }

  /**
   * Only drafts can be deleted, so no published election disappears.
   * @param {string} id
   */
  async remove(id) {
    const election = await electionRepository.findById(id);

    if (!election) {
      throw new AppError('Election not found', 404);
    }

    if (election.status !== ELECTION_STATUSES.DRAFT) {
      throw new AppError('Only draft elections can be deleted', 409);
    }

    await electionRepository.deleteById(id);
  }

  /**
   * @param {string} electionId
   * @param {object} input
   * @returns {Promise<object>}
   */
  async addCandidate(electionId, input) {
    const election = await this.findWithEditableCandidates(electionId);
    await this.assertCandidateSetCanChange(election);
    assertUniqueName(election, input.name);
    election.candidates.push(pickCandidateFields(input));

    const saved = await electionRepository.save(election);
    return saved.toJSON();
  }

  /**
   * @param {string} electionId
   * @param {string} candidateId
   * @param {object} input
   * @returns {Promise<object>}
   */
  async updateCandidate(electionId, candidateId, input) {
    const election = await this.findWithEditableCandidates(electionId);
    const candidate = election.candidates.id(candidateId);

    if (!candidate) {
      throw new AppError('Candidate not found', 404);
    }

    if (input.name !== undefined) assertUniqueName(election, input.name, candidateId);
    candidate.set(pickCandidateFields(input));

    const saved = await electionRepository.save(election);
    return saved.toJSON();
  }

  /**
   * @param {string} electionId
   * @param {string} candidateId
   * @returns {Promise<object>}
   */
  async removeCandidate(electionId, candidateId) {
    const election = await this.findWithEditableCandidates(electionId);
    await this.assertCandidateSetCanChange(election);
    const candidate = election.candidates.id(candidateId);

    if (!candidate) {
      throw new AppError('Candidate not found', 404);
    }

    if (
      election.status === ELECTION_STATUSES.PUBLISHED &&
      election.candidates.length <= MIN_CANDIDATES_TO_PUBLISH
    ) {
      throw new AppError(
        `A published election must keep at least ${MIN_CANDIDATES_TO_PUBLISH} candidates`,
        409,
      );
    }

    candidate.deleteOne();

    const saved = await electionRepository.save(election);
    return saved.toJSON();
  }

  /**
   * What the contract holds for an election; null when the blockchain is off
   * or cannot be read right now (that never blocks the admin).
   */
  async chainState(election) {
    try {
      return await blockchainService.getElectionState(election._id);
    } catch {
      return null;
    }
  }

  /**
   * Once an election is recorded on the blockchain its candidates are fixed
   * there, so a published election cannot gain or lose candidates.
   */
  async assertCandidateSetCanChange(election) {
    if (election.status !== ELECTION_STATUSES.PUBLISHED) return;

    const state = await this.chainState(election);
    if (state?.exists) {
      throw new AppError(
        'This election is already recorded on the blockchain, so candidates cannot be added or removed. Create a new election instead.',
        409,
      );
    }
  }

  /**
   * Publishing again an election that is already on the blockchain is only
   * safe with the very same candidates.
   */
  async assertMatchesBlockchain(election) {
    const state = await this.chainState(election);
    if (!state?.exists) return;

    const wanted = new Set(election.candidates.map((candidate) => blockchainService.chainId(candidate._id)));
    const same =
      state.candidates.length === wanted.size && state.candidates.every((id) => wanted.has(id));

    if (!same) {
      throw new AppError(
        'This election is already on the blockchain with different candidates, which cannot be changed. Restore the original candidates or create a new election.',
        409,
      );
    }
  }

  /**
   * @param {string} id
   * @returns {Promise<import('mongoose').Document>}
   */
  async findEditable(id) {
    const election = await electionRepository.findById(id);

    if (!election) {
      throw new AppError('Election not found', 404);
    }

    if (election.status === ELECTION_STATUSES.CLOSED) {
      throw new AppError('Closed elections cannot be modified', 409);
    }

    return election;
  }

  /**
   * Candidates are locked once voting has started.
   * @param {string} id
   * @returns {Promise<import('mongoose').Document>}
   */
  async findWithEditableCandidates(id) {
    const election = await this.findEditable(id);

    if (hasStarted(election)) {
      throw new AppError('Candidates cannot change after voting has started', 409);
    }

    return election;
  }
}

/**
 * @param {import('mongoose').Document} election
 * @returns {boolean}
 */
function hasStarted(election) {
  return [ELECTION_PHASES.ACTIVE, ELECTION_PHASES.ENDED].includes(election.phase);
}

/**
 * @param {Date|string} startDate
 * @param {Date|string} endDate
 */
function assertDateRange(startDate, endDate) {
  if (new Date(endDate).getTime() <= new Date(startDate).getTime()) {
    throw new AppError('End date must be after start date', 422);
  }
}

/**
 * @param {object} input
 * @returns {object}
 */
/**
 * One person cannot be on the same ballot twice (names are compared without
 * case or surrounding spaces).
 * @param {import('mongoose').Document} election
 * @param {string} name
 * @param {string} [exceptId] the candidate being edited
 */
function assertUniqueName(election, name, exceptId) {
  const wanted = String(name || '').trim().toLowerCase();
  const clash = election.candidates.some(
    (candidate) =>
      String(candidate._id) !== String(exceptId) &&
      String(candidate.name || '').trim().toLowerCase() === wanted,
  );

  if (clash) {
    throw new AppError('A candidate with this name is already in this election', 409);
  }
}

function pickCandidateFields(input) {
  const fields = {};

  ['name', 'party', 'symbol', 'symbolImage', 'manifesto'].forEach((field) => {
    if (input[field] !== undefined) {
      fields[field] = input[field];
    }
  });

  return fields;
}

module.exports = new ElectionService();
