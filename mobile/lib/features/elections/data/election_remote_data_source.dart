import 'package:dio/dio.dart';

import '../../../core/constants/api_endpoints.dart';
import '../domain/failures/election_failure.dart';
import 'models/election_model.dart';
import 'models/election_results_model.dart';
import 'models/vote_receipt_model.dart';

/// Remote election and voting API access via Dio.
///
/// All responses use the `{ success, message, data, errors }` envelope.
class ElectionRemoteDataSource {
  ElectionRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<ElectionModel>> getElections() async {
    final response =
        await _dio.get<Map<String, dynamic>>(ApiEndpoints.elections);
    final elections = _readData(response.data)['elections'];
    if (elections is! List) {
      throw const ElectionFailure('Unexpected response from elections API.');
    }
    return elections
        .whereType<Map<String, dynamic>>()
        .map(ElectionModel.fromJson)
        .toList(growable: false);
  }

  Future<ElectionModel> getElection(String electionId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.election(electionId),
    );
    return ElectionModel.fromJson(
      _readObject(response.data, 'election'),
    );
  }

  Future<VoteReceiptModel> castVote({
    required String electionId,
    required String candidateId,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.electionVotes(electionId),
      data: {'candidateId': candidateId},
    );
    return VoteReceiptModel.fromJson(_readObject(response.data, 'receipt'));
  }

  Future<VoteReceiptModel> getMyReceipt(String electionId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.myElectionVote(electionId),
    );
    return VoteReceiptModel.fromJson(_readObject(response.data, 'receipt'));
  }

  Future<ElectionResultsModel> getResults(String electionId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.electionResults(electionId),
    );
    return ElectionResultsModel.fromJson(
      _readObject(response.data, 'results'),
    );
  }

  Map<String, dynamic> _readObject(Map<String, dynamic>? body, String key) {
    final value = _readData(body)[key];
    if (value is! Map<String, dynamic>) {
      throw const ElectionFailure('Unexpected response from elections API.');
    }
    return value;
  }

  Map<String, dynamic> _readData(Map<String, dynamic>? body) {
    if (body == null) {
      throw const ElectionFailure('Empty response from elections API.');
    }
    if (body['success'] == false) {
      throw ElectionFailure(messageFromBody(body));
    }
    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw const ElectionFailure('Unexpected response from elections API.');
    }
    return data;
  }

  /// Converts Dio and API envelope errors into [ElectionFailure].
  static ElectionFailure mapException(Object error) {
    if (error is ElectionFailure) return error;

    if (error is DioException) {
      final response = error.response;
      final responseData = response?.data;

      if (responseData is Map<String, dynamic>) {
        return ElectionFailure(
          messageFromBody(responseData),
          statusCode: response?.statusCode,
        );
      }

      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return const ElectionFailure(
            'Connection timed out. Check your network and try again.',
          );
        case DioExceptionType.connectionError:
          return const ElectionFailure(
            'Unable to reach the server. Check your connection and try again.',
          );
        default:
          return ElectionFailure(
            'Network request failed. Please try again.',
            statusCode: response?.statusCode,
          );
      }
    }

    return const ElectionFailure('Something went wrong. Please try again.');
  }

  /// Extracts the most specific message from an API error envelope.
  static String messageFromBody(Map<String, dynamic> body) {
    final errors = body['errors'];
    if (errors is List && errors.isNotEmpty) {
      final first = errors.first;
      if (first is Map) {
        final message = first['message'] ?? first['msg'];
        if (message is String && message.isNotEmpty) return message;
      }
      if (first is String && first.isNotEmpty) return first;
    }

    final message = body['message'];
    if (message is String && message.isNotEmpty) return message;

    return 'Request failed. Please try again.';
  }
}
