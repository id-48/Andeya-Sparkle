/// Model for TDS data request
class TdsDataRequest {
  final String variable;
  final List<String> nodes;
  final int? from;
  final int? to;
  final int? limit;
  final String? order;

  TdsDataRequest({
    required this.variable,
    required this.nodes,
    this.from,
    this.to,
    this.limit,
    this.order,
  });

  Map<String, dynamic> toJson() {
    return {
      'variable': variable,
      'nodes': nodes,
      if (from != null) 'from': from,
      if (to != null) 'to': to,
      if (limit != null) 'limit': limit,
      if (order != null) 'order': order,
    };
  }
}

/// Model for TDS data response
class TdsDataResponse {
  final bool success;
  final String error;
  final int errorcode;
  final String variable;
  final int count;
  final Map<String, List<TdsDataPoint>> data;

  TdsDataResponse({
    required this.success,
    required this.error,
    required this.errorcode,
    required this.variable,
    required this.count,
    required this.data,
  });

  factory TdsDataResponse.fromJson(Map<String, dynamic> json) {
    final dataMap = <String, List<TdsDataPoint>>{};
    
    if (json['data'] != null && json['data'] is Map) {
      final Map<String, dynamic> rawData = json['data'];
      rawData.forEach((nodeId, dataPoints) {
        if (dataPoints is List) {
          dataMap[nodeId] = dataPoints
              .map((point) => TdsDataPoint.fromJson(point))
              .toList();
        }
      });
    }

    return TdsDataResponse(
      success: json['success'] ?? false,
      error: json['error'] ?? '',
      errorcode: json['errorcode'] ?? 0,
      variable: json['variable'] ?? '',
      count: json['count'] ?? 0,
      data: dataMap,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'error': error,
      'errorcode': errorcode,
      'variable': variable,
      'count': count,
      'data': data.map((key, value) => MapEntry(
            key,
            value.map((point) => point.toJson()).toList(),
          )),
    };
  }
}

/// Model for individual TDS data point
class TdsDataPoint {
  final int timestamp;
  final dynamic value; // Can be different types based on the data

  TdsDataPoint({
    required this.timestamp,
    required this.value,
  });

  factory TdsDataPoint.fromJson(Map<String, dynamic> json) {
    return TdsDataPoint(
      timestamp: json['timestamp'] ?? 0,
      value: json['value'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp,
      'value': value,
    };
  }
}

