import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../api/api_exception.dart';
import 'providers.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final bool isSubmitting;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.unknown,
    this.isSubmitting = false,
    this.errorMessage,
  });

  AuthState copyWith({
    AuthStatus? status,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
  }) =>
      AuthState(
        status: status ?? this.status,
        isSubmitting: isSubmitting ?? this.isSubmitting,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );
}

final StateNotifierProvider<AuthController, AuthState> authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>(
  (Ref ref) => AuthController(ref.read(apiClientProvider)),
);

class AuthController extends StateNotifier<AuthState> {
  final ApiClient _api;

  AuthController(this._api) : super(const AuthState()) {
    _bootstrap();
    authExpiredNotifier.addListener(_onExpired);
  }

  @override
  void dispose() {
    authExpiredNotifier.removeListener(_onExpired);
    super.dispose();
  }

  Future<void> _bootstrap() async {
    final String? token = await ApiClient.readToken();
    state = state.copyWith(
      status: token == null || token.isEmpty
          ? AuthStatus.unauthenticated
          : AuthStatus.authenticated,
    );
  }

  void _onExpired() {
    if (state.status == AuthStatus.authenticated) {
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> login({required String email, required String password}) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final Response<dynamic> res = await _api.dio.post<dynamic>(
        '/api/v1/auth/login',
        data: <String, String>{'email': email, 'password': password},
      );
      final String? token = _extractAccessToken(res.data);
      if (token == null) {
        state = state.copyWith(
          isSubmitting: false,
          errorMessage: 'Malformed server response',
        );
        return;
      }
      await ApiClient.saveToken(token);
      state = state.copyWith(
        status: AuthStatus.authenticated,
        isSubmitting: false,
      );
    } on DioException catch (e) {
      final ApiException err = ApiException.fromDio(e);
      state = state.copyWith(isSubmitting: false, errorMessage: err.message);
    }
  }

  Future<void> logout() async {
    await ApiClient.clearToken();
    state = state.copyWith(status: AuthStatus.unauthenticated);
  }

  static String? _extractAccessToken(dynamic data) {
    if (data is! Map<String, dynamic>) return null;
    final dynamic tokens = data['tokens'];
    if (tokens is Map<String, dynamic>) {
      final dynamic access = tokens['access_token'];
      if (access is String) return access;
    }
    final dynamic flat = data['access_token'];
    if (flat is String) return flat;
    return null;
  }
}
