import 'dart:convert';

DeleteCustomerResponse deleteCustomerResponseFromJson(String str) => DeleteCustomerResponse.fromJson(json.decode(str));

String deleteCustomerResponseToJson(DeleteCustomerResponse data) => json.encode(data.toJson());

class DeleteCustomerResponse {
  bool success;
  String error;
  String reasonCode;

  DeleteCustomerResponse({
    required this.success,
    required this.error,
    required this.reasonCode,
  });

  factory DeleteCustomerResponse.fromJson(Map<String, dynamic> json) => DeleteCustomerResponse(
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
