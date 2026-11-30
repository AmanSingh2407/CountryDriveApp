class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? errorCode;
  final Map<String, dynamic>? errors;

  ApiException({
    required this.message,
    this.statusCode,
    this.errorCode,
    this.errors,
  });

  @override
  String toString() => message;
}

class UnauthorizedException extends ApiException {
  UnauthorizedException({
    super.message = 'Session expired. Please log in again.',
  }) : super(statusCode: 401, errorCode: 'UNAUTHORIZED');
}

class ForbiddenException extends ApiException {
  ForbiddenException({
    required super.message,
  }) : super(statusCode: 403, errorCode: 'FORBIDDEN');
}

class ValidationException extends ApiException {
  ValidationException({
    required super.message,
    super.errors,
  }) : super(
          statusCode: 422,
          errorCode: 'VALIDATION_ERROR',
        );
}

class NetworkException extends ApiException {
  NetworkException({
    super.message = 'Unable to connect to CountryDrive. Please check your internet connection.',
  }) : super(statusCode: null, errorCode: 'NETWORK_ERROR');
}
