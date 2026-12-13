import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../authentication/data/auth_remote_data_source.dart';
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
