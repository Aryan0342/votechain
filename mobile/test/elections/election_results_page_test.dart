import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:votechain_mobile/features/elections/domain/entities/election.dart';
import 'package:votechain_mobile/features/elections/domain/entities/election_results.dart';
import 'package:votechain_mobile/features/elections/presentation/elections_routes.dart';

import 'election_fakes.dart';
import 'election_widgets_test.dart' show pumpElectionsApp;

CandidateResult _result(String id, String name, int votes, double percent,
        {String? party}) =>
    CandidateResult(
      candidateId: id,
      name: name,
      party: party,
      votes: votes,
      percentage: percent,
    );

Future<void> _open(
  WidgetTester tester, {
  required ElectionResults results,
  bool hasVoted = false,
}) async {
  final repository = FakeElectionRepository(
    elections: [
      buildElection(
        id: 'e1',
        title: 'Student Council',
        phase: ElectionPhase.ended,
        hasVoted: hasVoted,
      ),
    ],
    results: results,
  );
  await pumpElectionsApp(
    tester,
    repository: repository,
    initialLocation: ElectionsRoutes.results('e1'),
  );
  // Let the entrance animation finish.
  await tester.pump(const Duration(seconds: 2));
}

void main() {
  group('Election results', () {
    testWidgets('shows the winner, the numbers and a ranked list',
        (tester) async {
      await _open(
        tester,
        results: ElectionResults(
          totalVotes: 10,
          candidates: [
            _result('c1', 'Arslan Khalid', 6, 60, party: 'Progressive'),
            _result('c2', 'Sarah Ahmed', 3, 30),
            _result('c3', 'Bilal Raza', 1, 10),
          ],
        ),
      );

      expect(find.text('Student Council'), findsOneWidget);
      expect(find.text('Official Results'), findsOneWidget);
      expect(find.text('WINNER'), findsOneWidget);
      // The winner appears in the hero, the vote-share bars and the list.
      expect(find.text('Arslan Khalid'), findsNWidgets(3));
      expect(find.text('60%'), findsNWidgets(3));
      expect(find.text('Total votes'), findsOneWidget);
      expect(find.text('+3 votes'), findsOneWidget);
      expect(find.text('Ranked results'), findsOneWidget);
      // Three candidates: vote-share bars, not the two-way comparison.
      expect(find.text('Vote share'), findsOneWidget);
      expect(find.text('Head to head'), findsNothing);
    });

    testWidgets('two candidates get a head-to-head bar', (tester) async {
      await _open(
        tester,
        results: ElectionResults(
          totalVotes: 3,
          candidates: [
            _result('c1', 'Arslan Khalid', 2, 66.7),
            _result('c2', 'Sarah Ahmed', 1, 33.3),
          ],
        ),
      );

      expect(find.text('Head to head'), findsOneWidget);
    });

    testWidgets('a tie has no winner', (tester) async {
      await _open(
        tester,
        results: ElectionResults(
          totalVotes: 4,
          candidates: [
            _result('c1', 'Arslan Khalid', 2, 50),
            _result('c2', 'Sarah Ahmed', 2, 50),
          ],
        ),
      );

      expect(find.text('Election tied'), findsOneWidget);
      expect(find.text('WINNER'), findsNothing);
      // Both are rank 1.
      expect(find.text('1'), findsNWidgets(2));
    });

    testWidgets('no votes shows a neutral message, not a winner',
        (tester) async {
      await _open(
        tester,
        results: ElectionResults(
          totalVotes: 0,
          candidates: [
            _result('c1', 'Arslan Khalid', 0, 0),
            _result('c2', 'Sarah Ahmed', 0, 0),
          ],
        ),
      );

      expect(find.text('No votes were cast'), findsOneWidget);
      expect(find.text('WINNER'), findsNothing);
      expect(find.text('Head to head'), findsNothing);
    });

    testWidgets('winner is my choice: said once, in the hero', (tester) async {
      await _open(
        tester,
        hasVoted: true,
        results: ElectionResults(
          totalVotes: 3,
          candidates: [
            _result('c1', 'Arslan Khalid', 2, 66.7),
            _result('c2', 'Sarah Ahmed', 1, 33.3),
          ],
        ),
      );

      // The fake receipt is for candidate c1, who also won.
      expect(find.text('You voted for this candidate'), findsOneWidget);
      expect(find.text('Your vote'), findsNothing);
    });

    testWidgets('someone else won: my row carries the Your vote marker',
        (tester) async {
      await _open(
        tester,
        hasVoted: true,
        results: ElectionResults(
          totalVotes: 3,
          candidates: [
            _result('c2', 'Sarah Ahmed', 2, 66.7),
            _result('c1', 'Arslan Khalid', 1, 33.3),
          ],
        ),
      );

      expect(find.text('You voted for this candidate'), findsNothing);
      expect(find.text('Your vote'), findsOneWidget);
      // Neutral: the other candidate is not labelled as having lost.
      expect(find.textContaining('Lost'), findsNothing);
    });
  });

  group('Many candidates', () {
    // Ten leaders, then the voter's own candidate (rank 11), then one more.
    ElectionResults many() {
      final list = <CandidateResult>[
        for (var i = 1; i <= 10; i++)
          _result('x$i', 'Leader $i', 30 - i, (30 - i) / 3),
        _result('c1', 'Arslan Khalid', 2, 1),
        _result('z', 'Zed Twelve', 1, 0.5),
      ];
      return ElectionResults(totalVotes: 250, candidates: list);
    }

    Future<void> scrollTo(WidgetTester tester, Finder finder) =>
        tester.scrollUntilVisible(
          finder,
          400,
          scrollable: find.byType(Scrollable).first,
        );

    testWidgets('summarises the top five and lists the rest as one line',
        (tester) async {
      await _open(tester, results: many());

      expect(find.text('Vote share'), findsOneWidget);
      expect(find.text('Head to head'), findsNothing);
      expect(find.textContaining('Others: 7 candidates'), findsOneWidget);
    });

    testWidgets('shows the top ten first and builds the list lazily',
        (tester) async {
      await _open(tester, hasVoted: true, results: many());

      await scrollTo(tester, find.text('Top 10'));
      expect(find.text('Top 10'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
      // Rank 11 and 12 are not in the Top 10 list.
      expect(find.text('Zed Twelve'), findsNothing);
    });

    testWidgets('your candidate far down gets a shortcut', (tester) async {
      await _open(tester, hasVoted: true, results: many());

      await scrollTo(tester, find.text('Your candidate: #11'));
      expect(find.text('Your candidate: #11'), findsOneWidget);
    });

    testWidgets('All shows everyone and search narrows the list',
        (tester) async {
      await _open(tester, results: many());

      await scrollTo(tester, find.text('All'));
      await tester.ensureVisible(find.text('All'));
      await tester.pump();
      await tester.tap(find.text('All'));
      await tester.pump();
      await scrollTo(tester, find.text('Zed Twelve'));
      expect(find.text('Zed Twelve'), findsOneWidget);

      // Back up to the search box (it scrolled away with the header).
      await tester.scrollUntilVisible(
        find.byType(TextField),
        -400,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'leader 3');
      await tester.pump();
      expect(find.text('Leader 3'), findsWidgets);
      expect(find.text('Zed Twelve'), findsNothing);

      await tester.enterText(find.byType(TextField), 'nobody');
      await tester.pump();
      expect(find.text('No candidate matches your search.'), findsOneWidget);
    });
  });
}
