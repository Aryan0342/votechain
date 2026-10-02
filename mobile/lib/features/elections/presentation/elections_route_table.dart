import 'package:go_router/go_router.dart';

import '../domain/entities/vote_receipt.dart';
import 'elections_routes.dart';
import 'pages/candidate_profile_page.dart';
import 'pages/choose_candidate_page.dart';
import 'pages/confirm_vote_page.dart';
import 'pages/election_details_page.dart';
import 'pages/election_results_page.dart';
import 'pages/elections_list_page.dart';
import 'pages/vote_receipt_page.dart';
import 'providers/election_list_filter.dart';

String _electionId(GoRouterState state) =>
    state.pathParameters[ElectionsRoutes.electionIdParam]!;

String _candidateId(GoRouterState state) =>
    state.pathParameters[ElectionsRoutes.candidateIdParam]!;

/// `/home/elections/...` — nested so `go()` always rebuilds a sensible back
/// stack (Home → Elections → Details → Ballot → …).
final electionsRoute = GoRoute(
  path: ElectionsRoutes.listPath,
  name: ElectionsRoutes.listName,
  builder: (context, state) => ElectionsListPage(
    initialFilter: ElectionListFilter.fromQuery(
      state.uri.queryParameters[ElectionsRoutes.filterQuery],
    ),
  ),
  routes: [
    GoRoute(
      path: ElectionsRoutes.detailsPath,
      name: ElectionsRoutes.detailsName,
      builder: (context, state) =>
          ElectionDetailsPage(electionId: _electionId(state)),
      routes: [
        GoRoute(
          path: ElectionsRoutes.ballotPath,
          name: ElectionsRoutes.ballotName,
          builder: (context, state) =>
              ChooseCandidatePage(electionId: _electionId(state)),
          routes: [
            GoRoute(
              path: ElectionsRoutes.candidatePath,
              name: ElectionsRoutes.candidateName,
              builder: (context, state) => CandidateProfilePage(
                electionId: _electionId(state),
                candidateId: _candidateId(state),
              ),
            ),
            GoRoute(
              path: ElectionsRoutes.confirmPath,
              name: ElectionsRoutes.confirmName,
              builder: (context, state) => ConfirmVotePage(
                electionId: _electionId(state),
                candidateId: _candidateId(state),
              ),
            ),
          ],
        ),
        GoRoute(
          path: ElectionsRoutes.receiptPath,
          name: ElectionsRoutes.receiptName,
          builder: (context, state) => VoteReceiptPage(
            electionId: _electionId(state),
            initialReceipt:
                state.extra is VoteReceipt ? state.extra! as VoteReceipt : null,
          ),
        ),
        GoRoute(
          path: ElectionsRoutes.resultsPath,
          name: ElectionsRoutes.resultsName,
          builder: (context, state) =>
              ElectionResultsPage(electionId: _electionId(state)),
        ),
      ],
    ),
  ],
);
