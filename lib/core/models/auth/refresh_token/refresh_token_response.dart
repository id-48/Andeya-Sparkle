class RefreshTokenResponse {
  final bool success;
  final String error;
  final String reasonCode;
  final String token;

  RefreshTokenResponse({
    required this.success,
    required this.error,
    required this.reasonCode,
    required this.token,
  });

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'error': error,
      'reasonCode': reasonCode,
      'token': token,
    };
  }

  factory RefreshTokenResponse.fromJson(Map<String, dynamic> json) {
    return RefreshTokenResponse(
      success: json['success'] ?? false,
      error: json['error'] ?? '',
      reasonCode: json['reasonCode'] ?? '',
      token: json['token'] ?? '',
    );
  }
}
