import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final ValueNotifier<int> authExpiredNotifier = ValueNotifier<int>(0);

class ApiClient {
  static const String _baseUrl = 'https://api.example.com';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _accessTokenKey = 'access_token';

  late final Dio dio;

  ApiClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: <String, String>{'Content-Type': 'application/json'},
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _attachToken,
        onResponse: _unwrapEnvelope,
        onError: _handleError,
      ),
    );
  }

  Future<void> _attachToken(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final String? token = await _storage.read(key: _accessTokenKey);
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  void _unwrapEnvelope(Response<dynamic> response, ResponseInterceptorHandler handler) {
    final dynamic body = response.data;
    if (body is Map<String, dynamic> && body.containsKey('data')) {
      response.data = body['data'];
    }
    handler.next(response);
  }

  Future<void> _handleError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    if (error.response?.statusCode == 401) {
      await _storage.delete(key: _accessTokenKey);
      authExpiredNotifier.value = authExpiredNotifier.value + 1;
    }
    handler.next(error);
  }

  static Future<void> saveToken(String token) =>
      _storage.write(key: _accessTokenKey, value: token);

  static Future<String?> readToken() => _storage.read(key: _accessTokenKey);

  static Future<void> clearToken() => _storage.delete(key: _accessTokenKey);
}
