const crypto = require('node:crypto');
const verificationRepository = require('../repositories/verificationRepository');
const documentRepository = require('../repositories/documentRepository');
const { DOCUMENT_KINDS } = require('../models/VerificationDocument');
const aiOcrService = require('./aiOcrService');
const AppError = require('../utils/AppError');
const { VERIFICATION_STATUSES, APPROVAL_STATUSES } = require('../models/User');
const { env } = require('../config/env');
const { User } = require('../models/User');
const RegistryPortrait = require('../models/RegistryPortrait');
const faceMatchService = require('./faceMatchService');

const { FACE_MATCH } = faceMatchService;
/** After this many selfies that do not match, an admin decides. */
const MAX_FACE_ATTEMPTS = 3;
const FACE_MISMATCH_MESSAGE =
  'Your selfie does not match your photo on the voter list. Repeat the face check in good light, facing the camera.';

/** Multipart field name → stored document kind. */
const UPLOAD_FIELDS = Object.freeze({
  cnicFront: DOCUMENT_KINDS.CNIC_FRONT,
  cnicBack: DOCUMENT_KINDS.CNIC_BACK,
  selfie: DOCUMENT_KINDS.SELFIE,
});

/**
 * Business logic for voter identity verification submissions.
 */
class VerificationService {
  /**
   * Extracts CNIC fields from an uploaded image via the AI OCR service.
   * @param {Express.Multer.File} file
   * @returns {Promise<{ rawText: string[], parsed: object }>}
   */
  async extractCnicFromImage(file) {
    return aiOcrService.extractFromImage(file);
  }

  /**
   * Stores CNIC images and/or the liveness selfie before submission.
   * @param {string} userId
   * @param {Record<string, Express.Multer.File[]>} files multer fields
   * @returns {Promise<object>} which documents are stored
   */
  async uploadDocuments(userId, files) {
    const user = await verificationRepository.findById(userId);

    if (!user) {
      throw new AppError('User not found', 404);
    }

    if (
      user.verificationStatus === VERIFICATION_STATUSES.PENDING ||
      user.verificationStatus === VERIFICATION_STATUSES.VERIFIED
    ) {
      throw new AppError('Documents cannot change after verification is submitted', 409);
    }

    const uploads = Object.entries(UPLOAD_FIELDS)
      .filter(([field]) => files?.[field]?.[0])
      .map(([field, kind]) => ({ kind, file: files[field][0] }));

    if (uploads.length === 0) {
      throw new AppError('Attach cnicFront, cnicBack and/or selfie images', 400);
    }

    await Promise.all(
      uploads.map(({ kind, file }) =>
        documentRepository.upsert(userId, kind, {
          contentType: file.mimetype,
          data: file.buffer,
        }),
      ),
    );

    return this.listDocuments(userId);
  }

  /**
   * @param {string} userId
   * @returns {Promise<object>} e.g. `{ cnicFront: { size, uploadedAt } | null, ... }`
   */
  async listDocuments(userId) {
    const stored = await documentRepository.listForUser(userId);
    const byKind = new Map(stored.map((doc) => [doc.kind, doc]));

    return Object.fromEntries(
      Object.entries(UPLOAD_FIELDS).map(([field, kind]) => {
        const doc = byKind.get(kind);
        return [field, doc ? { size: doc.size, uploadedAt: doc.uploadedAt } : null];
      }),
    );
  }


  /**
   * A voter registered from the voter list must scan the CNIC they registered
   * with: a card of another person is refused.
   */
  assertMatchesRegisteredCnic(user, normalizedCnic) {
    if (!user.registryId || !user.cnic) return;

    if (verificationRepository.normalizeCnic(user.cnic) !== normalizedCnic) {
      throw new AppError(
        'The CNIC on this card does not match the CNIC you registered with. Scan your own CNIC.',
        422,
      );
    }
  }

  /**
   * Tells the app early (before the face step) whether a CNIC can be used.
   * @param {string} userId
   * @param {string} cnicNumber
   */
  async assertCnicAvailable(userId, cnicNumber) {
    const user = await verificationRepository.findById(userId);

    if (!user) {
      throw new AppError('User not found', 404);
    }

    const normalizedCnic = verificationRepository.normalizeCnic(cnicNumber);
    this.assertMatchesRegisteredCnic(user, normalizedCnic);
    const userOwnsCnic =
      user.cnic &&
      verificationRepository.normalizeCnic(user.cnic) === normalizedCnic;

    if (
      !userOwnsCnic &&
      (await verificationRepository.cnicExistsForOtherUser(normalizedCnic, userId))
    ) {
      throw new AppError('CNIC is already registered to another account', 409);
    }
  }

