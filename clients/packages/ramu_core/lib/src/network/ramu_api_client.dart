import 'package:dio/dio.dart';

import '../config/ramu_env.dart';
import '../config/ramu_supabase.dart';
import '../models/api_response.dart';
import '../models/health_response.dart';
import '../models/outlet_dto.dart';
import 'auth_token_interceptor.dart';

class RamuApiClient {
  RamuApiClient({
    required RamuEnv env,
    Dio? dio,
    AccessTokenProvider? tokenProvider,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: env.apiBaseUrl,
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 15),
                headers: const {'Content-Type': 'application/json'},
              ),
            ) {
    _dio.interceptors.add(
      AuthTokenInterceptor(
        tokenProvider: tokenProvider ?? RamuSupabase.currentAccessToken,
      ),
    );
  }

  final Dio _dio;

  Dio get dio => _dio;

  Future<HealthResponse> checkHealth() async {
    final response = await _dio.get<Map<String, dynamic>>('/health');
    final body = response.data;
    if (body == null) {
      throw StateError('Empty health response');
    }
    final envelope = ApiResponse<HealthResponse>.fromJson(
      body,
      (raw) => HealthResponse.fromJson(raw! as Map<String, dynamic>),
    );
    if (!envelope.success || envelope.data == null) {
      throw StateError(envelope.error?.message ?? 'Health check failed');
    }
    return envelope.data!;
  }

  Future<List<OutletDto>> fetchOutlets() async {
    final response = await _dio.get<Map<String, dynamic>>('/public/outlets');
    final body = response.data;
    if (body == null) {
      throw StateError('Empty outlets response');
    }
    final envelope = ApiResponse<List<OutletDto>>.fromJson(
      body,
      (raw) => (raw! as List<dynamic>)
          .map((e) => OutletDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
    if (!envelope.success || envelope.data == null) {
      throw StateError(envelope.error?.message ?? 'Failed to load outlets');
    }
    return envelope.data!;
  }
}
