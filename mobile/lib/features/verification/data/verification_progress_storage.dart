import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/entities/cnic_extraction.dart';
import '../domain/entities/verification_local_step.dart';

/// Persists in-progress verification state across app restarts, scoped per user.
class VerificationProgressStorage {
  VerificationProgressStorage({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  static const _userIdKey = 'verification_user_id';
  static const _stepKey = 'verification_local_step';
  static const _extractionKey = 'verification_extraction_json';
  static const _frontUploadedKey = 'verification_front_uploaded';
  static const _backUploadedKey = 'verification_back_uploaded';
  static const _frontPathKey = 'verification_front_path';
  static const _backPathKey = 'verification_back_path';

  /// Legacy keys that held placeholder URLs; removed on [clear].
  static const _legacyFrontUrlKey = 'verification_front_url';
  static const _legacyBackUrlKey = 'verification_back_url';

  final FlutterSecureStorage _storage;

  Future<void> save({
    required String userId,
    required VerificationLocalStep step,
    CnicExtraction? extraction,
    bool frontUploaded = false,
    bool backUploaded = false,
    String? cnicFrontImagePath,
    String? cnicBackImagePath,
  }) async {
    await _storage.write(key: _userIdKey, value: userId);
    await _storage.write(key: _stepKey, value: step.storageValue);
    await _storage.write(
      key: _frontUploadedKey,
      value: frontUploaded.toString(),
    );
    await _storage.write(
      key: _backUploadedKey,
      value: backUploaded.toString(),
    );

    if (extraction != null) {
      await _storage.write(
        key: _extractionKey,
        value: CnicExtractionCodec.encode(extraction),
      );
    }

    await _writeOrDelete(_frontPathKey, cnicFrontImagePath);
    await _writeOrDelete(_backPathKey, cnicBackImagePath);
  }

  Future<void> _writeOrDelete(String key, String? value) async {
    if (value == null) {
      await _storage.delete(key: key);
    } else {
      await _storage.write(key: key, value: value);
    }
  }

  Future<VerificationSavedProgress?> load() async {
    final stepValue = await _storage.read(key: _stepKey);
    if (stepValue == null) return null;

    final extractionJson = await _storage.read(key: _extractionKey);
    final frontUploaded =
        (await _storage.read(key: _frontUploadedKey)) == 'true';
    final backUploaded = (await _storage.read(key: _backUploadedKey)) == 'true';

    return VerificationSavedProgress(
      userId: await _storage.read(key: _userIdKey),
      step: VerificationLocalStep.fromStorage(stepValue),
      extraction: extractionJson == null
          ? null
          : CnicExtractionCodec.tryDecode(extractionJson),
      frontUploaded: frontUploaded,
      backUploaded: backUploaded,
      cnicFrontImagePath: await _storage.read(key: _frontPathKey),
      cnicBackImagePath: await _storage.read(key: _backPathKey),
    );
  }

  /// Returns saved progress only when it belongs to [userId]; otherwise clears it.
  Future<VerificationSavedProgress?> loadForUser(String userId) async {
    final saved = await load();
    if (saved == null) return null;

    if (saved.userId == null || saved.userId != userId) {
      await clear();
      return null;
    }

    return saved;
  }

  Future<void> clear() async {
    await _storage.delete(key: _userIdKey);
    await _storage.delete(key: _stepKey);
    await _storage.delete(key: _extractionKey);
    await _storage.delete(key: _frontUploadedKey);
    await _storage.delete(key: _backUploadedKey);
    await _storage.delete(key: _frontPathKey);
    await _storage.delete(key: _backPathKey);
    await _storage.delete(key: _legacyFrontUrlKey);
    await _storage.delete(key: _legacyBackUrlKey);
  }
}

/// Restored local verification progress snapshot.
class VerificationSavedProgress {
  const VerificationSavedProgress({
    required this.step,
    this.userId,
    this.extraction,
    this.frontUploaded = false,
    this.backUploaded = false,
    this.cnicFrontImagePath,
    this.cnicBackImagePath,
    this.missingImages = false,
  });

  /// Owner of this progress. Null means legacy / unscoped data.
  final String? userId;
  final VerificationLocalStep step;
  final CnicExtraction? extraction;
  final bool frontUploaded;
  final bool backUploaded;

  /// Local file paths of the captured CNIC photos.
  final String? cnicFrontImagePath;
  final String? cnicBackImagePath;

  /// True when a previously captured CNIC photo no longer exists on disk.
  final bool missingImages;

  /// Drops CNIC photos whose local files are gone.
  ///
  /// If any photo is missing, the step falls back to [VerificationLocalStep.upload]
  /// so the user recaptures it instead of failing later at submit time.
  Future<VerificationSavedProgress> reconcileWithLocalFiles({
    Future<bool> Function(String path)? fileExists,
  }) async {
    final exists = fileExists ?? (String path) => File(path).exists();

    Future<bool> check(bool uploaded, String? path) async =>
        uploaded && path != null && path.isNotEmpty && await exists(path);

    final frontOk = await check(frontUploaded, cnicFrontImagePath);
    final backOk = await check(backUploaded, cnicBackImagePath);
    final lostFront = frontUploaded && !frontOk;
    final lostBack = backUploaded && !backOk;
    final needsUploadStep =
        step != VerificationLocalStep.upload && (!frontOk || !backOk);

    if (!lostFront && !lostBack && !needsUploadStep) return this;

    return VerificationSavedProgress(
      userId: userId,
      step: needsUploadStep ? VerificationLocalStep.upload : step,
      extraction: extraction,
      frontUploaded: frontOk,
      backUploaded: backOk,
      cnicFrontImagePath: frontOk ? cnicFrontImagePath : null,
      cnicBackImagePath: backOk ? cnicBackImagePath : null,
      missingImages: lostFront || lostBack || needsUploadStep,
    );
  }
}

/// JSON codec for [CnicExtraction] persistence.
abstract final class CnicExtractionCodec {
  static String encode(CnicExtraction extraction) {
    return [
      extraction.fullName,
      extraction.fatherName,
      extraction.cnicNumber,
      extraction.dateOfBirth,
      extraction.gender,
      extraction.nationality,
      extraction.issueDate,
      extraction.expiryDate,
      extraction.ocrConfidence.toString(),
      extraction.uncertainFields.join(','),
    ].join('\u001f');
  }

  static CnicExtraction? tryDecode(String value) {
    final parts = value.split('\u001f');
    if (parts.length < 9) return null;

    return CnicExtraction(
      fullName: parts[0],
      fatherName: parts[1],
      cnicNumber: parts[2],
      dateOfBirth: parts[3],
      gender: parts[4],
      nationality: parts[5],
      issueDate: parts[6],
      expiryDate: parts[7],
      ocrConfidence: double.tryParse(parts[8]) ?? 0,
      uncertainFields: parts.length > 9 && parts[9].isNotEmpty
          ? parts[9].split(',').toSet()
          : const {},
    );
  }
}
