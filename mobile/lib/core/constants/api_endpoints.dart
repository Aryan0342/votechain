import 'env_config.dart';

/// Centralized API endpoint paths for the VoteChain backend.
abstract final class ApiEndpoints {
  static String get baseUrl => EnvConfig.apiBaseUrl;

  static const String authRegister = '/api/v1/auth/register';
  static const String authLogin = '/api/v1/auth/login';
  static const String authMe = '/api/v1/auth/me';
  static const String authEmailSendCode = '/api/v1/auth/email/send-code';
  static const String authEmailVerify = '/api/v1/auth/email/verify';
  static const String authEmailChange = '/api/v1/auth/email/change';
  static const String verificationSubmit = '/api/v1/verification/submit';
  static const String verificationStatus = '/api/v1/verification/status';
  static const String verificationCnicCheck = '/api/v1/verification/cnic/check';
  static const String verificationDocuments =
      '/api/v1/verification/documents';
  static const String candidateMe = '/api/v1/candidate/me';
  static const String candidatePassword = '/api/v1/candidate/password';
  static const String candidateComplaints = '/api/v1/candidate/complaints';
  static String candidateComplaintReopen(String id) =>
      '/api/v1/candidate/complaints/$id/reopen';
  static const String candidateComplaintsRead =
      '/api/v1/candidate/complaints/read';
  static String candidateAudit(String electionId, [String extension = '']) =>
      '/api/v1/candidate/elections/$electionId/audit${extension.isEmpty ? '' : '.$extension'}';
  static const String elections = '/api/v1/elections';
  static const String votes = '/api/v1/votes';

  /// `GET /api/v1/elections/:id`
  static String election(String electionId) => '$elections/$electionId';

  /// `POST /api/v1/elections/:id/votes`
  static String electionVotes(String electionId) =>
      '${election(electionId)}/votes';

  /// `GET /api/v1/elections/:id/votes/me`
  static String myElectionVote(String electionId) =>
      '${electionVotes(electionId)}/me';

  /// `GET /api/v1/elections/:id/results`
  static String electionResults(String electionId) =>
      '${election(electionId)}/results';
}
