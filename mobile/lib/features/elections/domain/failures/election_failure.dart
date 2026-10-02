/// Domain-level failure for election and voting requests.
class ElectionFailure implements Exception {
  const ElectionFailure(this.message, {this.statusCode});

  /// User-facing message (the API message when available).
  final String message;

  /// HTTP status code, when the failure came from an API response.
  final int? statusCode;

  bool get isNotFound => statusCode == 404;

  bool get isForbidden => statusCode == 403;

  /// 409 "You have already voted in this election".
  bool get isAlreadyVoted =>
      statusCode == 409 && message.toLowerCase().contains('already voted');

  @override
  String toString() => message;
}
