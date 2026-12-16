const crypto = require('crypto');
const { env } = require('../config/env');
const { User } = require('../models/User');
const AppError = require('../utils/AppError');
const emailService = require('./emailService');

const CODE_MINUTES = 10;
const RESEND_SECONDS = 60;
const MAX_ATTEMPTS = 5;
const MAX_SENDS_PER_DAY = 10;
const DAY_MS = 24 * 3600 * 1000;

/**
 * Proves that a voter owns their email address, with a 6-digit code.
 *
 * The code is kept (hashed) inside the user document, not in a collection of
 * its own: the mirror puts back documents that disappear from a collection, so
 * expired codes would keep returning.
 *
 * `emailVerified` is false only for accounts that still have to verify.
 * Accounts from before this feature do not have the field and count as verified.
 */
class EmailVerificationService {
  /** Off in production until email sending is set up, so nobody gets stuck. */
  isEnabled() {
    return env.email.verificationRequired && (emailService.isConfigured() || !env.isProduction);
  }

  isPending(user) {
    return this.isEnabled() && user.emailVerified === false;
  }

  /** Keyed, so a leaked database does not reveal the code; tied to the address. */
  hash(user, code) {
    return crypto
      .createHmac('sha256', env.jwt.secret)
      .update(`${user._id}:${user.email}:${code}`)
      .digest('hex');
  }

  async load(userId) {
    const user = await User.findById(userId).select('+emailCode');
    if (!user) throw new AppError('User not found', 404);
    return user;
  }

  /**
   * Sends a new code, unless one was sent less than a minute ago.
   * @returns {Promise<{ sent: boolean, retryAfterSeconds: number }>}
   */
  async sendCode(userId) {
    const user = await this.load(userId);
    if (!this.isPending(user)) return { sent: false, retryAfterSeconds: 0 };

    const now = new Date();
    const last = user.emailCode || {};
    const waited = last.sentAt ? (now - last.sentAt) / 1000 : Infinity;
    if (waited < RESEND_SECONDS) {
      return { sent: false, retryAfterSeconds: Math.ceil(RESEND_SECONDS - waited) };
    }

    const sameDay = last.dayStartedAt && now - last.dayStartedAt < DAY_MS;
    const sends = sameDay ? last.sends || 0 : 0;
    if (sends >= MAX_SENDS_PER_DAY) {
      throw new AppError('Too many codes requested today. Please try again tomorrow.', 429);
    }

    const code = String(crypto.randomInt(0, 1000000)).padStart(6, '0');
    // The filter lets only one of two simultaneous requests send an email.
    const claimed = await User.updateOne(
      { _id: user._id, email: user.email, 'emailCode.sentAt': last.sentAt || null },
      {
        $set: {
          emailCode: {
            hash: this.hash(user, code),
            expiresAt: new Date(now.getTime() + CODE_MINUTES * 60 * 1000),
            attempts: 0,
            sentAt: now,
            sends: sends + 1,
            dayStartedAt: sameDay ? last.dayStartedAt : now,
          },
        },
      },
    );
    if (claimed.modifiedCount === 0) return { sent: false, retryAfterSeconds: RESEND_SECONDS };

    try {
      await emailService.sendVerificationCode({
        to: user.email,
        name: user.fullName,
        code,
        minutes: CODE_MINUTES,
      });
    } catch (error) {
      // Nothing arrived: allow another try right away.
      await User.updateOne(
        { _id: user._id, 'emailCode.sentAt': now },
        { $set: { 'emailCode.sentAt': null } },
      );
      throw error;
    }

    return { sent: true, retryAfterSeconds: RESEND_SECONDS };
  }

  /** @returns {Promise<import('mongoose').Document>} the verified user */
  async verify(userId, code) {
    const user = await this.load(userId);
    if (!this.isPending(user)) return user;

    const current = user.emailCode || {};
    if (!current.hash || !current.expiresAt || current.expiresAt < new Date()) {
      throw new AppError('This code has expired. Request a new one.', 400);
    }

    // Count the attempt first, so parallel guesses cannot get past the limit.
    const counted = await User.updateOne(
      { _id: user._id, 'emailCode.hash': current.hash, 'emailCode.attempts': { $lt: MAX_ATTEMPTS } },
      { $inc: { 'emailCode.attempts': 1 } },
    );
    if (counted.modifiedCount === 0) {
      throw new AppError('Too many wrong codes. Request a new one.', 429);
    }

    const matches = crypto.timingSafeEqual(
      Buffer.from(this.hash(user, code), 'hex'),
      Buffer.from(current.hash, 'hex'),
    );
    if (!matches) throw new AppError('The code is wrong. Please check it and try again.', 400);

    const verified = await User.findOneAndUpdate(
      { _id: user._id, email: user.email },
      { $set: { emailVerified: true }, $unset: { emailCode: 1 } },
      { new: true },
    );
    if (!verified) throw new AppError('This code has expired. Request a new one.', 400);
    return verified;
  }

  /** Corrects a mistyped address; only possible until it is verified. */
  async changeEmail(userId, email) {
    const user = await this.load(userId);
    if (!this.isPending(user)) throw new AppError('This email address is already verified.', 409);
    if (email === user.email) return user;
    if (await User.exists({ email })) throw new AppError('Email is already registered', 409);

    // The old code stops working. The daily count stays, so changing the
    // address over and over cannot be used to send unlimited emails.
    const changed = await User.findOneAndUpdate(
      { _id: user._id, emailVerified: false },
      { $set: { email, 'emailCode.hash': null, 'emailCode.sentAt': null } },
      { new: true },
    );
    if (!changed) throw new AppError('This email address is already verified.', 409);
    return changed;
  }
}

module.exports = new EmailVerificationService();
