class ComplaintModel {
  final String id;
  final String productName;
  final String status;
  final String problem;
  final String serviceType;
  final String date;
  final bool isActive;

  ComplaintModel({
    required this.id,
    required this.productName,
    required this.status,
    required this.problem,
    required this.serviceType,
    required this.date,
    this.isActive = true,
  });

  factory ComplaintModel.fromJson(Map<String, dynamic> json) {
    return ComplaintModel(
      id: json['id'] ?? '',
      productName: json['productName'] ?? '',
      status: json['status'] ?? '',
      problem: json['problem'] ?? '',
      serviceType: json['serviceType'] ?? '',
      date: json['date'] ?? '',
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productName': productName,
      'status': status,
      'problem': problem,
      'serviceType': serviceType,
      'date': date,
      'isActive': isActive,
    };
  }
}
