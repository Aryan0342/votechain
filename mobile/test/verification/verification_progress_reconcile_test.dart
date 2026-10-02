import 'package:flutter_test/flutter_test.dart';
import 'package:votechain_mobile/features/authentication/domain/entities/auth_user.dart';
import 'package:votechain_mobile/features/authentication/presentation/auth_navigation.dart';
import 'package:votechain_mobile/features/face_registration/presentation/face_registration_routes.dart';
import 'package:votechain_mobile/features/verification/data/verification_progress_storage.dart';
import 'package:votechain_mobile/features/verification/domain/entities/verification_local_step.dart';
import 'package:votechain_mobile/features/verification/presentation/verification_routes.dart';

void main() {
  const user = AuthUser(
    id: 'user-1',
    fullName: 'Test User',
    email: 'test@example.com',
    phone: '03001234567',
    role: UserRole.voter,
    approvalStatus: ApprovalStatus.pending,
    verificationStatus: VerificationStatus.notStarted,
    faceRegistered: false,
  );

  const saved = VerificationSavedProgress(
    userId: 'user-1',
    step: VerificationLocalStep.facePending,
    frontUploaded: true,
    backUploaded: true,
    cnicFrontImagePath: '/cache/front.jpg',
    cnicBackImagePath: '/cache/back.jpg',
  );

  test('keeps progress when both CNIC photos still exist', () async {
    final result = await saved.reconcileWithLocalFiles(
      fileExists: (_) async => true,
    );
    expect(result.missingImages, isFalse);
    expect(result.step, VerificationLocalStep.facePending);
    expect(resolvePostAuthRoute(user, savedProgress: result),
        FaceRegistrationRoutes.register);
  });

  test('sends user back to Upload CNIC when a photo is missing', () async {
    final result = await saved.reconcileWithLocalFiles(
      fileExists: (path) async => path != '/cache/back.jpg',
    );
    expect(result.missingImages, isTrue);
    expect(result.step, VerificationLocalStep.upload);
    expect(result.frontUploaded, isTrue);
    expect(result.backUploaded, isFalse);
    expect(result.cnicBackImagePath, isNull);
    expect(result.cnicFrontImagePath, '/cache/front.jpg');
    expect(resolvePostAuthRoute(user, savedProgress: result),
        VerificationRoutes.uploadCnic);
  });

  test('legacy progress without stored paths requires recapture', () async {
    const legacy = VerificationSavedProgress(
      userId: 'user-1',
      step: VerificationLocalStep.ocrCompleted,
      frontUploaded: true,
      backUploaded: true,
    );
    final result = await legacy.reconcileWithLocalFiles(
      fileExists: (_) async => true,
    );
    expect(result.step, VerificationLocalStep.upload);
    expect(result.missingImages, isTrue);
    expect(result.frontUploaded, isFalse);
  });
}
