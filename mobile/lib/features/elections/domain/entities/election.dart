import 'candidate.dart';

/// Server-computed lifecycle phase of an election.
enum ElectionPhase {
  upcoming('upcoming'),
  active('active'),
  ended('ended'),
  closed('closed');

  const ElectionPhase(this.apiValue);

  final String apiValue;

  static ElectionPhase fromApi(String? value) {
    return ElectionPhase.values.firstWhere(
      (phase) => phase.apiValue == value,
      orElse: () => ElectionPhase.upcoming,
    );
  }

  /// Voting has finished (time elapsed or closed by an administrator).
  bool get isFinished =>
      this == ElectionPhase.ended || this == ElectionPhase.closed;
}

/// The primary action a voter can take on an election.
enum ElectionAction {
  /// Active and the voter has not voted yet.
  vote,

  /// The voter already cast a ballot in this election.
  viewReceipt,

  /// Voting has not opened yet.
  awaitingStart,

  /// Voting finished — results are available.
  viewResults,

  /// The election is limited to groups this voter is not in.
  notEligible,
}

/// Election visible to voters (drafts are never returned by the API).
class Election {
  const Election({
    required this.id,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.phase,
    required this.candidates,
    required this.hasVoted,
    this.eligible = true,
  });

  final String id;
  final String title;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final ElectionPhase phase;
  final List<Candidate> candidates;
  final bool hasVoted;

  /// False when the election is limited to voter-list groups this voter is not in.
  final bool eligible;

  bool get isActive => phase == ElectionPhase.active;

  /// Voting is open and this voter has not voted.
  bool get canVote => isActive && !hasVoted && eligible;

  /// Results are published once the voting period is over.
  bool get resultsAvailable =>
      phase == ElectionPhase.ended || phase == ElectionPhase.closed;

  /// Resolves the main call-to-action for this voter.
  ElectionAction get primaryAction {
    if (hasVoted) return ElectionAction.viewReceipt;
    switch (phase) {
      case ElectionPhase.active:
        return eligible ? ElectionAction.vote : ElectionAction.notEligible;
      case ElectionPhase.upcoming:
        return eligible
            ? ElectionAction.awaitingStart
            : ElectionAction.notEligible;
      case ElectionPhase.ended:
      case ElectionPhase.closed:
        return ElectionAction.viewResults;
    }
  }

  Candidate? candidateById(String candidateId) {
    for (final candidate in candidates) {
      if (candidate.id == candidateId) return candidate;
    }
    return null;
  }
}
