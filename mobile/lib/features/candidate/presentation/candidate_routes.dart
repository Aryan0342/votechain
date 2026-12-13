/// Candidate home GoRouter paths.
abstract final class CandidateRoutes {
  static const String home = '/candidate';
  static const String homeName = 'candidate-home';

  static const String electionIdParam = 'electionId';
  static const String resultsPath = 'results/:$electionIdParam';
  static const String resultsName = 'candidate-election-results';

  static const String auditPath = 'audit/:$electionIdParam';
  static const String auditName = 'candidate-election-audit';

  /// `/candidate/audit/:electionId`
  static String audit(String electionId) => '$home/audit/$electionId';

  /// `/candidate/results/:electionId`
  static String results(String electionId) => '$home/results/$electionId';
}
