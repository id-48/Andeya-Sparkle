class CheckCustomerExistsRequest {
  final String mobileNo;

  CheckCustomerExistsRequest({
    required this.mobileNo,
  });

  Map<String, dynamic> toJson() {
    return {
      'mobileNo': mobileNo,
    };
  }

  factory CheckCustomerExistsRequest.fromJson(Map<String, dynamic> json) {
    return CheckCustomerExistsRequest(
      mobileNo: json['mobileNo'] ?? '',
    );
  }
}
