import '../../domain/entities/vote_receipt.dart';
import 'json_readers.dart';

/// API DTO for `data.receipt`.
class VoteReceiptModel {
  const VoteReceiptModel({
    required this.receiptId,
    required this.electionId,
    required this.electionTitle,
    required this.candidateId,
    required this.candidateName,
    required this.candidateParty,
    required this.sequence,
    required this.receiptHash,
    required this.previousHash,
    required this.castAt,
  });

  factory VoteReceiptModel.fromJson(Map<String, dynamic> json) {
    return VoteReceiptModel(
      receiptId: readString(json['receiptId']) ?? '',
      electionId: readString(json['electionId']) ?? '',
      electionTitle: readString(json['electionTitle']) ?? '',
      candidateId: readString(json['candidateId']) ?? '',
      candidateName: readString(json['candidateName']) ?? '',
      candidateParty: readString(json['candidateParty']),
      sequence: readInt(json['sequence']),
      receiptHash: readString(json['receiptHash']) ?? '',
      previousHash: readString(json['previousHash']) ?? '',
      castAt: readDate(json['castAt']),
    );
  }

  final String receiptId;
  final String electionId;
  final String electionTitle;
  final String candidateId;
  final String candidateName;
  final String? candidateParty;
  final int sequence;
  final String receiptHash;
  final String previousHash;
  final DateTime castAt;

  VoteReceipt toEntity() => VoteReceipt(
        receiptId: receiptId,
        electionId: electionId,
        electionTitle: electionTitle,
        candidateId: candidateId,
        candidateName: candidateName,
        candidateParty: candidateParty,
        sequence: sequence,
        receiptHash: receiptHash,
        previousHash: previousHash,
        castAt: castAt,
      );
}
