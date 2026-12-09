import 'package:dio/dio.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';

enum ApiFailureKind {
  unauthorized,
  conflict,
  validation,
  network,
  server,
  invalidResponse,
}

class ApiException implements Exception {
  const ApiException(this.kind, {this.statusCode});

  final ApiFailureKind kind;
  final int? statusCode;

  factory ApiException.fromDio(DioException error) {
    final statusCode = error.response?.statusCode;
    if (statusCode == null) {
      return const ApiException(ApiFailureKind.network);
    }
    final kind = switch (statusCode) {
      401 => ApiFailureKind.unauthorized,
      409 => ApiFailureKind.conflict,
      422 => ApiFailureKind.validation,
      >= 500 => ApiFailureKind.server,
      _ => ApiFailureKind.server,
    };
    return ApiException(kind, statusCode: statusCode);
  }

  String localizedMessage(AppLocalizations strings) => switch (kind) {
    ApiFailureKind.unauthorized => strings.invalidCredentials,
    ApiFailureKind.conflict => strings.accountAlreadyExists,
    ApiFailureKind.validation => strings.validationError,
    ApiFailureKind.network => strings.networkError,
    ApiFailureKind.server => strings.serverError,
    ApiFailureKind.invalidResponse => strings.serverInvalidResponse,
  };
}
