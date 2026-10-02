/// Final tally for one candidate.
class CandidateResult {
  const CandidateResult({
    required this.candidateId,
    required this.name,
    required this.votes,
    required this.percentage,
    this.party,
  });

  final String candidateId;
  final String name;
  final String? party;
  final int votes;

  /// Share of total votes, 0–100.
  final double percentage;
}

/// Election results visible once voting has ended or been closed.
class ElectionResults {
  const ElectionResults({
    required this.totalVotes,
    required this.candidates,
  });

  final int totalVotes;

  /// Candidates ordered by votes, highest first.
  final List<CandidateResult> candidates;
}
