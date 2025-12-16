class ShareUnitRequest {
  final String customerId;
  final String unitId;

  ShareUnitRequest({
    required this.customerId,
    required this.unitId,
  });

  Map<String, dynamic> toJson() {
    return {
      'customerId': customerId,
      'unitId': unitId,
    };
  }

  factory ShareUnitRequest.fromJson(Map<String, dynamic> json) {
    return ShareUnitRequest(
      customerId: json['customerId'] ?? '',
      unitId: json['unitId'] ?? '',
    );
  }
}
