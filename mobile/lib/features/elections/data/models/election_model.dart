import '../../domain/entities/candidate.dart';
import '../../domain/entities/election.dart';
import 'json_readers.dart';

/// API DTO for a candidate (`elections[].candidates[]`).
class CandidateModel {
  const CandidateModel({
    required this.id,
    required this.name,
    this.party,
    this.symbol,
    this.symbolImage,
    this.manifesto,
  });

  factory CandidateModel.fromJson(Map<String, dynamic> json) {
    return CandidateModel(
      id: readId(json),
      name: readString(json['name']) ?? '',
      party: readString(json['party']),
      symbol: readString(json['symbol']),
      symbolImage: readString(json['symbolImage']),
      manifesto: readString(json['manifesto']),
    );
  }

  final String id;
  final String name;
  final String? party;
  final String? symbol;
  final String? symbolImage;
  final String? manifesto;

  Candidate toEntity() => Candidate(
        id: id,
        name: name,
        party: party,
        symbol: symbol,
        symbolImage: symbolImage,
        manifesto: manifesto,
      );
}

/// API DTO for an election (`data.elections[]` / `data.election`).
class ElectionModel {
  const ElectionModel({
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

  factory ElectionModel.fromJson(Map<String, dynamic> json) {
    final rawCandidates = json['candidates'];
    return ElectionModel(
      id: readId(json),
      title: readString(json['title']) ?? '',
      description: readString(json['description']) ?? '',
      startDate: readDate(json['startDate']),
      endDate: readDate(json['endDate']),
      phase: ElectionPhase.fromApi(readString(json['phase'])),
      candidates: rawCandidates is List
          ? rawCandidates
              .whereType<Map<String, dynamic>>()
              .map(CandidateModel.fromJson)
              .toList(growable: false)
          : const [],
      hasVoted: json['hasVoted'] == true,
      // Absent for older servers: then everyone may vote.
      eligible: json['eligible'] != false,
    );
  }

  final String id;
  final String title;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final ElectionPhase phase;
  final List<CandidateModel> candidates;
  final bool hasVoted;
  final bool eligible;

  Election toEntity() => Election(
        id: id,
        title: title,
        description: description,
        startDate: startDate,
        endDate: endDate,
        phase: phase,
        candidates: candidates
            .map((candidate) => candidate.toEntity())
            .toList(growable: false),
        hasVoted: hasVoted,
        eligible: eligible,
      );
}
