class RefreshTokenRequest {
  final String firebaseToken;

  RefreshTokenRequest({
    required this.firebaseToken,
  });

  Map<String, dynamic> toJson() {
    return {
      'firebaseToken': firebaseToken,
    };
  }

  factory RefreshTokenRequest.fromJson(Map<String, dynamic> json) {
    return RefreshTokenRequest(
      firebaseToken: json['firebaseToken'] ?? '',
    );
  }
}
