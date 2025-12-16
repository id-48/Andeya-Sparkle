import 'package:dio/dio.dart';
import '../models/share_device/check_customer_exists_request.dart';
import '../models/share_device/check_customer_exists_response.dart';
import '../models/share_device/share_unit_request.dart';
import '../models/share_device/share_unit_response.dart';
import '../constants/api_endpoints.dart';
import '../utils/logger.dart';
import 'api_client.dart';
import 'token_storage_service.dart';

class ShareDeviceService {
  static final ShareDeviceService _instance = ShareDeviceService._internal();
  factory ShareDeviceService() => _instance;
  ShareDeviceService._internal();

  final ApiClient _apiClient = ApiClient();
  final TokenStorageService _tokenStorageService = TokenStorageService();

  /// Check if customer exists by mobile number
  Future<CheckCustomerExistsResponse> checkCustomerExists({
    required String mobileNo,
  }) async {
    try {
      Logger.d('Starting check customer exists API call for mobile: $mobileNo');

      final jwtToken = await _tokenStorageService.getJWTToken();
      if (jwtToken == null || jwtToken.isEmpty) {
        throw Exception('JWT token not found. User may not be logged in.');
      }

      final request = CheckCustomerExistsRequest(mobileNo: mobileNo);

      Logger.api('Check Customer Exists Request prepared', 
        endpoint: ApiEndpoints.checkCustomerExists, 
        data: request.toJson(),
      );

      final response = await _apiClient.postJson<Map<String, dynamic>>(
        ApiEndpoints.checkCustomerExists,
        data: request.toJson(),
        options: Options(
          headers: {
            'Authorization': 'Bearer $jwtToken',
          },
        ),
      );

      Logger.d('Check customer exists API response received with status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        
        if (responseData == null) {
          throw Exception('Empty response received from check customer exists API');
        }

        final checkCustomerExistsResponse = CheckCustomerExistsResponse.fromJson(responseData);
        
        Logger.d('Check customer exists response parsed successfully');

        if (!checkCustomerExistsResponse.success && checkCustomerExistsResponse.error.isNotEmpty) {
          Logger.e('API responded with error: ${checkCustomerExistsResponse.error}');
          throw Exception(checkCustomerExistsResponse.error);
        }

        Logger.d('Customer exists check completed: exists=${checkCustomerExistsResponse.exists}');
        return checkCustomerExistsResponse;
      } else {
        String errorMessage = 'Check customer exists API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Check customer exists API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Check customer exists service failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Share unit with customer
  Future<ShareUnitResponse> shareUnit({
    required String customerId,
    required String unitId,
  }) async {
    try {
      Logger.d('Starting share unit API call for customer: $customerId, unit: $unitId');

      final jwtToken = await _tokenStorageService.getJWTToken();
      if (jwtToken == null || jwtToken.isEmpty) {
        throw Exception('JWT token not found. User may not be logged in.');
      }

      final request = ShareUnitRequest(
        customerId: customerId,
        unitId: unitId,
      );

      Logger.api('Share Unit Request prepared', 
        endpoint: ApiEndpoints.shareUnit, 
        data: request.toJson(),
      );

      final response = await _apiClient.postJson<Map<String, dynamic>>(
        ApiEndpoints.shareUnit,
        data: request.toJson(),
        options: Options(
          headers: {
            'Authorization': 'Bearer $jwtToken',
          },
        ),
      );

      Logger.d('Share unit API response received with status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        
        if (responseData == null) {
          throw Exception('Empty response received from share unit API');
        }

        final shareUnitResponse = ShareUnitResponse.fromJson(responseData);
        
        Logger.d('Share unit response parsed successfully');

        if (!shareUnitResponse.success && shareUnitResponse.error.isNotEmpty) {
          Logger.e('API responded with error: ${shareUnitResponse.error}');
          throw Exception(shareUnitResponse.error);
        }

        Logger.d('Unit shared successfully');
        return shareUnitResponse;
      } else {
        String errorMessage = 'Share unit API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Share unit API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Share unit service failed', error: e, stackTrace: st);
      rethrow;
    }
  }
}
