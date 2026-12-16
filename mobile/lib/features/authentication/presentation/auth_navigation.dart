import 'package:go_router/go_router.dart';

import '../../candidate/presentation/candidate_routes.dart';
import '../../dashboard/presentation/dashboard_routes.dart';
import '../../face_registration/presentation/face_registration_routes.dart';
import '../../verification/data/verification_progress_storage.dart';
import '../../verification/domain/entities/verification_local_step.dart';
import '../../verification/presentation/verification_routes.dart';
import '../domain/entities/auth_user.dart';
import 'auth_routes.dart';

/// Routes the user after authentication based on verification and approval status.
void navigateAfterAuthentication(
  GoRouter router,
  AuthUser user, {
  VerificationSavedProgress? savedProgress,
}) {
  router.go(resolvePostAuthRoute(user, savedProgress: savedProgress));
}

/// Resolves the post-authentication destination for [user].
///
/// Backend [VerificationStatus] is the source of truth. Local progress may only
/// advance a [VerificationStatus.notStarted] user within the CNIC → face flow.
String resolvePostAuthRoute(
  AuthUser user, {
  VerificationSavedProgress? savedProgress,
}) {
  // Candidates have their own home and never go through voter verification.
  if (user.isCandidate) return CandidateRoutes.home;

  // The server refuses the CNIC step until the email address is verified.
  if (!user.emailVerified) return AuthRoutes.verifyEmail;

  if (user.approvalStatus == ApprovalStatus.approved &&
      user.verificationStatus == VerificationStatus.verified) {
    return DashboardRoutes.home;
  }

  switch (user.verificationStatus) {
    case VerificationStatus.rejected:
      return VerificationRoutes.failed;
    case VerificationStatus.pending:
      return VerificationRoutes.pending;
    case VerificationStatus.verified:
      return VerificationRoutes.pending;
    case VerificationStatus.notStarted:
      return _resolveLocalProgressRoute(user, savedProgress);
  }
}

String _resolveLocalProgressRoute(
  AuthUser user,
  VerificationSavedProgress? savedProgress,
) {
  // Never apply another user's (or legacy unscoped) progress.
  if (savedProgress == null ||
      savedProgress.userId == null ||
      savedProgress.userId != user.id) {
    return VerificationRoutes.uploadCnic;
  }

  switch (savedProgress.step) {
    case VerificationLocalStep.facePending:
      return FaceRegistrationRoutes.register;
    case VerificationLocalStep.ocrCompleted:
      return VerificationRoutes.review;
    case VerificationLocalStep.upload:
      return VerificationRoutes.uploadCnic;
  }
}
