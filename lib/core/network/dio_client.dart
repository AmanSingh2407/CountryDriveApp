import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/config/app_constants.dart';
import '../../core/config/env_config.dart';
import '../../core/network/api_exceptions.dart';
import '../../core/network/auth_interceptor.dart';
import '../../core/network/retry_interceptor.dart';
import '../../core/storage/secure_storage_service.dart';

class DioClient {
  final Dio dio;

  DioClient({
    required SecureStorageService secureStorage,
    Future<void> Function()? onSessionExpired,
    String? baseUrl,
  }) : dio = Dio(
          BaseOptions(
            baseUrl: baseUrl ?? EnvConfig.apiBaseUrl,
            connectTimeout: AppConstants.connectTimeout,
            receiveTimeout: AppConstants.receiveTimeout,
            sendTimeout: AppConstants.sendTimeout,
            contentType: 'application/json',
          ),
        ) {
    dio.interceptors.addAll([
      AuthInterceptor(secureStorage, onSessionExpired: onSessionExpired),
      RetryInterceptor(dio: dio),
    ]);
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) =>
      dio.get<T>(path, queryParameters: queryParameters, options: options);

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) =>
      dio.post<T>(path, data: data, queryParameters: queryParameters, options: options);

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) =>
      dio.put<T>(path, data: data, queryParameters: queryParameters, options: options);

  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) =>
      dio.patch<T>(path, data: data, queryParameters: queryParameters, options: options);

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) =>
      dio.delete<T>(path, data: data, queryParameters: queryParameters, options: options);

  /// Parses error responses into standard strongly-typed ApiExceptions
  ApiException parseError(dynamic error) {
    if (error is DioException) {
      final statusCode = error.response?.statusCode;
      final responseData = error.response?.data;

      String message = 'An unexpected error occurred.';
      String? errorCode;
      Map<String, dynamic>? errors;

      if (responseData is Map<String, dynamic>) {
        message = responseData['message']?.toString() ??
            responseData['error']?['message']?.toString() ??
            responseData['msg']?.toString() ??
            message;
        errorCode = responseData['error']?['code']?.toString() ??
            responseData['errorCode']?.toString();
        if (responseData['errors'] is Map<String, dynamic>) {
          errors = responseData['errors'] as Map<String, dynamic>;
        }
      } else if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout) {
        return NetworkException();
      }

      if (statusCode == 401) {
        return UnauthorizedException(message: message);
      } else if (statusCode == 403) {
        return ForbiddenException(message: message);
      } else if (statusCode == 422) {
        return ValidationException(message: message, errors: errors);
      }

      return ApiException(
        message: message,
        statusCode: statusCode,
        errorCode: errorCode,
        errors: errors,
      );
    }

    if (error is ApiException) {
      return error;
    }

    return ApiException(message: error.toString());
  }
}

final dioClientProvider = Provider<DioClient>((ref) {
  final storage = ref.watch(secureStorageProvider);
  return DioClient(secureStorage: storage);
});
