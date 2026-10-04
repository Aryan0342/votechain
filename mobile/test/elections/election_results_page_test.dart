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
      // The winner appears in the hero and in the ranked list.
      expect(find.text('Arslan Khalid'), findsNWidgets(2));
      expect(find.text('60%'), findsNWidgets(2));
      expect(find.text('Total votes'), findsOneWidget);
      expect(find.text('+3 votes'), findsOneWidget);
      expect(find.text('Ranked results'), findsOneWidget);
      // Three candidates: no two-way comparison bar.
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
}
