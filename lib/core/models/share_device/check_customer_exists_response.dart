class CheckCustomerExistsResponse {
  final bool success;
  final String error;
  final String reasonCode;
  final bool exists;
  final String customerId;
  final String customerName;
  final String customerMobileNo;
  final String customerImage;

  CheckCustomerExistsResponse({
    required this.success,
    required this.error,
    required this.reasonCode,
    required this.exists,
    required this.customerId,
    required this.customerName,
    required this.customerMobileNo,
    required this.customerImage,
  });

  factory CheckCustomerExistsResponse.fromJson(Map<String, dynamic> json) {
    return CheckCustomerExistsResponse(
      success: json['success'] ?? false,
      error: json['error'] ?? '',
      reasonCode: json['reasonCode'] ?? '',
      exists: json['exists'] ?? false,
      customerId: json['customerId'] ?? '',
      customerName: json['customerName'] ?? '',
      customerMobileNo: json['customerMobileNo'] ?? '',
      customerImage: json['customerImage'] ?? '',
    );
  }
}
