import 'package:dio/dio.dart';

sealed class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  factory ApiException.fromDio(DioException error) {
    final int? status = error.response?.statusCode;
    final dynamic data = error.response?.data;
    final String? serverMessage = _extractMessage(data);

    switch (status) {
      case 400:
        return ValidationException(serverMessage ?? 'Invalid request');
      case 401:
        return const UnauthorizedException();
      case 403:
        return const ForbiddenException();
      case 404:
        return NotFoundException(serverMessage ?? 'Not found');
      case 409:
        return ConflictException(serverMessage ?? 'Conflict');
      case 429:
        return const RateLimitedException();
      case null:
        if (error.type == DioExceptionType.connectionTimeout ||
            error.type == DioExceptionType.receiveTimeout) {
          return const NetworkException('Timeout');
        }
        return const NetworkException('No connection');
      default:
        if (status != null && status >= 500) {
          return ServerException(status, serverMessage);
        }
        return UnknownApiException(serverMessage ?? error.message ?? 'Unknown error');
    }
  }

  static String? _extractMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final dynamic error = data['error'] ?? data['message'];
      if (error is String) return error;
    }
    return null;
  }

  @override
  String toString() => '$runtimeType: $message';
}

class ValidationException extends ApiException {
  const ValidationException(super.message);
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException() : super('Unauthorized');
}

class ForbiddenException extends ApiException {
  const ForbiddenException() : super('Forbidden');
}

class NotFoundException extends ApiException {
  const NotFoundException(super.message);
}

class ConflictException extends ApiException {
  const ConflictException(super.message);
}

class RateLimitedException extends ApiException {
  const RateLimitedException() : super('Too many requests');
}

class NetworkException extends ApiException {
  const NetworkException(super.message);
}

class ServerException extends ApiException {
  final int statusCode;
  const ServerException(this.statusCode, [String? message])
      : super(message ?? 'Server error');
}

class UnknownApiException extends ApiException {
  const UnknownApiException(super.message);
}
