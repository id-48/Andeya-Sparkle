import 'dart:io';
import 'package:dio/dio.dart';
import '../models/auth/login/login_request.dart';
import '../models/auth/login/login_response.dart';
import '../models/auth/verify_login/verify_login_request.dart';
import '../models/auth/verify_login/verify_login_response.dart';
import '../models/auth/register/signup_request.dart';
import '../models/auth/register/signup_response.dart';
import '../models/auth/verify_signup/verify_signup_request.dart';
import '../models/auth/verify_signup/verify_signup_response.dart';
import '../models/auth/verify_login_token/verify_login_token_request.dart';
import '../models/auth/verify_login_token/verify_login_token_response.dart';
import '../models/auth/resend_login_otp/resend_login_otp_request.dart';
import '../models/auth/resend_login_otp/resend_login_otp_response.dart';
import '../models/auth/resend_signup_otp/resend_signup_otp_request.dart';
import '../models/auth/resend_signup_otp/resend_signup_otp_response.dart';
import '../models/auth/logout/logout_response.dart';
import '../models/auth/profile/get_profile_response.dart';
import '../models/auth/refresh_token/refresh_token_request.dart';
import '../models/auth/refresh_token/refresh_token_response.dart';
import '../models/auth/delete_customer_otp/delete_customer_otp_response.dart';
import '../models/auth/verify_delete_customer_otp/verify_delete_customer_otp_request.dart';
import '../models/auth/verify_delete_customer_otp/verify_delete_customer_otp_response.dart';
import '../models/auth/delete_customer/delete_customer_response.dart';
import '../models/device_unit.dart';
import '../models/unit_details.dart';
import '../constants/api_endpoints.dart';
import '../utils/logger.dart';
import 'api_client.dart';
import 'token_storage_service.dart';
import 'fcm_service.dart';
import 'recaptcha_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final ApiClient _apiClient = ApiClient();
  final TokenStorageService _tokenStorageService = TokenStorageService();
  final FCMService _fcmService = FCMService();
  final RecaptchaService _recaptchaService = RecaptchaService();

  /// Login API call with comprehensive logging
  Future<LoginResponse> login({
    String? mobileNo,
    String? email,
    required String reCaptchaToken,
    String platform = 'android',
  }) async {
    try {
      Logger.d('Starting login API call with ${email != null && email.isNotEmpty ? 'email: $email' : 'mobile: ${mobileNo ?? ''}'}');
      final loginRequest = LoginRequest(
        mobileNo: mobileNo,
        email: email,
        reCaptchaToken: reCaptchaToken,
        platform: platform,
      );

      Logger.api('Login Request prepared', endpoint: ApiEndpoints.login, data: loginRequest.toJson(),);

      final response = await _apiClient.postJson<Map<String, dynamic>>(
        ApiEndpoints.login,
        data: loginRequest.toJson(),
      );

      Logger.d('Login API response received with status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        
        if (responseData == null) {
          throw Exception('Empty response received from login API');
        }

        final loginResponse = LoginResponse.fromJson(responseData);
        
        Logger.d('Login response parsed successfully: $loginResponse');

        if (!loginResponse.success && loginResponse.error.isNotEmpty) {
          Logger.e('API responded with error: ${loginResponse.error}');
          throw Exception(loginResponse.error);
        }

        if (loginResponse.success && loginResponse.loginTokenId.isNotEmpty) {
          Logger.d('Saving login token ID: ${loginResponse.loginTokenId}');
          await _tokenStorageService.saveLoginTokens('', loginResponse.loginTokenId,
          );
          Logger.d('Login token ID saved successfully');
        } else {
          Logger.w('Login unsuccessful: ${loginResponse.error}');
        }

        return loginResponse;
      } else {
        String errorMessage = 'Login API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Login API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Login service failed', error: e, stackTrace: st);
      rethrow;
    }
  }


  /// Verify login OTP API call
  Future<VerifyLoginResponse> verifyLogin({
    required String loginTokenId,
    required String otp,
    String platform = 'android',
  }) async {
    try {
      Logger.d('Starting verify login API call');
      Logger.d('Generating FCM token');
      final firebaseToken = await _fcmService.getToken();
      Logger.d('FCM token generated successfully');
      Logger.d('Generating reCAPTCHA verification token');
      final reCaptchaToken = await _recaptchaService.generateLoginVerificationToken();
      Logger.d('reCAPTCHA verification token generated');
      final platformName = Platform.isAndroid ? 'android' : 'ios';
      Logger.d('Platform: $platformName');

      final verifyRequest = VerifyLoginRequest(
        loginTokenId: loginTokenId,
        otp: otp,
        firebaseToken: firebaseToken,
        reCaptchaToken: reCaptchaToken,
        platform: platformName,
      );

      Logger.api('Verify Login Request prepared', endpoint: ApiEndpoints.verifyLogin, data: verifyRequest.toJson(),);

      final response = await _apiClient.postJson<Map<String, dynamic>>(
        ApiEndpoints.verifyLogin,
        data: verifyRequest.toJson(),
      );

      Logger.d('Verify login API response received with status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        
        if (responseData == null) {
          throw Exception('Empty response received from verify login API');
        }

        final verifyResponse = VerifyLoginResponse.fromJson(responseData);
        
        Logger.d('Verify login response parsed successfully: $verifyResponse');

        if (!verifyResponse.success && verifyResponse.error.isNotEmpty) {
          Logger.e('API responded with error: ${verifyResponse.error}');
          throw Exception(verifyResponse.error);
        }

        if (verifyResponse.success && verifyResponse.token.isNotEmpty) {
          Logger.d('Saving JWT token: ${verifyResponse.token.substring(0, 20)}...');
          await _tokenStorageService.saveJWTToken(verifyResponse.token);
          Logger.d('JWT token saved successfully');
        } else {
          Logger.w('Verify login unsuccessful: ${verifyResponse.error}');
        }

        return verifyResponse;
      } else {
        String errorMessage = 'Verify login API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Verify login API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Verify login service failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Signup API call
  Future<SignupResponse> signup({
    required String firstName,
    required String lastName,
    required String email,
    required String mobileNo,
    required String countryCode,
    String image = '',
    String platform = 'android',
  }) async {
    try {
      Logger.d('Starting signup API call for: $firstName $lastName');
      Logger.d('Generating reCAPTCHA token for signup');
      final reCaptchaToken = await _recaptchaService.generateSignUpToken();
      Logger.d('reCAPTCHA token generated successfully');
      final platformName = Platform.isAndroid ? 'android' : 'ios';
      Logger.d('Platform: $platformName');

      final signupRequest = SignupRequest(
        firstName: firstName,
        lastName: lastName,
        email: email,
        mobileNo: mobileNo,
        image: image,
        countryCode: countryCode,
        reCaptchaToken: reCaptchaToken,
        platform: platformName,
      );

      Logger.api('Signup Request prepared', endpoint: ApiEndpoints.signup, data: signupRequest.toJson(),);

      final response = await _apiClient.postJson<Map<String, dynamic>>(
        ApiEndpoints.signup,
        data: signupRequest.toJson(),
      );

      Logger.d('Signup API response received with status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        
        if (responseData == null) {
          throw Exception('Empty response received from signup API');
        }

        final signupResponse = SignupResponse.fromJson(responseData);
        
        Logger.d('Signup response parsed successfully: $signupResponse');

        if (!signupResponse.success && signupResponse.error.isNotEmpty) {
          Logger.e('API responded with error: ${signupResponse.error}');
          throw Exception(signupResponse.error);
        }

        if (signupResponse.success && signupResponse.tokenId.isNotEmpty) {
          Logger.d('Saving signup token ID: ${signupResponse.tokenId}');
          await _tokenStorageService.saveLoginTokens('', signupResponse.tokenId,);
          Logger.d('Signup token ID saved successfully');
        } else {
          Logger.w('Signup unsuccessful: ${signupResponse.error}');
        }

        return signupResponse;
      } else {
        String errorMessage = 'Signup API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Signup API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Signup service failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Verify signup OTP API call
  Future<VerifySignupResponse> verifySignUpOtp({
    required String tokenId,
    required String mobileOtp,
    required String emailOtp,
    String platform = 'android',
  }) async {
    try {
      Logger.d('Starting verify signup OTP API call');
      Logger.d('Generating reCAPTCHA token for signup verification');
      final reCaptchaToken = await _recaptchaService.generateSignUpVerificationToken();
      Logger.d('reCAPTCHA verification token generated successfully');
      final platformName = Platform.isAndroid ? 'android' : 'ios';
      Logger.d('Platform: $platformName');

      final verifySignupRequest = VerifySignupRequest(
        tokenId: tokenId,
        mobileOtp: mobileOtp,
        emailOtp: emailOtp,
        reCaptchaToken: reCaptchaToken,
        platform: platformName,
      );

      Logger.api('Verify Signup Request prepared', endpoint: ApiEndpoints.verifySignUpOtp, data: verifySignupRequest.toJson(),);

      final response = await _apiClient.postJson<Map<String, dynamic>>(
        ApiEndpoints.verifySignUpOtp,
        data: verifySignupRequest.toJson(),
      );

      Logger.d('Verify signup API response received with status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        
        if (responseData == null) {
          throw Exception('Empty response received from verify signup API');
        }

        final verifySignupResponse = VerifySignupResponse.fromJson(responseData);
        
        Logger.d('Verify signup response parsed successfully: $verifySignupResponse');

        if (!verifySignupResponse.success && verifySignupResponse.error.isNotEmpty) {
          Logger.e('API responded with error: ${verifySignupResponse.error}');
          throw Exception(verifySignupResponse.error);
        }

        if (verifySignupResponse.success) {
          if (verifySignupResponse.loginToken.isNotEmpty && verifySignupResponse.loginTokenId.isNotEmpty) {
            Logger.d('Calling verifyLoginWithToken after successful signup verification');
            try {
              final verifyLoginTokenResponse = await verifyLoginWithToken(
                loginToken: verifySignupResponse.loginToken,
                loginTokenId: verifySignupResponse.loginTokenId,
              );
              
              if (verifyLoginTokenResponse.success) {
                Logger.d('Login with token successful');
              } else {
                Logger.w('Login with token failed: ${verifyLoginTokenResponse.error}');
                throw Exception(verifyLoginTokenResponse.error);
              }
            } catch (e) {
              Logger.e('Error in verifyLoginWithToken: $e');
              rethrow;
            }
          } else {
            Logger.w('Missing loginToken or loginTokenId in signup response');
          }
        } else {
          Logger.w('Verify signup unsuccessful: ${verifySignupResponse.error}');
        }

        return verifySignupResponse;
      } else {
        String errorMessage = 'Verify signup API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Verify signup API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Verify signup service failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Verify login with token API call
  Future<VerifyLoginTokenResponse> verifyLoginWithToken({
    required String loginToken,
    required String loginTokenId,
  }) async {
    try {
      Logger.d('Starting verify login with token API call');
      Logger.d('Generating FCM token');
      final firebaseToken = await _fcmService.getToken();
      Logger.d('FCM token generated successfully');

      final verifyLoginTokenRequest = VerifyLoginTokenRequest(
        loginToken: loginToken,
        loginTokenId: loginTokenId,
        firebaseToken: firebaseToken,
      );

      Logger.api('Verify Login Token Request prepared', endpoint: ApiEndpoints.verifyLoginWithToken, data: verifyLoginTokenRequest.toJson(),);

      final response = await _apiClient.postJson<Map<String, dynamic>>(
        ApiEndpoints.verifyLoginWithToken,
        data: verifyLoginTokenRequest.toJson(),
      );

      Logger.d('Verify login with token API response received with status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        
        if (responseData == null) {
          throw Exception('Empty response received from verify login with token API');
        }

        final verifyLoginTokenResponse = VerifyLoginTokenResponse.fromJson(responseData);
        
        Logger.d('Verify login with token response parsed successfully: $verifyLoginTokenResponse');

        if (!verifyLoginTokenResponse.success && verifyLoginTokenResponse.error.isNotEmpty) {
          Logger.e('API responded with error: ${verifyLoginTokenResponse.error}');
          throw Exception(verifyLoginTokenResponse.error);
        }

        if (verifyLoginTokenResponse.success && verifyLoginTokenResponse.token.isNotEmpty) {
          Logger.d('Saving JWT token: ${verifyLoginTokenResponse.token.substring(0, 20)}...');
          await _tokenStorageService.saveJWTToken(verifyLoginTokenResponse.token);
          Logger.d('JWT token saved successfully');
        } else {
          Logger.w('Verify login with token unsuccessful: ${verifyLoginTokenResponse.error}');
        }

        return verifyLoginTokenResponse;
      } else {
        String errorMessage = 'Verify login with token API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Verify login with token API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Verify login with token service failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Resend login OTP API call
  Future<ResendLoginOtpResponse> resendLoginOtp({
    required String loginTokenId,
    required String reCaptchaToken,
    String platform = 'android',
  }) async {
    try {
      Logger.d('Starting resend login OTP API call');
      final platformName = Platform.isAndroid ? 'android' : 'ios';
      Logger.d('Platform: $platformName');

      final resendRequest = ResendLoginOtpRequest(
        loginTokenId: loginTokenId,
        reCaptchaToken: reCaptchaToken,
        platform: platformName,
      );

      Logger.api('Resend Login OTP Request prepared', endpoint: ApiEndpoints.resendLoginOtp, data: resendRequest.toJson(),);

      final response = await _apiClient.postJson<Map<String, dynamic>>(
        ApiEndpoints.resendLoginOtp,
        data: resendRequest.toJson(),
      );

      Logger.d('Resend login OTP API response received with status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        
        if (responseData == null) {
          throw Exception('Empty response received from resend login OTP API');
        }

        final resendResponse = ResendLoginOtpResponse.fromJson(responseData);
        
        Logger.d('Resend login OTP response parsed successfully: $resendResponse');

        if (!resendResponse.success && resendResponse.error.isNotEmpty) {
          Logger.e('API responded with error: ${resendResponse.error}');
          throw Exception(resendResponse.error);
        }

        if (resendResponse.success && resendResponse.loginTokenId.isNotEmpty) {
          Logger.d('Updating login token ID: ${resendResponse.loginTokenId}');
          await _tokenStorageService.saveLoginTokens('', resendResponse.loginTokenId);
          Logger.d('Login token ID updated successfully');
        } else {
          Logger.w('Resend login OTP unsuccessful: ${resendResponse.error}');
        }

        return resendResponse;
      } else {
        String errorMessage = 'Resend login OTP API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Resend login OTP API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Resend login OTP service failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Resend signup OTP API call
  Future<ResendSignUpOtpResponse> resendSignUpOtp({
    required String tokenId,
    required String reCaptchaToken,
    String platform = 'android',
  }) async {
    try {
      Logger.d('Starting resend signup OTP API call');
      final platformName = Platform.isAndroid ? 'android' : 'ios';
      Logger.d('Platform: $platformName');

      final resendRequest = ResendSignUpOtpRequest(
        tokenId: tokenId,
        reCaptchaToken: reCaptchaToken,
        platform: platformName,
      );

      Logger.api('Resend Signup OTP Request prepared', endpoint: ApiEndpoints.resendSignUpOtp, data: resendRequest.toJson(),);

      final response = await _apiClient.postJson<Map<String, dynamic>>(
        ApiEndpoints.resendSignUpOtp,
        data: resendRequest.toJson(),
      );

      Logger.d('Resend signup OTP API response received with status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        
        if (responseData == null) {
          throw Exception('Empty response received from resend signup OTP API');
        }

        final resendResponse = ResendSignUpOtpResponse.fromJson(responseData);
        
        Logger.d('Resend signup OTP response parsed successfully: $resendResponse');

        if (resendResponse.tokenId.isNotEmpty) {
          Logger.d('Updating signup token ID: ${resendResponse.tokenId}');
          await _tokenStorageService.saveLoginTokens('', resendResponse.tokenId);
          Logger.d('Signup token ID updated successfully');
        } else {
          Logger.w('Resend signup OTP response missing tokenId');
          throw Exception('Invalid response: tokenId is empty');
        }

        return resendResponse;
      } else {
        String errorMessage = 'Resend signup OTP API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Resend signup OTP API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Resend signup OTP service failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Logout API call
  Future<LogoutResponse> logout() async {
    try {
      Logger.d('Starting logout API call');

      final jwtToken = await _tokenStorageService.getJWTToken();
      if (jwtToken == null || jwtToken.isEmpty) {
        throw Exception('JWT token not found. User may not be logged in.');
      }

      Logger.api('Logout Request prepared', endpoint: ApiEndpoints.logout,);

      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.logout,
        headers: {
          'Authorization': 'Bearer $jwtToken',
        },
      );

      Logger.d('Logout API response received with status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        
        if (responseData == null) {
          throw Exception('Empty response received from logout API');
        }

        final logoutResponse = LogoutResponse.fromJson(responseData);
        
        Logger.d('Logout response parsed successfully: $logoutResponse');

        if (!logoutResponse.success && logoutResponse.error.isNotEmpty) {
          Logger.e('API responded with error: ${logoutResponse.error}');
          throw Exception(logoutResponse.error);
        }

        if (logoutResponse.success) {
          await _tokenStorageService.clearAllTokens();
          Logger.d('User logged out successfully and tokens cleared');
        }

        return logoutResponse;
      } else {
        String errorMessage = 'Logout API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Logout API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Logout service failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Get customer profile API call
  Future<GetProfileResponse> getCustomerProfile() async {
    try {
      Logger.d('Starting get customer profile API call');

      final jwtToken = await _tokenStorageService.getJWTToken();
      if (jwtToken == null || jwtToken.isEmpty) {
        throw Exception('JWT token not found. User may not be logged in.');
      }

      Logger.api('Get Customer Profile Request prepared', endpoint: ApiEndpoints.getCustomer,);

      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.getCustomer,
        headers: {
          'Authorization': 'Bearer $jwtToken',
        },
      );

      Logger.d('Get customer profile API response received with status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        
        if (responseData == null) {
          throw Exception('Empty response received from get customer profile API');
        }

        final getProfileResponse = GetProfileResponse.fromJson(responseData);
        
        Logger.d('Get customer profile response parsed successfully: $getProfileResponse');

        if (!getProfileResponse.success && getProfileResponse.error.isNotEmpty) {
          Logger.e('API responded with error: ${getProfileResponse.error}');
          throw Exception(getProfileResponse.error);
        }

        Logger.d('Customer profile retrieved successfully: ${getProfileResponse.customer.fullName}');
        return getProfileResponse;
      } else {
        String errorMessage = 'Get customer profile API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Get customer profile API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Get customer profile service failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Update customer profile API call with only changed fields
  Future<Map<String, dynamic>> updateCustomerWithFields(Map<String, dynamic> fields) async {
    try {
      Logger.d('Starting update customer API call with fields: ${fields.keys.join(', ')}');

      final jwtToken = await _tokenStorageService.getJWTToken();
      if (jwtToken == null || jwtToken.isEmpty) {
        throw Exception('JWT token not found. User may not be logged in.');
      }

      // Only send fields that have changed
      final requestData = Map<String, dynamic>.from(fields);

      Logger.api('Update Customer Request prepared', endpoint: ApiEndpoints.updateCustomer, data: requestData);

      final response = await _apiClient.postJson<Map<String, dynamic>>(
        ApiEndpoints.updateCustomer,
        data: requestData,
        headers: {
          'Authorization': 'Bearer $jwtToken',
        },
      );

      Logger.d('Update customer API response received with status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        
        if (responseData == null) {
          throw Exception('Empty response received from update customer API');
        }

        Logger.d('Update customer response: $responseData');

        final success = responseData['success'] ?? false;
        final error = responseData['error'] ?? '';

        if (!success && error.isNotEmpty) {
          Logger.e('API responded with error: $error');
          throw Exception(error);
        }

        Logger.d('Customer profile updated successfully');
        return responseData;
      } else {
        String errorMessage = 'Update customer API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Update customer API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Update customer service failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Update customer profile API call (legacy method - kept for compatibility)
  Future<Map<String, dynamic>> updateCustomer({
    required String firstName,
    required String lastName,
    required String email,
    required String mobileNo,
    required String countryCode,
    String? imageBase64,
    String? imageExtension,
  }) async {
    final requestData = {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'mobileNo': mobileNo,
      'countryCode': countryCode,
      'image': imageBase64 ?? '',
    };
    
    // Add image extension if image is provided
    if (imageBase64 != null && imageBase64.isNotEmpty && imageExtension != null) {
      requestData['ext'] = imageExtension;
      Logger.d('Adding image extension to legacy update request: $imageExtension');
    }
    
    return updateCustomerWithFields(requestData);
  }

  /// Clear local tokens without API call (fallback)
  Future<void> clearLocalTokens() async {
    try {
      await _tokenStorageService.clearAllTokens();
      Logger.d('Local tokens cleared successfully');
    } catch (e, st) {
      Logger.e('Failed to clear local tokens', error: e, stackTrace: st);
    }
  }

  /// Send update verification OTP API call
  Future<Map<String, dynamic>> sendUpdateVerificationOtp({
    required String mobileNo,
    required String countryCode,
  }) async {
    try {
      Logger.d('Starting send update verification OTP API call for mobile: $mobileNo');

      final jwtToken = await _tokenStorageService.getJWTToken();
      if (jwtToken == null || jwtToken.isEmpty) {
        throw Exception('JWT token not found. User may not be logged in.');
      }

      final requestData = {
        'mobileNo': mobileNo,
        'CountryCode': countryCode,
      };

      Logger.api('Send Update Verification OTP Request prepared', 
        endpoint: ApiEndpoints.sendUpdateVerificationOtp, 
        data: requestData,
      );

      final response = await _apiClient.postJson<Map<String, dynamic>>(
        ApiEndpoints.sendUpdateVerificationOtp,
        data: requestData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $jwtToken',
          },
        ),
      );

      Logger.d('Send update verification OTP API response received with status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        
        if (responseData == null) {
          throw Exception('Empty response received from send update verification OTP API');
        }

        Logger.d('Send update verification OTP response: $responseData');

        if (responseData['success'] == true) {
          Logger.d('Update verification OTP sent successfully');
        } else {
          final error = responseData['error'] ?? 'Failed to send OTP';
          Logger.w('Send update verification OTP unsuccessful: $error');
          throw Exception(error);
        }

        return responseData;
      } else {
        String errorMessage = 'Send update verification OTP API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Send update verification OTP API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Send update verification OTP service failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Send update verification OTP for email API call
  Future<Map<String, dynamic>> sendUpdateVerificationOtpEmail({
    required String email,
  }) async {
    try {
      Logger.d('Starting send update verification OTP API call for email: $email');

      final jwtToken = await _tokenStorageService.getJWTToken();
      if (jwtToken == null || jwtToken.isEmpty) {
        throw Exception('JWT token not found. User may not be logged in.');
      }

      final requestData = {
        'email': email,
      };

      Logger.api('Send Update Verification OTP Email Request prepared', 
        endpoint: ApiEndpoints.sendUpdateVerificationOtpEmail, 
        data: requestData,
      );

      final response = await _apiClient.postJson<Map<String, dynamic>>(
        ApiEndpoints.sendUpdateVerificationOtpEmail,
        data: requestData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $jwtToken',
          },
        ),
      );

      Logger.d('Send update verification OTP email API response received with status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        
        if (responseData == null) {
          throw Exception('Empty response received from send update verification OTP email API');
        }

        Logger.d('Send update verification OTP email response: $responseData');

        if (responseData['success'] == true) {
          Logger.d('Update verification OTP email sent successfully');
        } else {
          final error = responseData['error'] ?? 'Failed to send OTP';
          Logger.w('Send update verification OTP email unsuccessful: $error');
          throw Exception(error);
        }

        return responseData;
      } else {
        String errorMessage = 'Send update verification OTP email API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Send update verification OTP email API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Send update verification OTP email service failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Verify update verification OTP API call
  Future<Map<String, dynamic>> verifyUpdateVerificationOtp({
    required String mobileNo,
    required String otp,
    required String countryCode,
  }) async {
    try {
      Logger.d('Starting verify update verification OTP API call for mobile: $mobileNo');

      final jwtToken = await _tokenStorageService.getJWTToken();
      if (jwtToken == null || jwtToken.isEmpty) {
        throw Exception('JWT token not found. User may not be logged in.');
      }

      final requestData = {
        'mobileNo': mobileNo,
        'otp': otp,
        'countryCode': countryCode,
      };

      Logger.api('Verify Update Verification OTP Request prepared', 
        endpoint: ApiEndpoints.verifyUpdateVerificationOtp, 
        data: requestData,
      );

      final response = await _apiClient.postJson<Map<String, dynamic>>(
        ApiEndpoints.verifyUpdateVerificationOtp,
        data: requestData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $jwtToken',
          },
        ),
      );

      Logger.d('Verify update verification OTP API response received with status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        
        if (responseData == null) {
          throw Exception('Empty response received from verify update verification OTP API');
        }

        Logger.d('Verify update verification OTP response: $responseData');

        if (responseData['success'] == true) {
          Logger.d('Update verification OTP verified successfully');
        } else {
          final error = responseData['error'] ?? 'Failed to verify OTP';
          Logger.w('Verify update verification OTP unsuccessful: $error');
          throw Exception(error);
        }

        return responseData;
      } else {
        String errorMessage = 'Verify update verification OTP API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Verify update verification OTP API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Verify update verification OTP service failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Verify update verification OTP for email API call
  Future<Map<String, dynamic>> verifyUpdateVerificationOtpEmail({
    required String email,
    required String otp,
  }) async {
    try {
      Logger.d('Starting verify update verification OTP API call for email: $email');

      final jwtToken = await _tokenStorageService.getJWTToken();
      if (jwtToken == null || jwtToken.isEmpty) {
        throw Exception('JWT token not found. User may not be logged in.');
      }

      final requestData = {
        'email': email,
        'otp': otp,
      };

      Logger.api('Verify Update Verification OTP Email Request prepared', 
        endpoint: ApiEndpoints.verifyUpdateVerificationOtpEmail, 
        data: requestData,
      );

      final response = await _apiClient.postJson<Map<String, dynamic>>(
        ApiEndpoints.verifyUpdateVerificationOtpEmail,
        data: requestData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $jwtToken',
          },
        ),
      );

      Logger.d('Verify update verification OTP email API response received with status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        
        if (responseData == null) {
          throw Exception('Empty response received from verify update verification OTP email API');
        }

        Logger.d('Verify update verification OTP email response: $responseData');

        if (responseData['success'] == true) {
          Logger.d('Update verification OTP email verified successfully');
        } else {
          final error = responseData['error'] ?? 'Failed to verify OTP';
          Logger.w('Verify update verification OTP email unsuccessful: $error');
          throw Exception(error);
        }

        return responseData;
      } else {
        String errorMessage = 'Verify update verification OTP email API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Verify update verification OTP email API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Verify update verification OTP email service failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Refresh token API call
  Future<RefreshTokenResponse> refreshToken() async {
    try {
      Logger.d('Starting refresh token API call');

      final firebaseToken = await _fcmService.getToken();
      Logger.d('FCM token generated successfully');

      final refreshTokenRequest = RefreshTokenRequest(
        firebaseToken: firebaseToken,
      );

      Logger.api('Refresh Token Request prepared', 
        endpoint: ApiEndpoints.refreshToken, 
        data: refreshTokenRequest.toJson(),
      );

      final response = await _apiClient.postJson<Map<String, dynamic>>(
        ApiEndpoints.refreshToken,
        data: refreshTokenRequest.toJson(),
      );

      Logger.d('Refresh token API response received with status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        
        if (responseData == null) {
          throw Exception('Empty response received from refresh token API');
        }

        final refreshTokenResponse = RefreshTokenResponse.fromJson(responseData);
        
        Logger.d('Refresh token response parsed successfully: $refreshTokenResponse');

        if (!refreshTokenResponse.success && refreshTokenResponse.error.isNotEmpty) {
          Logger.e('API responded with error: ${refreshTokenResponse.error}');
          throw Exception(refreshTokenResponse.error);
        }

        if (refreshTokenResponse.success && refreshTokenResponse.token.isNotEmpty) {
          Logger.d('Saving new JWT token: ${refreshTokenResponse.token.substring(0, 20)}...');
          await _tokenStorageService.saveJWTToken(refreshTokenResponse.token);
          Logger.d('New JWT token saved successfully');
        } else {
          Logger.w('Refresh token unsuccessful: ${refreshTokenResponse.error}');
        }

        return refreshTokenResponse;
      } else {
        String errorMessage = 'Refresh token API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Refresh token API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Refresh token service failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Get customer units API call
  Future<GetCustomerUnitsResponse> getCustomerUnits({
    int limit = 10,
    int offset = 0,
    String orderBy = 'updatedAt',
    String order = 'asc',
  }) async {
    try {
      Logger.d('Starting get customer units API call');

      final jwtToken = await _tokenStorageService.getJWTToken();
      if (jwtToken == null || jwtToken.isEmpty) {
        throw Exception('JWT token not found. User may not be logged in.');
      }

      final requestData = GetCustomerUnitsRequest(
        limit: limit,
        offset: offset,
        sort: {
          'orderBy': orderBy,
          'order': order,
        },
      );

      Logger.api('Get Customer Units Request prepared', 
        endpoint: ApiEndpoints.getCustomerUnits, 
        data: requestData.toJson(),
      );

      final response = await _apiClient.postJson<Map<String, dynamic>>(
        ApiEndpoints.getCustomerUnits,
        data: requestData.toJson(),
        options: Options(
          headers: {
            'Authorization': 'Bearer $jwtToken',
          },
        ),
      );

      Logger.d('Get customer units API response received with status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        
        if (responseData == null) {
          throw Exception('Empty response received from get customer units API');
        }

        final getCustomerUnitsResponse = GetCustomerUnitsResponse.fromJson(responseData);
        
        Logger.d('Get customer units response parsed successfully');

        if (!getCustomerUnitsResponse.success && getCustomerUnitsResponse.error.isNotEmpty) {
          Logger.e('API responded with error: ${getCustomerUnitsResponse.error}');
          throw Exception(getCustomerUnitsResponse.error);
        }

        Logger.d('Customer units retrieved successfully: ${getCustomerUnitsResponse.units.length} units');
        return getCustomerUnitsResponse;
      } else {
        String errorMessage = 'Get customer units API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Get customer units API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Get customer units service failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Get customer shared units API call
  Future<GetCustomerSharedUnitsResponse> getCustomerSharedUnits({
    int limit = 10,
    int offset = 0,
    String orderBy = 'updatedAt',
    String order = 'asc',
  }) async {
    try {
      Logger.d('Starting get customer shared units API call');

      final jwtToken = await _tokenStorageService.getJWTToken();
      if (jwtToken == null || jwtToken.isEmpty) {
        throw Exception('JWT token not found. User may not be logged in.');
      }

      final requestData = GetCustomerSharedUnitsRequest(
        limit: limit,
        offset: offset,
        sort: {
          'orderBy': orderBy,
          'order': order,
        },
      );

      Logger.api('Get Customer Shared Units Request prepared', 
        endpoint: ApiEndpoints.getCustomerSharedUnits, 
        data: requestData.toJson(),
      );

      final response = await _apiClient.postJson<Map<String, dynamic>>(
        ApiEndpoints.getCustomerSharedUnits,
        data: requestData.toJson(),
        options: Options(
          headers: {
            'Authorization': 'Bearer $jwtToken',
          },
        ),
      );

      Logger.d('Get customer shared units API response received with status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        
        if (responseData == null) {
          throw Exception('Empty response received from get customer shared units API');
        }

        final getCustomerSharedUnitsResponse = GetCustomerSharedUnitsResponse.fromJson(responseData);
        
        Logger.d('Get customer shared units response parsed successfully');

        if (!getCustomerSharedUnitsResponse.success && getCustomerSharedUnitsResponse.error.isNotEmpty) {
          Logger.e('API responded with error: ${getCustomerSharedUnitsResponse.error}');
          throw Exception(getCustomerSharedUnitsResponse.error);
        }

        Logger.d('Customer shared units retrieved successfully: ${getCustomerSharedUnitsResponse.units.length} units');
        return getCustomerSharedUnitsResponse;
      } else {
        String errorMessage = 'Get customer shared units API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Get customer shared units API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Get customer shared units service failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Get unit details API call
  Future<UnitDetails> getUnitDetails({
    required String unitId,
  }) async {
    try {
      Logger.d('Starting get unit details API call for unitId: $unitId');

      final jwtToken = await _tokenStorageService.getJWTToken();
      if (jwtToken == null || jwtToken.isEmpty) {
        throw Exception('JWT token not found. User may not be logged in.');
      }

      final requestData = GetUnitDetailsRequest(unitId: unitId);

      Logger.api('Get Unit Details Request prepared', 
        endpoint: ApiEndpoints.getUnitDetails, 
        data: requestData.toJson(),
      );

      final response = await _apiClient.postJson<Map<String, dynamic>>(
        ApiEndpoints.getUnitDetails,
        data: requestData.toJson(),
        options: Options(
          headers: {
            'Authorization': 'Bearer $jwtToken',
          },
        ),
      );

      Logger.d('Get unit details API response received with status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        
        if (responseData == null) {
          throw Exception('Empty response received from get unit details API');
        }

        final unitDetails = UnitDetails.fromJson(responseData);
        
        Logger.d('Get unit details response parsed successfully');

        if (!unitDetails.success && unitDetails.error.isNotEmpty) {
          Logger.e('API responded with error: ${unitDetails.error}');
          throw Exception(unitDetails.error);
        }

        Logger.d('Unit details retrieved successfully: ${unitDetails.unitName}');
        return unitDetails;
      } else {
        String errorMessage = 'Get unit details API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Get unit details API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Get unit details service failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Delete Customer OTP API call
  Future<DeleteCustomerOtpResponse> deleteCustomerOtp() async {
    try {
      Logger.d('Starting delete customer OTP API call');
      
      final token = await _tokenStorageService.getJWTToken();
      if (token == null) {
        throw Exception('No JWT token available');
      }

      final response = await _apiClient.get(
        ApiEndpoints.deleteCustomerOtp,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final deleteCustomerOtpResponse = DeleteCustomerOtpResponse.fromJson(response.data);
        Logger.d('Delete customer OTP sent successfully');
        return deleteCustomerOtpResponse;
      } else {
        String errorMessage = 'Delete customer OTP API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Delete customer OTP API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Delete customer OTP service failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Verify Delete Customer OTP API call
  Future<VerifyDeleteCustomerOtpResponse> verifyDeleteCustomerOtp(String otp) async {
    try {
      Logger.d('Starting verify delete customer OTP API call');
      
      final token = await _tokenStorageService.getJWTToken();
      if (token == null) {
        throw Exception('No JWT token available');
      }

      final request = VerifyDeleteCustomerOtpRequest(otp: otp);

      final response = await _apiClient.postJson(
        ApiEndpoints.verifyDeleteCustomerOtp,
        data: request.toJson(),
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final verifyDeleteCustomerOtpResponse = VerifyDeleteCustomerOtpResponse.fromJson(response.data);
        Logger.d('Verify delete customer OTP successful');
        return verifyDeleteCustomerOtpResponse;
      } else {
        String errorMessage = 'Verify delete customer OTP API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Verify delete customer OTP API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Verify delete customer OTP service failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Delete Customer API call
  Future<DeleteCustomerResponse> deleteCustomer() async {
    try {
      Logger.d('Starting delete customer API call');
      
      final token = await _tokenStorageService.getJWTToken();
      if (token == null) {
        throw Exception('No JWT token available');
      }

      final response = await _apiClient.get(
        ApiEndpoints.deleteCustomer,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final deleteCustomerResponse = DeleteCustomerResponse.fromJson(response.data);
        Logger.d('Delete customer successful');
        return deleteCustomerResponse;
      } else {
        String errorMessage = 'Delete customer API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Delete customer API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Delete customer service failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Validate Serial Number API call
  Future<Map<String, dynamic>> validateSerialNo({
    required String serialNo,
  }) async {
    try {
      Logger.d('Starting validate serial number API call for serialNo: $serialNo');

      final jwtToken = await _tokenStorageService.getJWTToken();
      if (jwtToken == null || jwtToken.isEmpty) {
        throw Exception('JWT token not found. User may not be logged in.');
      }

      final requestData = {
        'serialNo': serialNo,
      };

      Logger.api('Validate Serial Number Request prepared', 
        endpoint: ApiEndpoints.validateSerialNo, 
        data: requestData,
      );

      final response = await _apiClient.postJson<Map<String, dynamic>>(
        ApiEndpoints.validateSerialNo,
        data: requestData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $jwtToken',
          },
        ),
      );

      Logger.d('Validate serial number API response received with status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        
        if (responseData == null) {
          throw Exception('Empty response received from validate serial number API');
        }

        Logger.d('Validate serial number response: $responseData');

        if (responseData['success'] == true && responseData['isValid'] == true) {
          Logger.d('Serial number validated successfully');
        } else {
          final error = responseData['error']?.toString().trim();
          final errorMessage = error != null && error.isNotEmpty 
              ? error 
              : (responseData['isValid'] == false 
                  ? 'Serial number is not valid' 
                  : 'Failed to validate serial number');
          Logger.w('Validate serial number unsuccessful: $errorMessage');
          throw Exception(errorMessage);
        }

        return responseData;
      } else {
        String errorMessage = 'Validate serial number API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Validate serial number API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Validate serial number service failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Register Device API call
  Future<Map<String, dynamic>> registerDevice({
    required String serialNo,
    required String deviceName,
  }) async {
    try {
      Logger.d('Starting register device API call for serialNo: $serialNo, deviceName: $deviceName');

      final jwtToken = await _tokenStorageService.getJWTToken();
      if (jwtToken == null || jwtToken.isEmpty) {
        throw Exception('JWT token not found. User may not be logged in.');
      }

      final requestData = {
        'serialNo': serialNo,
        'deviceName': deviceName,
      };

      Logger.api('Register Device Request prepared', 
        endpoint: ApiEndpoints.registerDevice, 
        data: requestData,
      );

      final response = await _apiClient.postJson<Map<String, dynamic>>(
        ApiEndpoints.registerDevice,
        data: requestData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $jwtToken',
          },
        ),
      );

      Logger.d('Register device API response received with status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        
        if (responseData == null) {
          throw Exception('Empty response received from register device API');
        }

        Logger.d('Register device response: $responseData');

        if (responseData['success'] == true) {
          Logger.d('Device registered successfully');
        } else {
          final error = responseData['error'] ?? 'Failed to register device';
          Logger.w('Register device unsuccessful: $error');
          throw Exception(error);
        }

        return responseData;
      } else {
        String errorMessage = 'Register device API failed with status: ${response.statusCode}';
        
        if (response.data is Map<String, dynamic>) {
          final errorData = response.data as Map<String, dynamic>;
          if (errorData.containsKey('error') && errorData['error'] != null) {
            errorMessage = errorData['error'].toString();
          }
        }
        
        Logger.e('Register device API error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e, st) {
      Logger.e('Register device service failed', error: e, stackTrace: st);
      rethrow;
    }
  }
}
