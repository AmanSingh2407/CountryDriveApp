import 'package:dio/dio.dart';

/// Retries idempotent GET requests on network glitches / timeouts (up to maxRetries).
class RetryInterceptor extends Interceptor {
  final Dio dio;
  final int maxRetries;

  RetryInterceptor({required this.dio, this.maxRetries = 2});

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final requestOptions = err.requestOptions;

    // Only retry idempotent GET requests on connection error or timeout
    final isGet = requestOptions.method.toUpperCase() == 'GET';
    final isRetryableError = err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError;

    int retryCount = requestOptions.extra['retry_count'] as int? ?? 0;

    if (isGet && isRetryableError && retryCount < maxRetries) {
      retryCount++;
      requestOptions.extra['retry_count'] = retryCount;

      try {
        await Future.delayed(Duration(milliseconds: 500 * retryCount));
        final response = await dio.fetch(requestOptions);
        return handler.resolve(response);
      } catch (e) {
        if (e is DioException) {
          return handler.next(e);
        }
      }
    }

    return handler.next(err);
  }
}
