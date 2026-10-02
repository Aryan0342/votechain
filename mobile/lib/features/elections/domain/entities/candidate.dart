/// Candidate standing in an election.
class Candidate {
  const Candidate({
    required this.id,
    required this.name,
    this.party,
    this.symbol,
    this.manifesto,
  });

  final String id;
  final String name;
  final String? party;
  final String? symbol;
  final String? manifesto;

  /// Up to two uppercase initials for avatar placeholders.
  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
