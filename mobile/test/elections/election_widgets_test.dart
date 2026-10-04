import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:votechain_mobile/l10n/generated/app_localizations.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:votechain_mobile/features/elections/domain/entities/election.dart';
import 'package:votechain_mobile/features/elections/domain/entities/vote_receipt.dart';
import 'package:votechain_mobile/features/elections/domain/failures/election_failure.dart';
import 'package:votechain_mobile/features/elections/presentation/elections_route_table.dart';
import 'package:votechain_mobile/features/elections/presentation/elections_routes.dart';
import 'package:votechain_mobile/features/elections/presentation/providers/election_providers.dart';
import 'package:votechain_mobile/theme/app_icons.dart';
import 'package:votechain_mobile/theme/app_theme.dart';

import 'election_fakes.dart';

/// Pumps the real elections route table under a stub `/home`.
Future<GoRouter> pumpElectionsApp(
  WidgetTester tester, {
  required FakeElectionRepository repository,
  required String initialLocation,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/home',
        builder: (_, __) => const Scaffold(body: Text('HOME')),
        routes: [electionsRoute],
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        electionRepositoryProvider.overrideWithValue(repository),
        clockProvider.overrideWithValue(() => testNow),
      ],
      child: MaterialApp.router(
        theme: AppTheme.dark,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: router,
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return router;
}

void main() {
  group('Available Elections', () {
    late FakeElectionRepository repository;

    setUp(() {
      repository = FakeElectionRepository(
        elections: [
          buildElection(id: 'a', title: 'City Council'),
          buildElection(id: 'v', title: 'Student Union', hasVoted: true),
          buildElection(
            id: 'u',
            title: 'Senate Vote',
            phase: ElectionPhase.upcoming,
          ),
          buildElection(
            id: 'e',
            title: 'Board Election',
            phase: ElectionPhase.ended,
          ),
        ],
      );
    });

    testWidgets('renders cards with the correct action per state',
        (tester) async {
      await pumpElectionsApp(
        tester,
        repository: repository,
        initialLocation: ElectionsRoutes.list,
      );

      expect(find.text('Available Elections'), findsOneWidget);
      expect(find.text('City Council'), findsOneWidget);
      expect(find.text('View Details & Vote'), findsOneWidget);
      expect(find.text('Ends in 14h 20m'), findsNWidgets(2));

      await tester.scrollUntilVisible(
        find.text('View Results'),
        300,
        scrollable: _verticalScrollable,
      );
      expect(find.text('View Receipt'), findsOneWidget);
      expect(find.text('Voted'), findsOneWidget);
      expect(find.textContaining('Starts '), findsWidgets);
      expect(find.text('View Results'), findsOneWidget);
    });

    testWidgets('filter chips and search narrow the list', (tester) async {
      await pumpElectionsApp(
        tester,
        repository: repository,
        initialLocation: ElectionsRoutes.list,
      );

      await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Ended'));
      await tester.tap(find.widgetWithText(ChoiceChip, 'Ended'));
      await tester.pump();
      expect(find.text('Board Election'), findsOneWidget);
      expect(find.text('City Council'), findsNothing);

      await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'All'));
      await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
      await tester.pump();
      await tester.ensureVisible(find.byType(TextField));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'senate');
      await tester.pump();
      expect(find.text('Senate Vote'), findsOneWidget);
      expect(find.text('City Council'), findsNothing);

      await tester.enterText(find.byType(TextField), 'nothing matches');
      await tester.pump();
      expect(find.text('No elections found'), findsOneWidget);
    });

    testWidgets('?filter=ended preselects the Ended chip', (tester) async {
      await pumpElectionsApp(
        tester,
        repository: repository,
        initialLocation: '${ElectionsRoutes.list}?filter=ended',
      );

      expect(find.text('Board Election'), findsOneWidget);
      expect(find.text('City Council'), findsNothing);
      // The heading says what the list shows, not "Available Elections".
      expect(find.text('Election Results'), findsOneWidget);
      expect(find.text('Available Elections'), findsNothing);
    });

    testWidgets('one Back from results returns to the Ended list',
        (tester) async {
      await pumpElectionsApp(
        tester,
        repository: repository,
        initialLocation: '${ElectionsRoutes.list}?filter=ended',
      );

      await tester.tap(find.text('View Results'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Results'), findsOneWidget);

      // The app bar's Back button, once.
      await tester.tap(find.byTooltip('Back'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // Straight back on the list, still filtered to Ended (not Details, not "All").
      expect(find.text('Election Results'), findsOneWidget);
      expect(find.text('Board Election'), findsOneWidget);
      expect(find.text('City Council'), findsNothing);
    });

    testWidgets('shows API error with retry', (tester) async {
      final failing = _FailingRepository();
      await pumpElectionsApp(
        tester,
        repository: failing,
        initialLocation: ElectionsRoutes.list,
      );

      expect(find.text('Server unavailable'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('tapping a card opens election details', (tester) async {
      await pumpElectionsApp(
        tester,
        repository: repository,
        initialLocation: ElectionsRoutes.list,
      );

      await tester.tap(find.text('View Details & Vote'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Election Details'), findsOneWidget);
      expect(find.text('Cast Your Vote'), findsOneWidget);
    });
  });

  group('Confirm Your Vote', () {
    testWidgets('submits once, shows recording state, then the receipt',
        (tester) async {
      final completer = Completer<VoteReceipt>();
      final repository = FakeElectionRepository(
        elections: [buildElection()],
        castVoteHandler: (_, __) => completer.future,
      );
      final router = await pumpElectionsApp(
        tester,
        repository: repository,
        initialLocation: ElectionsRoutes.confirm('e1', 'c1'),
      );

      expect(find.text('Arslan Khalid'), findsOneWidget);
      expect(find.text('Review your vote'), findsWidgets);
      expect(find.textContaining('cannot be changed'), findsOneWidget);

      await tester.tap(find.text('Confirm and cast vote'));
      await tester.pump();

      // Recording state replaces the buttons — no second submit possible.
      expect(find.text('Recording Your Vote'), findsOneWidget);
      expect(find.text('Confirm and cast vote'), findsNothing);
      expect(repository.castVoteCalls, ['e1:c1']);

      repository.elections = [buildElection(hasVoted: true)];
      completer.complete(buildReceipt());
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        ElectionsRoutes.receipt('e1'),
      );
      expect(find.text('Vote submitted'), findsWidgets);
      expect(find.text('Your vote is saved. Recording it on the blockchain is in progress.'), findsOneWidget);
      expect(find.text('#7'), findsOneWidget);
      expect(repository.castVoteCalls, hasLength(1));

      // Back from the receipt skips the confirm/recording steps.
      await tester.tap(find.byIcon(AppIcons.arrowBack));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        ElectionsRoutes.details('e1'),
      );
      expect(find.text('View Receipt'), findsOneWidget);
    });

    testWidgets('shows API error message and allows retry', (tester) async {
      final repository = FakeElectionRepository(
        elections: [buildElection()],
        castVoteHandler: (_, __) async => throw const ElectionFailure(
          'Voting is not open for this election',
          statusCode: 409,
        ),
      );
      await pumpElectionsApp(
        tester,
        repository: repository,
        initialLocation: ElectionsRoutes.confirm('e1', 'c1'),
      );

      await tester.tap(find.text('Confirm and cast vote'));
      await tester.pump();
      await tester.pump();

      expect(
        find.text('Voting is not open for this election.'),
        findsOneWidget,
      );
      expect(find.text('Confirm and cast vote'), findsOneWidget);
    });

    testWidgets('already voted (409) navigates to the receipt',
        (tester) async {
      final repository = FakeElectionRepository(
        elections: [buildElection()],
        castVoteHandler: (_, __) async => throw const ElectionFailure(
          'You have already voted in this election',
          statusCode: 409,
        ),
      );
      final router = await pumpElectionsApp(
        tester,
        repository: repository,
        initialLocation: ElectionsRoutes.confirm('e1', 'c1'),
      );

      await tester.tap(find.text('Confirm and cast vote'));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        ElectionsRoutes.receipt('e1'),
      );
      expect(
        find.text('You have already voted in this election.'),
        findsOneWidget,
      );
    });

    testWidgets('Change Selection returns to the ballot', (tester) async {
      final repository = FakeElectionRepository(elections: [buildElection()]);
      final router = await pumpElectionsApp(
        tester,
        repository: repository,
        initialLocation: ElectionsRoutes.confirm('e1', 'c1'),
      );

      await tester.tap(find.text('Change selection'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        ElectionsRoutes.ballot('e1'),
      );
      expect(find.text('Choose your candidate'), findsOneWidget);
    });
  });
}

final _verticalScrollable = find.byWidgetPredicate(
  (widget) =>
      widget is Scrollable && widget.axisDirection == AxisDirection.down,
).first;

class _FailingRepository extends FakeElectionRepository {
  _FailingRepository() : super(elections: const []);

  @override
  Future<List<Election>> getElections() async =>
      throw const ElectionFailure('Server unavailable', statusCode: 503);
}
