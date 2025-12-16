class DeviceUnit {
  final String id;
  final String unitName;
  final String status;
  final String productImage;
  final String createdAt;
  final String updatedAt;

  DeviceUnit({
    required this.id,
    required this.unitName,
    required this.status,
    required this.productImage,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DeviceUnit.fromJson(Map<String, dynamic> json) {
    return DeviceUnit(
      id: json['id'] ?? '',
      unitName: json['unitName'] ?? '',
      status: json['status'] ?? '',
      productImage: json['productImage'] ?? '',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'unitName': unitName,
      'status': status,
      'productImage': productImage,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}

class GetCustomerUnitsRequest {
  final int limit;
  final int offset;
  final Map<String, dynamic> sort;

  GetCustomerUnitsRequest({
    this.limit = 10,
    this.offset = 0,
    Map<String, dynamic>? sort,
  }) : sort = sort ?? {
          'orderBy': 'updatedAt',
          'order': 'asc',
        };

  Map<String, dynamic> toJson() {
    return {
      'limit': limit,
      'offset': offset,
      'sort': sort,
    };
  }
}

class GetCustomerUnitsResponse {
  final bool success;
  final String error;
  final String reasonCode;
  final List<DeviceUnit> units;

  GetCustomerUnitsResponse({
    required this.success,
    required this.error,
    required this.reasonCode,
    required this.units,
  });

  factory GetCustomerUnitsResponse.fromJson(Map<String, dynamic> json) {
    return GetCustomerUnitsResponse(
      success: json['success'] ?? false,
      error: json['error'] ?? '',
      reasonCode: json['reasonCode'] ?? '',
      units: (json['units'] as List<dynamic>?)
              ?.map((unit) => DeviceUnit.fromJson(unit as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'error': error,
      'reasonCode': reasonCode,
      'units': units.map((unit) => unit.toJson()).toList(),
    };
  }
}

class GetCustomerSharedUnitsRequest {
  final int limit;
  final int offset;
  final Map<String, dynamic> sort;

  GetCustomerSharedUnitsRequest({
    this.limit = 10,
    this.offset = 0,
    Map<String, dynamic>? sort,
  }) : sort = sort ?? {
          'orderBy': 'updatedAt',
          'order': 'asc',
        };

  Map<String, dynamic> toJson() {
    return {
      'limit': limit,
      'offset': offset,
      'sort': sort,
    };
  }
}

class GetCustomerSharedUnitsResponse {
  final bool success;
  final String error;
  final String reasonCode;
  final List<DeviceUnit> units;

  GetCustomerSharedUnitsResponse({
    required this.success,
    required this.error,
    required this.reasonCode,
    required this.units,
  });

  factory GetCustomerSharedUnitsResponse.fromJson(Map<String, dynamic> json) {
    return GetCustomerSharedUnitsResponse(
      success: json['success'] ?? false,
      error: json['error'] ?? '',
      reasonCode: json['reasonCode'] ?? '',
      units: (json['units'] as List<dynamic>?)
              ?.map((unit) => DeviceUnit.fromJson(unit as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'error': error,
      'reasonCode': reasonCode,
      'units': units.map((unit) => unit.toJson()).toList(),
    };
  }
}

