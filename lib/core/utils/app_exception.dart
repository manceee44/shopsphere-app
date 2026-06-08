enum AppExceptionType {
  noInternet,
  apiFailure,
  emptyResponse,
  hiveFailure,
  syncFailure,
  unknown,
}

class AppException implements Exception {
  final String message;
  final AppExceptionType type;
  final dynamic originalError;

  const AppException({
    required this.message,
    required this.type,
    this.originalError,
  });

  factory AppException.noInternet() => const AppException(
        message: 'No internet connection',
        type: AppExceptionType.noInternet,
      );

  factory AppException.apiFailure([String? message, dynamic error]) =>
      AppException(
        message: message ?? 'API request failed',
        type: AppExceptionType.apiFailure,
        originalError: error,
      );

  factory AppException.emptyResponse() => const AppException(
        message: 'No data available',
        type: AppExceptionType.emptyResponse,
      );

  factory AppException.hiveFailure([String? message, dynamic error]) =>
      AppException(
        message: message ?? 'Local storage error',
        type: AppExceptionType.hiveFailure,
        originalError: error,
      );

  factory AppException.syncFailure([String? message, dynamic error]) =>
      AppException(
        message: message ?? 'Sync failed',
        type: AppExceptionType.syncFailure,
        originalError: error,
      );

  @override
  String toString() => 'AppException($type): $message';
}
