class HealthResponse {
  const HealthResponse({
    required this.status,
    required this.service,
    required this.timestamp,
  });

  factory HealthResponse.fromJson(Map<String, dynamic> json) {
    return HealthResponse(
      status: json['status'] as String,
      service: json['service'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  final String status;
  final String service;
  final DateTime timestamp;

  bool get isUp => status == 'UP';
}
