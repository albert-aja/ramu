import 'package:dio/dio.dart';

typedef AccessTokenProvider = String? Function();

class AuthTokenInterceptor extends Interceptor {
  AuthTokenInterceptor({required AccessTokenProvider tokenProvider})
      : _tokenProvider = tokenProvider;

  final AccessTokenProvider _tokenProvider;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _tokenProvider();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}
