class ShareUnitResponse {
  final bool success;
  final String error;
  final String reasonCode;

  ShareUnitResponse({
    required this.success,
    required this.error,
    required this.reasonCode,
  });

  factory ShareUnitResponse.fromJson(Map<String, dynamic> json) {
    return ShareUnitResponse(
      success: json['success'] ?? false,
      error: json['error'] ?? '',
      reasonCode: json['reasonCode'] ?? '',
    );
  }
}
