class ApiResponse<T> {
  final bool success;
  final String? message;
  final T? data;
  final String? errorCode;
  final Map<String, dynamic>? errors;

  ApiResponse({
    required this.success,
    this.message,
    this.data,
    this.errorCode,
    this.errors,
  });

  /// Defensively unpack responses whether data is top-level, in `data`, `data.items`, etc.
  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic data)? fromJsonT,
  ) {
    final success = json['success'] as bool? ??
        (json['status'] == 'success' || json['status'] == 200 || !json.containsKey('error'));
    final message = json['message'] as String? ?? json['msg'] as String?;

    dynamic rawData = json['data'];
    if (rawData == null && json['items'] != null) {
      rawData = json['items'];
    } else if (rawData == null && json['plans'] != null) {
      rawData = json['plans'];
    } else if (rawData == null && !json.containsKey('error')) {
      rawData = json;
    }

    T? parsedData;
    if (rawData != null && fromJsonT != null) {
      try {
        parsedData = fromJsonT(rawData);
      } catch (_) {
        parsedData = null;
      }
    } else if (rawData is T) {
      parsedData = rawData;
    }

    return ApiResponse<T>(
      success: success,
      message: message,
      data: parsedData,
      errorCode: json['error']?['code']?.toString() ?? json['errorCode']?.toString(),
      errors: json['errors'] is Map<String, dynamic> ? json['errors'] as Map<String, dynamic> : null,
    );
  }
}
