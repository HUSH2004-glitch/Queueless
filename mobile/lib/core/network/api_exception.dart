import 'package:dio/dio.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';

enum ApiFailureKind {
  unauthorized,
  conflict,
  validation,
  rateLimited,
  network,
  server,
  invalidResponse,
}

class ApiException implements Exception {
  const ApiException(this.kind, {this.statusCode, this.code, this.params = const {}});

  final ApiFailureKind kind;
  final int? statusCode;
  final String? code;
  final Map<String, dynamic> params;

  factory ApiException.fromDio(DioException error) {
    final statusCode = error.response?.statusCode;
    if (statusCode == null) {
      return const ApiException(ApiFailureKind.network);
    }
    final kind = switch (statusCode) {
      401 => ApiFailureKind.unauthorized,
      409 => ApiFailureKind.conflict,
      422 => ApiFailureKind.validation,
      429 => ApiFailureKind.rateLimited,
      >= 500 => ApiFailureKind.server,
      _ => ApiFailureKind.server,
    };
    final body = error.response?.data;
    final code = body is Map<String, dynamic> ? body['code'] as String? : null;
    final params = body is Map<String, dynamic> && body['params'] is Map
        ? Map<String, dynamic>.from(body['params'] as Map)
        : const <String, dynamic>{};
    return ApiException(kind, statusCode: statusCode, code: code, params: params);
  }

  String localizedMessage(AppLocalizations strings) {
    final mapped = switch (code) {
      'INCORRECT_EMAIL_OR_PASSWORD' => strings.invalidCredentials,
      'ERROR_INVALID_OR_EXPIRED_AUTHENTICATION_CREDENTIALS' => strings.invalidCredentials,
      'ERROR_AN_ACCOUNT_WITH_THIS_EMAIL_ALREADY_EXISTS' => strings.accountAlreadyExists,
      'REPORT_RATE_LIMIT' => strings.reportRateLimit,
      'VALIDATION_ERROR' => strings.validationError,
      _ => null,
    };
    return mapped ?? switch (kind) {
    ApiFailureKind.unauthorized => strings.invalidCredentials,
    ApiFailureKind.conflict => strings.requestConflict,
    ApiFailureKind.validation => strings.validationError,
    ApiFailureKind.rateLimited => strings.reportRateLimit,
    ApiFailureKind.network => strings.networkError,
    ApiFailureKind.server => strings.serverError,
    ApiFailureKind.invalidResponse => strings.serverInvalidResponse,
    };
  }
}
