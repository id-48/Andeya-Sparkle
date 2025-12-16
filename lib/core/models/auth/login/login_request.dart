class LoginRequest {
  final String? mobileNo;
  final String? email;
  final String reCaptchaToken;
  final String platform;

  const LoginRequest({
    this.mobileNo,
    this.email,
    required this.reCaptchaToken,
    required this.platform,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'reCaptchaToken': reCaptchaToken,
      'platform': platform,
    };
    if (mobileNo != null && mobileNo!.isNotEmpty) {
      data['mobileNo'] = mobileNo;
    }
    if (email != null && email!.isNotEmpty) {
      data['email'] = email;
    }
    return data;
  }

  @override
  String toString() {
    return 'LoginRequest{mobileNo: $mobileNo, email: $email, platform: $platform}';
  }
}