/// Receipt returned after a vote is recorded on the VoteChain ledger.
///
/// [receiptHash] is a SHA-256 hash chained to [previousHash], forming a
/// tamper-evident ledger of votes.
class VoteReceipt {
  const VoteReceipt({
    required this.receiptId,
    required this.electionId,
    required this.electionTitle,
    required this.candidateId,
    required this.candidateName,
    required this.sequence,
    required this.receiptHash,
    required this.previousHash,
    required this.castAt,
    this.candidateParty,
  });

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
}
