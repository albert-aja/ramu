class ApiError {
  const ApiError({
    required this.code,
    required this.message,
    this.details,
  });

  factory ApiError.fromJson(Map<String, dynamic> json) {
    return ApiError(
      code: json['code'] as String,
      message: json['message'] as String,
      details: json['details'] as Map<String, dynamic>?,
    );
  }

  final String code;
  final String message;
  final Map<String, dynamic>? details;
}

class ApiResponse<T> {
  const ApiResponse({
    required this.success,
    required this.timestamp,
    this.data,
    this.error,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? raw)? fromJsonData,
  ) {
    final rawData = json['data'];
    return ApiResponse<T>(
      success: json['success'] as bool,
      data: rawData != null && fromJsonData != null ? fromJsonData(rawData) : null,
      error: json['error'] != null
          ? ApiError.fromJson(json['error'] as Map<String, dynamic>)
          : null,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  final bool success;
  final T? data;
  final ApiError? error;
  final DateTime timestamp;
}
