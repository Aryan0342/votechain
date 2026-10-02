import '../../dashboard/presentation/dashboard_routes.dart';
import 'providers/election_list_filter.dart';

/// Elections & voting GoRouter paths (nested under the home dashboard so the
/// back stack is always Home → Elections → Details → …).
abstract final class ElectionsRoutes {
  static const String list = '${DashboardRoutes.home}/elections';

  // Relative child paths used in the route table.
  static const String listPath = 'elections';
  static const String detailsPath = ':$electionIdParam';
  static const String ballotPath = 'ballot';
  static const String candidatePath = 'candidates/:$candidateIdParam';
  static const String confirmPath = 'confirm/:$candidateIdParam';
  static const String receiptPath = 'receipt';
  static const String resultsPath = 'results';

  static const String electionIdParam = 'electionId';
  static const String candidateIdParam = 'candidateId';
  static const String filterQuery = 'filter';

  static const String listName = 'elections';
  static const String detailsName = 'election-details';
  static const String ballotName = 'election-ballot';
  static const String candidateName = 'election-candidate-profile';
  static const String confirmName = 'election-confirm-vote';
  static const String receiptName = 'election-vote-receipt';
  static const String resultsName = 'election-results';

  /// `/home/elections` (optionally `?filter=ended`).
  static String listLocation({ElectionListFilter? filter}) {
    if (filter == null || filter == ElectionListFilter.all) return list;
    return '$list?$filterQuery=${filter.name}';
  }

  static String details(String electionId) => '$list/$electionId';

  static String ballot(String electionId) => '${details(electionId)}/ballot';

  static String candidate(String electionId, String candidateId) =>
      '${ballot(electionId)}/candidates/$candidateId';

  static String confirm(String electionId, String candidateId) =>
      '${ballot(electionId)}/confirm/$candidateId';

  static String receipt(String electionId) =>
      '${details(electionId)}/receipt';

  static String results(String electionId) =>
      '${details(electionId)}/results';
}
