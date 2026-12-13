import '../../elections/domain/entities/election.dart';

/// The candidate's own details, as held by the election office.
class CandidateProfileData {
  const CandidateProfileData({
    required this.id,
    required this.name,
    this.party,
    this.symbol,
    this.symbolImage,
    this.manifesto,
  });

  final String id;
  final String name;
  final String? party;
  final String? symbol;
  final String? symbolImage;
  final String? manifesto;

  factory CandidateProfileData.fromJson(Map<String, dynamic> json) {
    return CandidateProfileData(
      id: (json['id'] ?? '').toString(),
      name: json['name'] as String? ?? '',
      party: json['party'] as String?,
      symbol: json['symbol'] as String?,
      symbolImage: json['symbolImage'] as String?,
      manifesto: json['manifesto'] as String?,
    );
  }

  /// Up to two uppercase initials for the avatar.
  String get initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

/// One election the candidate is standing in, and how they did.
class CandidateElectionEntry {
  const CandidateElectionEntry({
    required this.electionId,
    required this.title,
    required this.startDate,
    required this.endDate,
    required this.phase,
    required this.candidatesCount,
    required this.resultsVisible,
    this.description,
    this.totalVotes,
    this.votes,
    this.percentage,
    this.rank,
    this.won,
  });

  final String electionId;
  final String title;
  final String? description;
  final DateTime startDate;
  final DateTime endDate;
  final ElectionPhase phase;
  final int candidatesCount;

  /// Voting has ended, so the numbers below are filled in.
  final bool resultsVisible;
  final int? totalVotes;
  final int? votes;
  final double? percentage;
  final int? rank;
  final bool? won;

  factory CandidateElectionEntry.fromJson(Map<String, dynamic> json) {
    return CandidateElectionEntry(
      electionId: (json['electionId'] ?? '').toString(),
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      startDate: DateTime.parse(json['startDate'] as String).toLocal(),
      endDate: DateTime.parse(json['endDate'] as String).toLocal(),
      phase: ElectionPhase.fromApi(json['phase'] as String?),
      candidatesCount: (json['candidatesCount'] as num?)?.toInt() ?? 0,
      resultsVisible: json['resultsVisible'] as bool? ?? false,
      totalVotes: (json['totalVotes'] as num?)?.toInt(),
      votes: (json['votes'] as num?)?.toInt(),
      percentage: (json['percentage'] as num?)?.toDouble(),
      rank: (json['rank'] as num?)?.toInt(),
      won: json['won'] as bool?,
    );
  }
}

class CandidateOverview {
  const CandidateOverview({required this.profile, required this.elections});

  final CandidateProfileData profile;
  final List<CandidateElectionEntry> elections;

  factory CandidateOverview.fromJson(Map<String, dynamic> json) {
    final elections = json['elections'];
    return CandidateOverview(
      profile: CandidateProfileData.fromJson(
        json['profile'] as Map<String, dynamic>,
      ),
      elections: elections is List
          ? elections
              .whereType<Map<String, dynamic>>()
              .map(CandidateElectionEntry.fromJson)
              .toList(growable: false)
          : const [],
    );
  }
}
