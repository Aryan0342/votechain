import '../../domain/entities/election_results.dart';
import 'json_readers.dart';

/// API DTO for `data.results`.
class ElectionResultsModel {
  const ElectionResultsModel({
    required this.totalVotes,
    required this.candidates,
  });

  factory ElectionResultsModel.fromJson(Map<String, dynamic> json) {
    final rawCandidates = json['candidates'];
    return ElectionResultsModel(
      totalVotes: readInt(json['totalVotes']),
      candidates: rawCandidates is List
          ? rawCandidates
              .whereType<Map<String, dynamic>>()
              .map(
                (candidate) => CandidateResult(
                  candidateId: readString(candidate['candidateId']) ?? '',
                  name: readString(candidate['name']) ?? '',
                  party: readString(candidate['party']),
                  votes: readInt(candidate['votes']),
                  percentage: readDouble(candidate['percentage']),
                ),
              )
              .toList(growable: false)
          : const [],
    );
  }

  final int totalVotes;
  final List<CandidateResult> candidates;

  ElectionResults toEntity() {
    final sorted = [...candidates]..sort((a, b) => b.votes.compareTo(a.votes));
    return ElectionResults(totalVotes: totalVotes, candidates: sorted);
  }
}
