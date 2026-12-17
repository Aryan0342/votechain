import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../domain/entities/verification_documents.dart';
import '../domain/entities/verification_status_result.dart';
import '../domain/failures/verification_failure.dart';

/// Remote verification API access via Dio.
class VerificationRemoteDataSource {
  VerificationRemoteDataSource(this._dio);

  final Dio _dio;

  static const Duration _uploadTimeout = Duration(seconds: 90);

  /// Submits the CNIC number for admin review (documents uploaded earlier).
  Future<VerificationStatusResult> submitVerification(
    VerificationSubmission submission,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.verificationSubmit,
      data: submission.toJson(),
      // The server compares the selfie with the voter-list photo meanwhile.
      options: Options(receiveTimeout: const Duration(seconds: 30)),
    );

    return _parseStatus(response.data);
  }

  /// Asks the server whether [cnicNumber] can be used (409 when another
  /// account already has it).
  Future<void> checkCnic(String cnicNumber) async {
    await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.verificationCnicCheck,
      data: {'cnicNumber': cnicNumber},
    );
  }

  /// Uploads prepared JPEG [files] as multipart/form-data.
  Future<VerificationDocumentsStatus> uploadDocuments(
    Map<VerificationDocumentType, Uint8List> files, {
    ProgressCallback? onSendProgress,
  }) async {
    final formData = FormData();
    for (final entry in files.entries) {
      formData.files.add(
        MapEntry(
          entry.key.fieldName,
          MultipartFile.fromBytes(
            entry.value,
            filename: '${entry.key.fieldName}.jpg',
            contentType: DioMediaType('image', 'jpeg'),
          ),
        ),
      );
    }

    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.verificationDocuments,
      data: formData,
      options: Options(
        sendTimeout: _uploadTimeout,
        receiveTimeout: _uploadTimeout,
      ),
      onSendProgress: onSendProgress,
    );

    return _parseDocuments(response.data);
  }

  /// Fetches which verification documents the backend holds.
  Future<VerificationDocumentsStatus> getDocuments() async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.verificationDocuments,
    );

    return _parseDocuments(response.data);
  }

  VerificationDocumentsStatus _parseDocuments(Map<String, dynamic>? body) {
    final data = _readDataMap(body);
    final documents = data['documents'];
    if (documents is! Map<String, dynamic>) {
      throw const VerificationFailure(
        'Unexpected response from verification API.',
      );
    }
    return VerificationDocumentsStatus.fromJson(documents);
  }

  /// Fetches the authenticated user's verification status.
  Future<VerificationStatusResult> getVerificationStatus() async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.verificationStatus,
    );

    return _parseStatus(response.data);
  }

  VerificationStatusResult _parseStatus(Map<String, dynamic>? body) {
    final data = _readDataMap(body);
    final statusJson = data['status'];

    if (statusJson is! Map<String, dynamic>) {
      throw const VerificationFailure(
        'Unexpected response from verification API.',
      );
    }

    return VerificationStatusResult.fromJson(statusJson);
  }

  Map<String, dynamic> _readDataMap(Map<String, dynamic>? body) {
    if (body == null) {
      throw const VerificationFailure('Empty response from verification API.');
    }

    if (body['success'] == false) {
      throw VerificationFailure(_messageFromBody(body));
    }

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw const VerificationFailure(
        'Unexpected response from verification API.',
      );
    }

    return data;
  }

  /// Converts Dio and API envelope errors into [VerificationFailure].
  static VerificationFailure mapException(Object error) {
    if (error is VerificationFailure) {
      return error;
    }

    if (error is DioException) {
      final responseData = error.response?.data;

      if (responseData is Map<String, dynamic>) {
        return VerificationFailure(_messageFromBody(responseData));
      }

      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return const VerificationFailure(
            'Connection timed out. Check your network and try again.',
          );
        case DioExceptionType.connectionError:
          return const VerificationFailure(
            'Unable to reach the server. Check your connection and API URL.',
          );
        default:
          return const VerificationFailure(
            'Network request failed. Please try again.',
          );
      }
    }

    return const VerificationFailure('Something went wrong. Please try again.');
  }

  static String _messageFromBody(Map<String, dynamic> body) {
    final fieldMessage = _firstFieldErrorMessage(body['errors']);
    if (fieldMessage != null) {
      return fieldMessage;
    }

    final message = body['message'];
    if (message is String && message.isNotEmpty) {
      return message;
    }

    return 'Request failed. Please try again.';
  }

  static String? _firstFieldErrorMessage(Object? errors) {
    if (errors is! List || errors.isEmpty) {
      return null;
    }

    final first = errors.first;
    if (first is Map) {
      final message = first['message'] ?? first['msg'];
      if (message is String && message.isNotEmpty) {
        return message;
      }
    }

    if (first is String && first.isNotEmpty) {
      return first;
    }

    return null;
  }
}
