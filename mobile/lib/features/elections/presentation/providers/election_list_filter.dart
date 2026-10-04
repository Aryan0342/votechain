import '../../domain/entities/election.dart';
import '../../../../l10n/l10n.dart';

/// Status filter chips on the Available Elections screen.
enum ElectionListFilter {
  all,
  active,
  upcoming,
  voted,
  ended;

  /// The chip text in the voter's language.
  String label(AppLocalizations l10n) {
    switch (this) {
      case ElectionListFilter.all:
        return l10n.filterAll;
      case ElectionListFilter.active:
        return l10n.filterActive;
      case ElectionListFilter.upcoming:
        return l10n.filterUpcoming;
      case ElectionListFilter.voted:
        return l10n.filterVoted;
      case ElectionListFilter.ended:
        return l10n.filterEnded;
    }
  }

  /// The big title above the list: it says what the list shows, so "Election
  /// Results" from Home is not headed "Available Elections".
  String heading(AppLocalizations l10n) {
    switch (this) {
      case ElectionListFilter.all:
        return l10n.electionsAvailable;
      case ElectionListFilter.active:
        return l10n.electionsHeadingActive;
      case ElectionListFilter.upcoming:
        return l10n.electionsHeadingUpcoming;
      case ElectionListFilter.voted:
        return l10n.electionsHeadingVoted;
      case ElectionListFilter.ended:
        return l10n.homeElectionResults;
    }
  }

  static ElectionListFilter fromQuery(String? value) {
    return ElectionListFilter.values.firstWhere(
      (filter) => filter.name == value,
      orElse: () => ElectionListFilter.all,
    );
  }

  bool matches(Election election) {
    switch (this) {
      case ElectionListFilter.all:
        return true;
      case ElectionListFilter.active:
        return election.phase == ElectionPhase.active;
      case ElectionListFilter.upcoming:
        return election.phase == ElectionPhase.upcoming;
      case ElectionListFilter.voted:
        return election.hasVoted;
      case ElectionListFilter.ended:
        return election.phase.isFinished;
    }
  }
}

/// Filter + search query for the elections list.
class ElectionListQuery {
  const ElectionListQuery({
    this.filter = ElectionListFilter.all,
    this.search = '',
  });

  final ElectionListFilter filter;
  final String search;

  ElectionListQuery copyWith({ElectionListFilter? filter, String? search}) {
    return ElectionListQuery(
      filter: filter ?? this.filter,
      search: search ?? this.search,
    );
  }

  /// Applies [filter] and a case-insensitive [search] over title,
  /// description and candidate names/parties.
  List<Election> apply(List<Election> elections) {
    final needle = search.trim().toLowerCase();
    return elections.where((election) {
      if (!filter.matches(election)) return false;
      if (needle.isEmpty) return true;
      if (election.title.toLowerCase().contains(needle)) return true;
      if (election.description.toLowerCase().contains(needle)) return true;
      return election.candidates.any(
        (candidate) =>
            candidate.name.toLowerCase().contains(needle) ||
            (candidate.party?.toLowerCase().contains(needle) ?? false),
      );
    }).toList(growable: false);
  }
}
