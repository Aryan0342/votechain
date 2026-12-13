/// What a concern is about. The value is what the API stores.
enum ConcernCategory {
  resultCount('result_count'),
  ineligibleVoter('ineligible_voter'),
  votersBlocked('voters_blocked'),
  votesMissing('votes_missing'),
  other('other');

  const ConcernCategory(this.apiValue);
  final String apiValue;

  static ConcernCategory fromApi(String? value) => ConcernCategory.values
      .firstWhere((c) => c.apiValue == value, orElse: () => other);
}

enum ConcernStatus {
  open,
  underReview,
  resolved,
  rejected;

  static ConcernStatus fromApi(String? value) => switch (value) {
        'under_review' => underReview,
        'resolved' => resolved,
        'rejected' => rejected,
        _ => open,
      };
}

class Concern {
  const Concern({
    required this.id,
    required this.category,
    required this.subject,
    required this.description,
    required this.status,
    required this.createdAt,
    this.electionTitle,
    this.response,
    this.auditVerdict,
  });

  final String id;
  final ConcernCategory category;
  final String subject;
  final String description;
  final ConcernStatus status;
  final DateTime createdAt;
  final String? electionTitle;
  final String? response;
  final String? auditVerdict;

  factory Concern.fromJson(Map<String, dynamic> json) => Concern(
        id: (json['id'] ?? '').toString(),
        category: ConcernCategory.fromApi(json['category'] as String?),
        subject: json['subject'] as String? ?? '',
        description: json['description'] as String? ?? '',
        status: ConcernStatus.fromApi(json['status'] as String?),
        createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
        electionTitle: json['electionTitle'] as String?,
        response: json['response'] as String?,
        auditVerdict: json['auditVerdict'] as String?,
      );
}

enum AuditVerdict {
  verified,
  review,
  discrepancy;

  static AuditVerdict fromApi(String? value) => switch (value) {
        'verified' => verified,
        'discrepancy' => discrepancy,
        _ => review,
      };
}

/// One check of the audit, worded for a non-technical reader.
class AuditFinding {
  const AuditFinding({
    required this.level,
    required this.title,
    required this.text,
  });

  /// `ok`, `warn` or `fail`.
  final String level;
  final String title;
  final String text;

  factory AuditFinding.fromJson(Map<String, dynamic> json) => AuditFinding(
        level: json['level'] as String? ?? 'warn',
        title: (json['plainTitle'] ?? json['title'] ?? '').toString(),
        text: (json['plain'] ?? json['detail'] ?? '').toString(),
      );
}

class AuditTally {
  const AuditTally({
    required this.name,
    required this.votes,
    required this.percentage,
    this.onChain,
  });

  final String name;
  final int votes;
  final double percentage;
  final int? onChain;

  factory AuditTally.fromJson(Map<String, dynamic> json) => AuditTally(
        name: json['name'] as String? ?? '',
        votes: (json['votes'] as num?)?.toInt() ?? 0,
        percentage: (json['percentage'] as num?)?.toDouble() ?? 0,
        onChain: (json['onChain'] as num?)?.toInt(),
      );
}

/// The independent re-check of a finished election.
class AuditReport {
  const AuditReport({
    required this.verdict,
    required this.summary,
    required this.findings,
    required this.tally,
    required this.totalVotes,
    required this.eligibleVoters,
    required this.turnoutPercent,
    required this.latestHash,
    required this.reportHash,
    required this.generatedAt,
    this.explorerUrl,
    this.onChainTotal,
  });

  final AuditVerdict verdict;
  final String summary;
  final List<AuditFinding> findings;
  final List<AuditTally> tally;
  final int totalVotes;
  final int eligibleVoters;
  final double turnoutPercent;
  final String? latestHash;
  final String reportHash;
  final DateTime generatedAt;
  final String? explorerUrl;
  final int? onChainTotal;

  factory AuditReport.fromJson(Map<String, dynamic> json) {
    final reconciliation =
        (json['reconciliation'] as Map?)?.cast<String, dynamic>() ?? const {};
    final ledger = (json['ledger'] as Map?)?.cast<String, dynamic>() ?? const {};
    final chain =
        (json['blockchain'] as Map?)?.cast<String, dynamic>() ?? const {};
    List<T> list<T>(String key, T Function(Map<String, dynamic>) parse) =>
        ((json[key] as List?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(parse)
            .toList(growable: false);

    return AuditReport(
      verdict: AuditVerdict.fromApi(json['verdict'] as String?),
      summary: json['summary'] as String? ?? '',
      findings: list('findings', AuditFinding.fromJson),
      tally: list('tally', AuditTally.fromJson),
      totalVotes: (json['totalVotes'] as num?)?.toInt() ?? 0,
      eligibleVoters: (reconciliation['eligibleVoters'] as num?)?.toInt() ?? 0,
      turnoutPercent: (reconciliation['turnoutPercent'] as num?)?.toDouble() ?? 0,
      latestHash: ledger['latestHash'] as String?,
      reportHash: json['reportHash'] as String? ?? '',
      generatedAt: DateTime.parse(json['generatedAt'] as String).toLocal(),
      explorerUrl: chain['explorerUrl'] as String?,
      onChainTotal: (chain['onChainTotal'] as num?)?.toInt(),
    );
  }
}
