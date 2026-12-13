import 'package:flutter_test/flutter_test.dart';
import 'package:votechain_mobile/features/candidate/domain/candidate_concerns.dart';

void main() {
  test('a concern is read with its answer and the audit verdict', () {
    final concern = Concern.fromJson({
      'id': 'c1',
      'category': 'result_count',
      'subject': 'Count looks wrong',
      'description': 'I expected more votes.',
      'status': 'under_review',
      'createdAt': '2026-12-13T10:00:00.000Z',
      'electionTitle': 'Student Council',
      'response': 'We checked.',
      'auditVerdict': 'verified',
    });
    expect(concern.category, ConcernCategory.resultCount);
    expect(concern.status, ConcernStatus.underReview);
    expect(concern.response, 'We checked.');
    expect(concern.auditVerdict, 'verified');
  });

  test('unknown category and status fall back safely', () {
    final concern = Concern.fromJson({
      'id': 'c2',
      'category': 'something-new',
      'subject': 's',
      'description': 'd',
      'status': 'weird',
      'createdAt': '2026-12-13T10:00:00.000Z',
    });
    expect(concern.category, ConcernCategory.other);
    expect(concern.status, ConcernStatus.open);
    expect(concern.response, isNull);
  });

  test('an audit report uses the plain-language wording of each check', () {
    final report = AuditReport.fromJson({
      'verdict': 'discrepancy',
      'summary': 'Something does not add up.',
      'generatedAt': '2026-12-13T10:00:00.000Z',
      'reportHash': 'ab' * 32,
      'totalVotes': 3,
      'findings': [
        {
          'level': 'fail',
          'title': 'Hash chain',
          'detail': 'broken at vote #2',
          'plainTitle': 'No vote was changed',
          'plain': 'A vote was changed after it was cast.',
        },
      ],
      'tally': [
        {'name': 'A', 'votes': 2, 'percentage': 66.7, 'onChain': 2},
        {'name': 'B', 'votes': 1, 'percentage': 33.3},
      ],
      'reconciliation': {'eligibleVoters': 10, 'turnoutPercent': 30},
      'ledger': {'latestHash': 'cd' * 32},
      'blockchain': {'explorerUrl': 'https://x/y', 'onChainTotal': 3},
    });
    expect(report.verdict, AuditVerdict.discrepancy);
    expect(report.findings.single.title, 'No vote was changed');
    expect(report.findings.single.text, 'A vote was changed after it was cast.');
    expect(report.tally.first.onChain, 2);
    expect(report.tally.last.onChain, isNull);
    expect(report.eligibleVoters, 10);
    expect(report.explorerUrl, 'https://x/y');
  });
}
