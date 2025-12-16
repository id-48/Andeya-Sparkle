class UnitDetails {
  final bool success;
  final String error;
  final String reasonCode;
  final String unitSerialNo;
  final String nodeId;
  final String unitName;
  final String deviceAddress;
  final String registeredAt;
  final String status;
  final String lastServiceAt;
  final String productModelName;
  final String productImage;
  final DataDefinitions dataDefinitions;
  final String createdAt;
  final String updatedAt;

  UnitDetails({
    required this.success,
    required this.error,
    required this.reasonCode,
    required this.unitSerialNo,
    required this.unitName,
    required this.nodeId,
    required this.deviceAddress,
    required this.registeredAt,
    required this.status,
    required this.lastServiceAt,
    required this.productModelName,
    required this.productImage,
    required this.dataDefinitions,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UnitDetails.fromJson(Map<String, dynamic> json) {
    return UnitDetails(
      success: json['success'] ?? false,
      error: json['error'] ?? '',
      reasonCode: json['reasonCode'] ?? '',
      unitSerialNo: json['unitSerialNo'] ?? '',
      unitName: json['unitName'] ?? '',
      nodeId: json['nodeId'] ?? '',
      deviceAddress: json['deviceAddress'] ?? '',
      registeredAt: json['registeredAt'] ?? '',
      status: json['status'] ?? '',
      lastServiceAt: json['lastServiceAt'] ?? '',
      productModelName: json['productModelName'] ?? '',
      productImage: json['productImage'] ?? '',
      dataDefinitions: DataDefinitions.fromJson(json['dataDefinitions'] ?? {}),
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'error': error,
      'reasonCode': reasonCode,
      'unitSerialNo': unitSerialNo,
      'unitName': unitName,
      'nodeId': nodeId,
      'deviceAddress': deviceAddress,
      'registeredAt': registeredAt,
      'status': status,
      'lastServiceAt': lastServiceAt,
      'productModelName': productModelName,
      'productImage': productImage,
      'dataDefinitions': dataDefinitions.toJson(),
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}

class DataDefinitions {
  final ReadableParams readableparams;
  final Map<String, dynamic> writableparams;
  final FilterAttributes filterAttributes;

  DataDefinitions({
    required this.readableparams,
    required this.writableparams,
    required this.filterAttributes,
  });

  factory DataDefinitions.fromJson(Map<String, dynamic> json) {
    return DataDefinitions(
      readableparams: ReadableParams.fromJson(json['readableparams'] ?? {}),
      writableparams: json['writableparams'] ?? {},
      filterAttributes: FilterAttributes.fromJson(json['filterAttributes'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'readableparams': readableparams.toJson(),
      'writableparams': writableparams,
      'filterAttributes': filterAttributes.toJson(),
    };
  }
}

class ReadableParams {
  final TdsParam? tds;
  final WaterConsumptionParam? waterConsumption;

  ReadableParams({
    this.tds,
    this.waterConsumption,
  });

  factory ReadableParams.fromJson(Map<String, dynamic> json) {
    return ReadableParams(
      tds: json['tds1'] != null ? TdsParam.fromJson(json['tds1']) : null,
      waterConsumption: json['WaterCons'] != null
          ? WaterConsumptionParam.fromJson(json['WaterCons'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (tds != null) 'tds1': tds!.toJson(),
      if (waterConsumption != null) 'WaterCons': waterConsumption!.toJson(),
    };
  }
}

class TdsParam {
  final Display display;
  final String type;
  final String unit;
  final Map<String, dynamic> constraints;

  TdsParam({
    required this.display,
    required this.type,
    required this.unit,
    required this.constraints,
  });

  factory TdsParam.fromJson(Map<String, dynamic> json) {
    return TdsParam(
      display: Display.fromJson(json['display'] ?? {}),
      type: json['type'] ?? '',
      unit: json['unit'] ?? '',
      constraints: json['constraints'] ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'display': display.toJson(),
      'type': type,
      'unit': unit,
      'constraints': constraints,
    };
  }
}

class WaterConsumptionParam {
  final Display display;
  final String type;
  final String unit;
  final Map<String, dynamic> constraints;

  WaterConsumptionParam({
    required this.display,
    required this.type,
    required this.unit,
    required this.constraints,
  });

  factory WaterConsumptionParam.fromJson(Map<String, dynamic> json) {
    return WaterConsumptionParam(
      display: Display.fromJson(json['display'] ?? {}),
      type: json['type'] ?? '',
      unit: json['unit'] ?? '',
      constraints: json['constraints'] ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'display': display.toJson(),
      'type': type,
      'unit': unit,
      'constraints': constraints,
    };
  }
}

class Display {
  final String name;
  final String description;
  final int decimals;

  Display({
    required this.name,
    required this.description,
    required this.decimals,
  });

  factory Display.fromJson(Map<String, dynamic> json) {
    return Display(
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      decimals: json['decimals'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'decimals': decimals,
    };
  }
}

class FilterAttributes {
  final FilterGroup1? filterGroup1;

  FilterAttributes({
    this.filterGroup1,
  });

  factory FilterAttributes.fromJson(Map<String, dynamic> json) {
    return FilterAttributes(
      filterGroup1: json['filterGroup1'] != null 
          ? FilterGroup1.fromJson(json['filterGroup1']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (filterGroup1 != null) 'filterGroup1': filterGroup1!.toJson(),
    };
  }
}

class FilterGroup1 {
  final GroupDefinition groupDefinition;

  FilterGroup1({
    required this.groupDefinition,
  });

  factory FilterGroup1.fromJson(Map<String, dynamic> json) {
    return FilterGroup1(
      groupDefinition: GroupDefinition.fromJson(json['groupDefinition'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'groupDefinition': groupDefinition.toJson(),
    };
  }
}

class GroupDefinition {
  final Map<String, FilterItem> filters;

  GroupDefinition({
    required this.filters,
  });

  factory GroupDefinition.fromJson(Map<String, dynamic> json) {
    final filters = <String, FilterItem>{};
    json.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        filters[key] = FilterItem.fromJson(value);
      }
    });
    return GroupDefinition(filters: filters);
  }

  Map<String, dynamic> toJson() {
    final result = <String, dynamic>{};
    filters.forEach((key, value) {
      result[key] = value.toJson();
    });
    return result;
  }
}

class FilterItem {
  final String displayName;
  final String displayimage;
  final String type;
  final String description;

  FilterItem({
    required this.displayName,
    required this.displayimage,
    required this.type,
    required this.description,
  });

  factory FilterItem.fromJson(Map<String, dynamic> json) {
    return FilterItem(
      displayName: json['displayName'] ?? '',
      displayimage: json['displayimage'] ?? '',
      type: json['type'] ?? '',
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'displayName': displayName,
      'displayimage': displayimage,
      'type': type,
      'description': description,
    };
  }
}

class GetUnitDetailsRequest {
  final String unitId;

  GetUnitDetailsRequest({
    required this.unitId,
  });

  Map<String, dynamic> toJson() {
    return {
      'unitId': unitId,
    };
  }
}






