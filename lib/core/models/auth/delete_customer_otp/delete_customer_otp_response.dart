import 'dart:convert';

DeleteCustomerOtpResponse deleteCustomerOtpResponseFromJson(String str) => DeleteCustomerOtpResponse.fromJson(json.decode(str));

String deleteCustomerOtpResponseToJson(DeleteCustomerOtpResponse data) => json.encode(data.toJson());

class DeleteCustomerOtpResponse {
  bool success;
  String error;
  String reasonCode;

  DeleteCustomerOtpResponse({
    required this.success,
    required this.error,
    required this.reasonCode,
  });

  factory DeleteCustomerOtpResponse.fromJson(Map<String, dynamic> json) => DeleteCustomerOtpResponse(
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
