import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../utils/logger.dart';
import '../utils/preference_utils.dart';
import '../../routes/app_pages.dart';

class AnedyaService {
  static const String _baseUrl = 'https://api.ap-in-1.anedya.io/';
  final Dio _dio = Dio(BaseOptions(
    baseUrl: _baseUrl,
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 20),
    headers: {"Content-Type": "application/json"},
    validateStatus: (status) => true,
  ));

  String _hashString(String s) {
    var bytes = utf8.encode(s);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  static String hashString(String s) {
    var bytes = utf8.encode(s);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  static String hashBytes(Uint8List bytes) {
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  static Uint8List timestampToBytes(int timestamp) {
    var byteData = ByteData(8);
    byteData.setUint64(0, timestamp, Endian.big);
    return byteData.buffer.asUint8List();
  }

  static Uint8List hexStringToBytes(String hexString) {
    var result = <int>[];
    for (int i = 0; i < hexString.length; i += 2) {
      String hex = hexString.substring(i, i + 2);
      result.add(int.parse(hex, radix: 16));
    }
    return Uint8List.fromList(result);
  }

  static Uint8List combineBytes(List<Uint8List> byteArrays) {
    var totalLength = byteArrays.fold<int>(0, (sum, bytes) => sum + bytes.length);
    var result = Uint8List(totalLength);
    var offset = 0;

    for (var bytes in byteArrays) {
      result.setRange(offset, offset + bytes.length, bytes);
      offset += bytes.length;
    }

    return result;
  }

  String _generateSignature({
    required String requestBody,
    required int timestamp,
    required String signatureVersion,
    required String tokenSecret,
  }) {
    try {

      String bodyHash = _hashString(requestBody);
      print("tokenSecret:: 72 $tokenSecret");
      print("tokenSecret:: 73 $signatureVersion");

      Uint8List bodyHashBytes = hexStringToBytes(bodyHash);
      Uint8List timestampBytes = timestampToBytes(timestamp);
      Uint8List signatureVersionBytes = Uint8List.fromList(utf8.encode(signatureVersion));
      Uint8List tokenSecretBytes = Uint8List.fromList(utf8.encode(tokenSecret));

      Uint8List combinedBytes = combineBytes([bodyHashBytes, timestampBytes, signatureVersionBytes, tokenSecretBytes]);

      String finalHash = hashBytes(combinedBytes);

      return finalHash;
    } catch (e) {
      rethrow;
    }
  }

  void _redirectToLoginIfUnauthorized(int? statusCode) {
    if (statusCode == 401) {
      try {
        Get.offAllNamed(AppPages.login);
      } catch (_) {}
    }
  }

  Future<Map<String, dynamic>> getTdsData({
    required String variable,
    required List<String> nodes,
    int? limit,
    String? order,
  }) async {
    try {

      final tokenId = PreferenceUtils.getString('variableTokenId') ?? '';
      final tokenSecret = PreferenceUtils.getString('variableToken') ?? '';
      if (tokenId.isEmpty || tokenSecret.isEmpty) {
        throw Exception('Variable token credentials not found');
      }
      print("toeknId:103  tokenId ${tokenId.toString()}");
      print("tokenSecret:104  tokenSecret ${tokenSecret.toString()}");
      final now = DateTime.now().toUtc();
      final to = now.millisecondsSinceEpoch ~/ 1000;
      final from = to - (520 * 60 * 60);

      final requestBody = {
        'variable': variable,
        'nodes': nodes,
        'from': from,
        'to': to,
        if (limit != null) 'limit': limit,
        if (order != null) 'order': order,
      };

      final requestBodyJson = json.encode(requestBody);

      final timestamp = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;

      final signature = _generateSignature(
        requestBody: requestBodyJson,
        timestamp: timestamp,
        signatureVersion: 'v1',
        tokenSecret: tokenSecret,
      );

      final headers = {
        'Authorization': 'ANEDYASIGV1',
        'x-anedya-SignatureVersion': 'v1',
        'x-anedya-timestamp': timestamp.toString(),
        'x-anedya-TokenId': tokenId,
        'x-anedya-Signature': signature,
        'Content-Type': 'application/json',
      };

      final response = await _dio.post(
        'v1/data/getData',
        data: requestBody,
        options: Options(
          headers: headers,
          responseType: ResponseType.json,
        ),
      );

      Map<String, dynamic> responseData;
      if (response.data is String) {
        responseData = json.decode(response.data);
      } else if (response.data is Map) {
        responseData = Map<String, dynamic>.from(response.data);
      } else {
        responseData = {};
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        return responseData;
      } else {
        _redirectToLoginIfUnauthorized(response.statusCode);
        throw Exception('Failed to get TDS data: ${response.statusCode}');
      }
    } catch (e) {
      if (e is DioException) {
        _redirectToLoginIfUnauthorized(e.response?.statusCode);
      }
      rethrow;
    }
  }

  /// Fetch latest water consumption data from Anedya API
  Future<Map<String, dynamic>> getWaterConsumptionData({
    required String variable,
    required List<String> nodes,
  }) async {
    try {
      print('\n🔵 ========== FETCHING WATER CONSUMPTION DATA START ==========');
      print('📍 Variable: $variable');
      print('📍 Nodes: $nodes');

      final tokenId = PreferenceUtils.getString('variableTokenId') ?? '';
      final tokenSecret = PreferenceUtils.getString('variableToken') ?? '';
      
      print('📍 Token ID: $tokenId');
      print('📍 Token Secret length: ${tokenSecret.length}');
      
      if (tokenId.isEmpty || tokenSecret.isEmpty) {
        throw Exception('Variable token credentials not found');
      }

      final requestBody = {
        'nodes': nodes,
        'variable': variable,
      };

      print('📤 Request Body: ${json.encode(requestBody)}');

      final requestBodyJson = json.encode(requestBody);

      final timestamp = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
      print('🕐 Timestamp: $timestamp');

      final signature = _generateSignature(
        requestBody: requestBodyJson,
        timestamp: timestamp,
        signatureVersion: 'v1',
        tokenSecret: tokenSecret,
      );

      print('🔐 Signature: $signature');

      final headers = {
        'Authorization': 'ANEDYASIGV1',
        'x-anedya-SignatureVersion': 'v1',
        'x-anedya-timestamp': timestamp.toString(),
        'x-anedya-TokenId': tokenId,
        'x-anedya-Signature': signature,
        'Content-Type': 'application/json',
      };

      print('📋 Request Headers: $headers');
      print('🌐 API Endpoint: ${_baseUrl}v1/data/latest');

      final response = await _dio.post(
        'v1/data/latest',
        data: requestBody,
        options: Options(
          headers: headers,
          responseType: ResponseType.json,
        ),
      );

      print('\n📥 Response Status Code: ${response.statusCode}');
      print('📥 Response Headers: ${response.headers}');

      Map<String, dynamic> responseData;
      if (response.data is String) {
        responseData = json.decode(response.data);
      } else if (response.data is Map) {
        responseData = Map<String, dynamic>.from(response.data);
      } else {
        responseData = {};
      }

      print('\n✅ ========== WATER CONSUMPTION DATA RESPONSE ==========');
      print(json.encode(responseData));
      print('=======================================================\n');

      Logger.d('Water Consumption API Response: ${json.encode(responseData)}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return responseData;
      } else {
        _redirectToLoginIfUnauthorized(response.statusCode);
        print('❌ Failed with status code: ${response.statusCode}');
        print('❌ Response: ${json.encode(responseData)}');
        throw Exception('Failed to get water consumption data: ${response.statusCode}');
      }
    } catch (e, st) {
      if (e is DioException) {
        _redirectToLoginIfUnauthorized(e.response?.statusCode);
      }
      print('\n❌ ========== ERROR FETCHING WATER CONSUMPTION DATA ==========');
      print('Error: $e');
      print('StackTrace: $st');
      print('==============================================================\n');
      Logger.e('Error fetching water consumption data', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Get filter indicator level from Anedya API
  Future<Map<String, dynamic>> getFilterIndicatorLevel({
    required String nodeId,
    required String filterKey,
  }) async {
    try {
      print('\n🔧 ========== GET FILTER INDICATOR LEVEL API CALL ==========');
      print('Node ID: $nodeId');
      print('Filter Key: $filterKey');

      final tokenId = PreferenceUtils.getString('variableTokenId') ?? '';
      final tokenSecret = PreferenceUtils.getString('variableToken') ?? '';
      
      print('📍 Token ID: $tokenId');
      print('📍 Token Secret length: ${tokenSecret.length}');
      
      if (tokenId.isEmpty || tokenSecret.isEmpty) {
        throw Exception('Variable token credentials not found');
      }

      final requestBody = {
        "namespace": {
          "scope": "node",
          "id": nodeId,
        },
        "key": filterKey,
      };

      print('📤 Request Body: ${json.encode(requestBody)}');

      final requestBodyJson = json.encode(requestBody);

      final timestamp = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
      print('🕐 Timestamp: $timestamp');

      final signature = _generateSignature(
        requestBody: requestBodyJson,
        timestamp: timestamp,
        signatureVersion: 'v1',
        tokenSecret: tokenSecret,
      );

      print('🔐 Signature: $signature');

      final headers = {
        'Authorization': 'ANEDYASIGV1',
        'x-anedya-SignatureVersion': 'v1',
        'x-anedya-timestamp': timestamp.toString(),
        'x-anedya-TokenId': tokenId,
        'x-anedya-Signature': signature,
        'Content-Type': 'application/json',
      };

      print('📋 Request Headers: $headers');
      print('🌐 API Endpoint: ${_baseUrl}v1/valuestore/getValue');

      final response = await _dio.post(
        'v1/valuestore/getValue',
        data: requestBody,
        options: Options(
          headers: headers,
          responseType: ResponseType.json,
        ),
      );

      print('\n📥 Response Status Code: ${response.statusCode}');
      print('📥 Response Headers: ${response.headers}');

      Map<String, dynamic> responseData;
      if (response.data is String) {
        responseData = json.decode(response.data);
      } else if (response.data is Map) {
        responseData = Map<String, dynamic>.from(response.data);
      } else {
        responseData = {};
      }

      print('\n✅ ========== FILTER INDICATOR LEVEL RESPONSE ==========');
      print(json.encode(responseData));
      print('=======================================================\n');

      Logger.d('Filter Indicator Level API Response: ${json.encode(responseData)}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return responseData;
      } else {
        _redirectToLoginIfUnauthorized(response.statusCode);
        print('❌ Failed with status code: ${response.statusCode}');
        print('❌ Response: ${json.encode(responseData)}');
        throw Exception('Failed to get filter indicator level: ${response.statusCode}');
      }
    } catch (e, st) {
      if (e is DioException) {
        _redirectToLoginIfUnauthorized(e.response?.statusCode);
      }
      print('\n❌ ========== ERROR FETCHING FILTER INDICATOR LEVEL ==========');
      print('Error: $e');
      print('StackTrace: $st');
      print('==============================================================\n');
      Logger.e('Error fetching filter indicator level', error: e, stackTrace: st);
      rethrow;
    }
  }
}

