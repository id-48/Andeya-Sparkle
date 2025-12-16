import 'dart:convert';

VerifyDeleteCustomerOtpRequest verifyDeleteCustomerOtpRequestFromJson(String str) => VerifyDeleteCustomerOtpRequest.fromJson(json.decode(str));

String verifyDeleteCustomerOtpRequestToJson(VerifyDeleteCustomerOtpRequest data) => json.encode(data.toJson());

class VerifyDeleteCustomerOtpRequest {
  String otp;

  VerifyDeleteCustomerOtpRequest({
    required this.otp,
  });

  factory VerifyDeleteCustomerOtpRequest.fromJson(Map<String, dynamic> json) => VerifyDeleteCustomerOtpRequest(
    otp: json["otp"],
  );

  Map<String, dynamic> toJson() => {
    "otp": otp,
  };
}
