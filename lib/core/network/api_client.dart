import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import '../utils/app_exception.dart';
import '../utils/app_logger.dart';

class ApiClient {
  late final Dio _dio;

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(
          seconds: AppConstants.connectTimeoutSeconds,
        ),
        receiveTimeout: const Duration(
          seconds: AppConstants.receiveTimeoutSeconds,
        ),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          AppLogger.debug(
            'REQUEST [${options.method}] ${options.uri}',
          );
          handler.next(options);
        },
        onResponse: (response, handler) {
          AppLogger.debug(
            'RESPONSE [${response.statusCode}] ${response.requestOptions.uri}',
          );
          handler.next(response);
        },
        onError: (error, handler) {
          AppLogger.error(
            'API Error',
            error.message,
            error.stackTrace,
          );
          handler.next(error);
        },
      ),
    );
  }

  Dio get dio => _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.get<T>(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
  }) async {
    try {
      return await _dio.put<T>(path, data: data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  AppException _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return AppException.apiFailure('Request timeout', error);
      case DioExceptionType.connectionError:
        return AppException.noInternet();
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        return AppException.apiFailure(
          'Server error ($statusCode)',
          error,
        );
      case DioExceptionType.cancel:
        return AppException.apiFailure('Request cancelled', error);
      default:
        return AppException.apiFailure(
          error.message ?? 'Unknown network error',
          error,
        );
    }
  }
}
