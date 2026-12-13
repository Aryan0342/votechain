import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../authentication/data/auth_remote_data_source.dart';
import '../domain/candidate_concerns.dart';
import '../domain/candidate_overview.dart';

/// The signed-in candidate's API: profile, elections, password.
class CandidateRemoteDataSource {
  CandidateRemoteDataSource(this._dio);

  final Dio _dio;

  Future<CandidateOverview> getOverview() async {
    try {
      final response =
          await _dio.get<Map<String, dynamic>>(ApiEndpoints.candidateMe);
      return CandidateOverview.fromJson(_data(response.data));
    } catch (error, stackTrace) {
      throw AuthRemoteDataSource.mapException(error, stackTrace);
    }
  }

  Future<CandidateOverview> updateManifesto(String manifesto) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        ApiEndpoints.candidateMe,
        data: {'manifesto': manifesto},
      );
      return CandidateOverview.fromJson(_data(response.data));
    } catch (error, stackTrace) {
      throw AuthRemoteDataSource.mapException(error, stackTrace);
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _dio.patch<Map<String, dynamic>>(
        ApiEndpoints.candidatePassword,
        data: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
      );
    } catch (error, stackTrace) {
      throw AuthRemoteDataSource.mapException(error, stackTrace);
    }
  }

  Future<List<Concern>> listConcerns() async {
    try {
      final response =
          await _dio.get<Map<String, dynamic>>(ApiEndpoints.candidateComplaints);
      final list = _data(response.data)['complaints'];
      return list is List
          ? list
              .whereType<Map<String, dynamic>>()
              .map(Concern.fromJson)
              .toList(growable: false)
          : const [];
    } catch (error, stackTrace) {
      throw AuthRemoteDataSource.mapException(error, stackTrace);
    }
  }

  Future<void> createConcern({
    required ConcernCategory category,
    required String subject,
    required String description,
    String? electionId,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.candidateComplaints,
        data: {
          'category': category.apiValue,
          'subject': subject,
          'description': description,
          if (electionId != null) 'electionId': electionId,
        },
      );
    } catch (error, stackTrace) {
      throw AuthRemoteDataSource.mapException(error, stackTrace);
    }
  }

  Future<void> reopenConcern(String id) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.candidateComplaintReopen(id),
        data: const <String, dynamic>{},
      );
    } catch (error, stackTrace) {
      throw AuthRemoteDataSource.mapException(error, stackTrace);
    }
  }

  Future<void> markConcernsRead() async {
    try {
      await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.candidateComplaintsRead,
        data: const <String, dynamic>{},
      );
    } catch (_) {
      // Only clears the badge; never worth an error.
    }
  }

  Future<AuditReport> getAudit(String electionId) async {
    try {
      final response = await _dio
          .get<Map<String, dynamic>>(ApiEndpoints.candidateAudit(electionId));
      final report = _data(response.data)['report'];
      if (report is! Map<String, dynamic>) {
        throw const FormatException('Unexpected audit response.');
      }
      return AuditReport.fromJson(report);
    } catch (error, stackTrace) {
      throw AuthRemoteDataSource.mapException(error, stackTrace);
    }
  }

  /// Downloads the PDF or CSV of the audit into a temporary file and returns its path.
  Future<String> downloadAudit(String electionId, String extension) async {
    try {
      final response = await _dio.get<List<int>>(
        ApiEndpoints.candidateAudit(electionId, extension),
        options: Options(responseType: ResponseType.bytes),
      );
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/votechain_audit.$extension');
      await file.writeAsBytes(response.data ?? const []);
      return file.path;
    } catch (error, stackTrace) {
      throw AuthRemoteDataSource.mapException(error, stackTrace);
    }
  }

  Map<String, dynamic> _data(Map<String, dynamic>? body) {
    final data = body?['data'];
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Unexpected response from candidate API.');
    }
    return data;
  }
}

final candidateRemoteDataSourceProvider =
    Provider<CandidateRemoteDataSource>((ref) {
  return CandidateRemoteDataSource(ref.watch(dioProvider));
});

/// The candidate's profile and elections (fresh each time the page opens).
final candidateOverviewProvider =
    FutureProvider.autoDispose<CandidateOverview>((ref) {
  return ref.watch(candidateRemoteDataSourceProvider).getOverview();
});

final candidateConcernsProvider =
    FutureProvider.autoDispose<List<Concern>>((ref) {
  return ref.watch(candidateRemoteDataSourceProvider).listConcerns();
});

final candidateAuditProvider =
    FutureProvider.autoDispose.family<AuditReport, String>((ref, electionId) {
  return ref.watch(candidateRemoteDataSourceProvider).getAudit(electionId);
});
