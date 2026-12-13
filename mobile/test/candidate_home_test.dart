import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:votechain_mobile/features/candidate/data/candidate_data.dart';
import 'package:votechain_mobile/features/candidate/domain/candidate_overview.dart';
import 'package:votechain_mobile/features/candidate/presentation/pages/candidate_home_page.dart';
import 'package:votechain_mobile/features/elections/domain/entities/election.dart';
import 'package:votechain_mobile/l10n/generated/app_localizations.dart';
import 'package:votechain_mobile/theme/app_theme.dart';

class _FakeCandidateApi extends CandidateRemoteDataSource {
  _FakeCandidateApi(this.overview) : super(Dio());

  final CandidateOverview overview;

  @override
  Future<CandidateOverview> getOverview() async => overview;
}

CandidateElectionEntry _entry({
  required String title,
  required ElectionPhase phase,
  bool results = false,
  bool won = false,
}) {
  return CandidateElectionEntry(
    electionId: title,
    title: title,
    startDate: DateTime(2026, 1, 1),
    endDate: DateTime(2026, 1, 2),
    phase: phase,
    candidatesCount: 3,
    resultsVisible: results,
    totalVotes: results ? 120 : null,
    votes: results ? 70 : null,
    percentage: results ? 58.3 : null,
    rank: results ? 1 : null,
    won: results ? won : null,
  );
}

Future<void> _open(WidgetTester tester, CandidateOverview overview,
    {Locale locale = const Locale('en')}) async {
  tester.view.physicalSize = const Size(720, 1280);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        candidateRemoteDataSourceProvider
            .overrideWithValue(_FakeCandidateApi(overview)),
      ],
      child: MaterialApp(
        theme: AppTheme.dark,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const CandidateHomePage(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  const profile = CandidateProfileData(
    id: 'p1',
    name: 'Hamza Tariq',
    party: 'Group A',
    symbol: 'Balla',
    manifesto: 'Better roads',
  );

  testWidgets('shows the candidate and how they did once voting has ended',
      (tester) async {
    await _open(
      tester,
      CandidateOverview(
        profile: profile,
        elections: [
          _entry(title: 'Council 2026', phase: ElectionPhase.ended, results: true, won: true),
          _entry(title: 'Next year', phase: ElectionPhase.upcoming),
        ],
      ),
    );

    expect(find.text('Hello, Hamza'), findsOneWidget);
    expect(find.text('Hamza Tariq'), findsOneWidget);
    expect(find.text('Council 2026'), findsOneWidget);
    expect(find.text('You won this election'), findsOneWidget);
    expect(find.text('Your election history'), findsOneWidget);
    expect(find.text('70'), findsNWidgets(2), reason: 'the election card and the history total');
    expect(find.text('1 of 3'), findsOneWidget);

    // An election that has not finished shows no numbers, only the reason.
    await tester.scrollUntilVisible(find.text('Next year'), 200);
    expect(find.text('Your votes appear here when voting ends.'), findsOneWidget);
  });

  testWidgets('a candidate on no ballot yet is told so', (tester) async {
    await _open(
      tester,
      const CandidateOverview(profile: profile, elections: []),
    );

    expect(find.text('You are not on a ballot yet'), findsOneWidget);
  });

  testWidgets('the profile tab shows the manifesto and can change password',
      (tester) async {
    await _open(
      tester,
      const CandidateOverview(profile: profile, elections: []),
    );

    await tester.tap(find.text('Profile'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Better roads'), findsOneWidget);

    await tester.drag(find.byType(ListView).last, const Offset(0, -700));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Change password'), findsOneWidget);
  });

  testWidgets('works in Urdu without layout errors', (tester) async {
    await _open(
      tester,
      CandidateOverview(
        profile: profile,
        elections: [
          _entry(title: 'Council 2026', phase: ElectionPhase.ended, results: true, won: true),
        ],
      ),
      locale: const Locale('ur'),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('آپ نے یہ انتخاب جیت لیا'), findsOneWidget);
  });
}
