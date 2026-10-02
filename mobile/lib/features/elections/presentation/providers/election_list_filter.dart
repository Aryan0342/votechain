import '../../domain/entities/election.dart';

/// Status filter chips on the Available Elections screen.
enum ElectionListFilter {
  all('All'),
  active('Active'),
  upcoming('Upcoming'),
  ended('Ended');

  const ElectionListFilter(this.label);

  final String label;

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
