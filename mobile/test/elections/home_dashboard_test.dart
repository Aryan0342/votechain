import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:votechain_mobile/features/authentication/domain/entities/auth_user.dart';
import 'package:votechain_mobile/features/authentication/presentation/providers/auth_providers.dart';
import 'package:votechain_mobile/features/dashboard/presentation/pages/home_dashboard_page.dart';
import 'package:votechain_mobile/features/elections/domain/entities/election.dart';
import 'package:votechain_mobile/features/elections/presentation/elections_route_table.dart';
import 'package:votechain_mobile/features/elections/presentation/providers/election_providers.dart';
import 'package:votechain_mobile/l10n/generated/app_localizations.dart';
import 'package:votechain_mobile/theme/app_theme.dart';

import 'election_fakes.dart';

Future<GoRouter> pumpHome(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 4800);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);

  final repository = FakeElectionRepository(
    elections: [
      buildElection(id: 'live1', title: 'Live Poll One'),
      buildElection(id: 'live2', title: 'Live Poll Two', hasVoted: true),
      buildElection(
        id: 'soon',
        title: 'Soon Poll',
        phase: ElectionPhase.upcoming,
      ),
    ],
  );

  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/home',
        builder: (_, __) => const HomeDashboardPage(),
        routes: [electionsRoute],
      ),
    ],
  );
  addTearDown(router.dispose);

  final container = ProviderContainer(
    overrides: [
      electionRepositoryProvider.overrideWithValue(repository),
      clockProvider.overrideWithValue(() => testNow),
    ],
  );
  addTearDown(container.dispose);
  container.read(authSessionProvider.notifier).setUser(
        const AuthUser(
          id: 'u1',
          fullName: 'Usman Ali',
          email: 'u@example.com',
          phone: '+923001234567',
          role: UserRole.voter,
          approvalStatus: ApprovalStatus.approved,
          verificationStatus: VerificationStatus.verified,
          faceRegistered: true,
        ),
      );

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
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
  testWidgets('home order: identity, stats, then live elections',
      (tester) async {
    await pumpHome(tester);

    final identity =
        tester.getTopLeft(find.text('Your Identity is Verified')).dy;
    final stats = tester.getTopLeft(find.text('Active\nElections')).dy;
    final live = tester.getTopLeft(find.text('Live Elections Right Now')).dy;
    final actions = tester.getTopLeft(find.text('Quick Actions')).dy;

    expect(identity, lessThan(stats));
    expect(stats, lessThan(live));
    expect(live, lessThan(actions));

    // Every live election is listed, voted ones marked.
    expect(find.text('Live Poll One'), findsOneWidget);
    expect(find.text('Live Poll Two'), findsOneWidget);
    expect(find.text('You have voted'), findsOneWidget);
    expect(find.text('LIVE'), findsNWidgets(2));
    expect(find.text('Upcoming\nElections'), findsOneWidget);
    expect(find.text('Elections You\nVoted In'), findsOneWidget);
  });

  testWidgets('tapping a count opens the list with that filter',
      (tester) async {
    final router = await pumpHome(tester);

    await tester.tap(find.text('Elections You\nVoted In'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(
      router.routerDelegate.currentConfiguration.uri.queryParameters['filter'],
      'voted',
    );
    expect(find.text('Live Poll Two'), findsOneWidget);
    expect(find.text('Live Poll One'), findsNothing);
  });
}
