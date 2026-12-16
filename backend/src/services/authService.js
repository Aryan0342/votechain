const authRepository = require('../repositories/authRepository');
const { hashPassword, comparePassword } = require('../utils/password');
const { signAccessToken } = require('../config/jwt');
const AppError = require('../utils/AppError');
const { ROLES } = require('../models/User');
const { env } = require('../config/env');
const registryService = require('./registryService');
const emailVerificationService = require('./emailVerificationService');

/**
 * Business logic for voter authentication.
 */
class AuthService {
  /**
   * Registers a new voter account.
   * @param {object} input
   * @returns {Promise<object>}
   */
  async register(input) {
    const { fullName, email, phoneNumber, password } = input;
    const cnic = input.cnic ? registryService.normalizeCnic(input.cnic) : undefined;

    if (await authRepository.emailExists(email)) {
      throw new AppError('Email is already registered', 409);
    }

    if (cnic && (await authRepository.cnicExists(cnic))) {
      throw new AppError('CNIC is already registered', 409);
    }

    // Only people on the voter list can register, and only once.
    let entry = null;
    if (env.registry.required) {
      if (!cnic) throw new AppError('CNIC is required', 422);
      entry = await registryService.assertEligible({ cnic, fullName });
    }

    const passwordHash = await hashPassword(password);

    const user = await authRepository.create({
      fullName,
      email,
      phoneNumber,
      password: passwordHash,
      cnic: cnic || undefined,
      registryId: entry?._id,
      role: ROLES.VOTER,
      emailVerified: emailVerificationService.isEnabled() ? false : undefined,
    });

    if (entry && !(await registryService.claim(entry._id, user._id))) {
      await user.deleteOne();
      throw new AppError('This voter is already registered with another account', 409);
    }

    return this.toPublicUser(user);
  }

  /**
   * Authenticates a user and returns a JWT access token.
   * @param {object} input
   * @returns {Promise<{ user: object, token: string }>}
   */
  async login(input) {
    const { email, password } = input;

    const user = await authRepository.findByEmailWithPassword(email);

    if (!user) {
      throw new AppError('Invalid email or password', 401);
    }

    const passwordMatches = await comparePassword(password, user.password);

    if (!passwordMatches) {
      throw new AppError('Invalid email or password', 401);
    }

    const token = signAccessToken({
      sub: user._id.toString(),
      email: user.email,
      role: user.role,
    });

    return {
      user: this.toPublicUser(user),
      token,
    };
  }

  /**
   * Returns the authenticated user's profile.
   * @param {string} userId
   * @returns {Promise<object>}
   */
  async getProfile(userId) {
    const user = await authRepository.findById(userId);

    if (!user) {
      throw new AppError('User not found', 404);
    }

    return this.toPublicUser(user);
  }

  async sendEmailCode(userId) {
    return emailVerificationService.sendCode(userId);
  }

  async verifyEmail(userId, code) {
    return this.toPublicUser(await emailVerificationService.verify(userId, code));
  }

  async changeEmail(userId, email) {
    return this.toPublicUser(await emailVerificationService.changeEmail(userId, email));
  }

  /**
   * Strips sensitive fields from a user document.
   * @param {import('mongoose').Document} user
   * @returns {object}
   */
  toPublicUser(user) {
    // Only false when the app must ask for the code.
    return { ...user.toJSON(), emailVerified: !emailVerificationService.isPending(user) };
  }
}

module.exports = new AuthService();
