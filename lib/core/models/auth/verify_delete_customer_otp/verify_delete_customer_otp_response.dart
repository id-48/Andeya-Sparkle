import 'dart:convert';

VerifyDeleteCustomerOtpResponse verifyDeleteCustomerOtpResponseFromJson(String str) => VerifyDeleteCustomerOtpResponse.fromJson(json.decode(str));

String verifyDeleteCustomerOtpResponseToJson(VerifyDeleteCustomerOtpResponse data) => json.encode(data.toJson());

class VerifyDeleteCustomerOtpResponse {
  bool success;
  String error;
  String reasonCode;

  VerifyDeleteCustomerOtpResponse({
    required this.success,
    required this.error,
    required this.reasonCode,
  });

  factory VerifyDeleteCustomerOtpResponse.fromJson(Map<String, dynamic> json) => VerifyDeleteCustomerOtpResponse(
    success: json["success"],
    error: json["error"],
    reasonCode: json["reasonCode"],
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "error": error,
    "reasonCode": reasonCode,
  };
}