  /**
   * Compares the selfie with the voter-list photo and remembers the result.
   * Refuses a selfie of someone else while tries are left; after that the
   * submission goes to an admin.
   * @param {import('mongoose').Document} user
   * @returns {Promise<string|null>} FACE_MATCH status, null when not checked
   */
  async checkFace(user) {
    if (!env.registry.faceMatch || !user.registryId) return null;

    const [selfie, portrait] = await Promise.all([
      documentRepository.findWithData(user._id, DOCUMENT_KINDS.SELFIE),
      RegistryPortrait.findOne({ registry: user.registryId }),
    ]);
    if (!selfie) return null;

    const selfieHash = crypto.createHash('sha256').update(selfie.data).digest('hex');
    const previous = user.faceMatch;
    const { status, score } = await faceMatchService.compare(portrait && portrait.data, selfie.data);

    // Sending the same selfie again is not a new try.
    const isNewTry = status === FACE_MATCH.MISMATCH && previous?.selfieHash !== selfieHash;
    const attempts = (previous?.attempts || 0) + (isNewTry ? 1 : 0);
    await User.updateOne(
      { _id: user._id },
      { faceMatch: { status, score, attempts, selfieHash, checkedAt: new Date() } },
    );

    if (status === FACE_MATCH.MISMATCH && attempts < MAX_FACE_ATTEMPTS) {
      throw new AppError(FACE_MISMATCH_MESSAGE, 422);
    }
    return status;
  }

  /**
   * Submits CNIC and face registration data for admin review.
   * @param {string} userId
   * @param {object} input
   * @returns {Promise<object>}
   */
  async submitVerification(userId, input) {
    const user = await verificationRepository.findById(userId);

    if (!user) {
      throw new AppError('User not found', 404);
    }

    if (user.verificationStatus === VERIFICATION_STATUSES.PENDING) {
      throw new AppError('Verification has already been submitted', 409);
    }

    if (user.verificationStatus === VERIFICATION_STATUSES.VERIFIED) {
      throw new AppError('Verification is already complete', 409);
    }

    const { cnicNumber, cnicFrontImageUrl, cnicBackImageUrl } = input;
    const normalizedCnic = verificationRepository.normalizeCnic(cnicNumber);
    this.assertMatchesRegisteredCnic(user, normalizedCnic);
    const userOwnsCnic =
      user.cnic &&
      verificationRepository.normalizeCnic(user.cnic) === normalizedCnic;

    if (
      !userOwnsCnic &&
      (await verificationRepository.cnicExistsForOtherUser(
        normalizedCnic,
        userId,
      ))
    ) {
      throw new AppError('CNIC is already registered to another account', 409);
    }

    const documents = await this.listDocuments(userId);

    if (!documents.cnicFront || !documents.cnicBack) {
      throw new AppError('Upload both CNIC images before submitting', 422);
    }

    const faceStatus = await this.checkFace(user);

    const updatedUser = await verificationRepository.submitVerification(userId, {
      cnicNumber: normalizedCnic,
      cnicFrontImageUrl,
      cnicBackImageUrl,
      faceRegistered: Boolean(documents.selfie),
      submittedAt: new Date(),
    });

    // On the voter list, with the same CNIC and the face of the list photo:
    // nothing is left for an admin to check, so the voter is approved.
    const faceOk = !env.registry.faceMatch || faceStatus === FACE_MATCH.MATCH;
    if (env.registry.autoApprove && updatedUser.registryId && documents.selfie && faceOk) {
      const approved = await User.findByIdAndUpdate(
        userId,
        {
          approvalStatus: APPROVAL_STATUSES.APPROVED,
          verificationStatus: VERIFICATION_STATUSES.VERIFIED,
          reviewedAt: new Date(),
          $unset: { rejectionReason: 1 },
        },
        { new: true },
      );
      return this.toStatusResponse(approved);
    }

    return this.toStatusResponse(updatedUser);
  }

  /**
   * Returns the authenticated user's verification status.
   * @param {string} userId
   * @returns {Promise<object>}
   */
  async getStatus(userId) {
    const user = await verificationRepository.findById(userId);

    if (!user) {
      throw new AppError('User not found', 404);
    }

    return this.toStatusResponse(user);
  }

  /**
   * @param {import('mongoose').Document} user
   * @returns {object}
   */
  toStatusResponse(user) {
    return {
      verificationStatus: user.verificationStatus,
      approvalStatus: user.approvalStatus,
      faceRegistered: user.faceRegistered,
      cnic: user.cnic ?? null,
      cnicFrontImageUrl: user.cnicFrontImageUrl ?? null,
      cnicBackImageUrl: user.cnicBackImageUrl ?? null,
      verificationSubmittedAt: user.verificationSubmittedAt ?? null,
    };
  }
}

module.exports = new VerificationService();
