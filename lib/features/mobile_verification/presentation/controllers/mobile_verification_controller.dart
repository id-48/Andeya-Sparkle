import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/clarity_config.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/utils/api_error_handler.dart';
import '../../../../core/services/toast_service.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/token_storage_service.dart';
import '../../../../core/services/clarity_service.dart';
import '../../../../core/services/recaptcha_service.dart';

class MobileVerificationController extends GetxController {
  final TextEditingController otpController = TextEditingController();

  final RxString userMobile = ''.obs;
  final RxString countryCode = ''.obs;
  final RxString tokenId = ''.obs;
  final RxString signupTokenId = ''.obs;
  final RxBool needsEmailVerification = false.obs;
  final RxString userEmail = ''.obs;
  final RxBool isLoading = false.obs;
  final RxBool canResend = true.obs;
  final RxInt resendCountdown = 0.obs;
  final RxString currentOTP = ''.obs;
  RxString flow = ''.obs;
  Map<String, dynamic>? arguments = Get.arguments as Map<String, dynamic>?;

  final AuthService _authService = AuthService();
  final TokenStorageService _tokenStorageService = TokenStorageService();
  final RecaptchaService _recaptchaService = RecaptchaService();

  Timer? _resendTimer;

  @override
  void onInit() {
    super.onInit();
    ClarityService.to.trackScreenView(ClarityConfig.screenMobileVerification);
    _initializeMobile();
    flow.value = arguments?["flow"] ?? "";
    
    // Start the 30-second resend countdown automatically
    _startResendCountdown();

    Logger.i('MobileVerificationController initialized');
  }

  @override
  void onClose() {
    otpController.dispose();
    _resendTimer?.cancel();
    super.onClose();
  }

  void _initializeMobile() {
    final arguments = Get.arguments;
    if (arguments != null && arguments is Map<String, dynamic>) {
      userMobile.value = arguments['mobileNo'] ?? arguments['mobile'] ?? '';
      countryCode.value = arguments['countryCode'] ?? '+91';
      tokenId.value = arguments['loginTokenId'] ?? arguments['tokenId'] ?? '';
      signupTokenId.value = arguments['tokenId'] ?? '';
      needsEmailVerification.value = arguments['needsEmailVerification'] == true;
      userEmail.value = arguments['email'] ?? '';
    }

    if (userMobile.value.isEmpty) {
      userMobile.value = '+00******0000';
    }
  }

  void onOTPChanged(String value) {
    currentOTP.value = value;
  }

  String get formattedMobileNumber {
    if (userMobile.value.isEmpty || userMobile.value == '+00******0000') {
      return '+00******0000';
    }
    final code = countryCode.value.startsWith('+') ? countryCode.value : '+${countryCode.value}';
    return '$code ${userMobile.value}';
  }

  String _getOTP() {
    return currentOTP.value;
  }

  Future<void> _verifyOTP(String otp) async {
    if (otp.length != 6) {
      ToastService.error('Please enter a valid 6-digit OTP');
      return;
    }
    
    try {
      isLoading.value = true;
      Logger.d('Starting mobile OTP verification for: ${userMobile.value}');

      if (flow.value == 'register') {
        await _verifySignupOTP(otp);
      } else if (flow.value == 'profile') {
        await _verifyUpdateOTP(otp);
      } else if (flow.value == 'delete_account') {
        await _verifyDeleteAccountOTP(otp);
      } else {
        await _verifyLoginOTP(otp);
      }
      
    } catch (e, st) {
      Logger.e('Error verifying mobile OTP', error: e, stackTrace: st);
      
      final errorMessage = ApiErrorHandler.handleError(e);
      ToastService.error(errorMessage);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _verifyLoginOTP(String otp) async {
    String loginTokenId = tokenId.value;
    if (loginTokenId.isEmpty) {
      final tokens = await _tokenStorageService.getLoginTokens();
      loginTokenId = tokens['loginTokenId'] ?? '';
    }

    if (loginTokenId.isEmpty) {
      ToastService.error('Login token not found. Please login again.');
      return;
    }

    final platform = Platform.isAndroid ? 'android' : 'ios';
    Logger.d('Platform: $platform');

    Logger.d('Making verify login API call');
    final verifyResponse = await _authService.verifyLogin(
      loginTokenId: loginTokenId,
      otp: otp,
      platform: platform,
    );

    if (verifyResponse.success) {
      Logger.d('Mobile OTP verification successful');
      
      _checkNextVerificationStep();
    } else {
      Logger.w('Mobile OTP verification failed: ${verifyResponse.error}');
      final errorMessage = verifyResponse.error.isNotEmpty 
          ? verifyResponse.error 
          : 'OTP verification failed. Please try again.';
      ToastService.error(errorMessage);
    }
  }

  Future<void> _verifySignupOTP(String otp) async {
    if (signupTokenId.value.isEmpty) {
      ToastService.error('Signup token not found. Please try again.');
      return;
    }

    final platform = Platform.isAndroid ? 'android' : 'ios';
    Logger.d('Platform: $platform');

    if (needsEmailVerification.value && userEmail.value.isNotEmpty) {

      Logger.d('Mobile OTP verified, navigating to email verification');
      
      Get.toNamed('/email-verification', arguments: {
        'email': userEmail.value,
        'mobile': userMobile.value,
        'tokenId': signupTokenId.value,
        'mobileOtp': otp,
        'flow': 'register'
      });
    } else {
      Logger.d('Making verify signup API call for mobile-only');
      final verifyResponse = await _authService.verifySignUpOtp(
        tokenId: signupTokenId.value,
        mobileOtp: otp,
        emailOtp: '',
        platform: platform,
      );

      if (verifyResponse.success) {
        Logger.d('Mobile OTP verification successful');
        
        Get.offAllNamed('/main');
      } else {
        Logger.w('Mobile OTP verification failed: ${verifyResponse.error}');
        final errorMessage = verifyResponse.error.isNotEmpty 
            ? verifyResponse.error 
            : 'OTP verification failed. Please try again.';
        ToastService.error(errorMessage);
      }
    }
  }

  Future<void> _verifyUpdateOTP(String otp) async {
    Logger.d('Verifying update OTP for mobile: ${userMobile.value}');

    // Remove '+' from country code for API
    final countryCodeWithoutPlus = countryCode.value.replaceAll('+', '');

    final response = await _authService.verifyUpdateVerificationOtp(
      mobileNo: userMobile.value,
      otp: otp,
      countryCode: countryCodeWithoutPlus,
    );

    if (response['success'] == true) {
      Logger.d('Update OTP verification successful');
      
      // Navigate back to PersonalInfoView with updated mobile number
      Get.back(result: {
        'mobileNo': userMobile.value,
        'countryCode': countryCode.value,
      });
    } else {
      Logger.w('Update OTP verification failed: ${response['error']}');
      final errorMessage = response['error'] ?? 'OTP verification failed. Please try again.';
      ToastService.error(errorMessage);
    }
  }





  void _checkNextVerificationStep() {
    if (flow.value == 'register') {
      if (needsEmailVerification.value && userEmail.value.isNotEmpty) {
        Get.toNamed('/email-verification', arguments: {
          'email': userEmail.value,
          'mobile': userMobile.value,
          'tokenId': signupTokenId.value,
          'flow': 'register'
        });
      } else {
        Get.offAllNamed('/main');
      }
    } else {
      if (needsEmailVerification.value && userEmail.value.isNotEmpty) {
        Get.toNamed('/email-verification', arguments: {
          'email': userEmail.value,
          'mobile': userMobile.value,
          'flow': 'login'
        });
      } else {
        Get.offAllNamed('/main');
      }
    }
  }

  Future<void> verifyOTP() async {
    final otp = _getOTP();
    if (otp.length == 6) {
      await _verifyOTP(otp);
    } else {
      ToastService.error('Please enter the complete OTP');
    }
  }

  void _clearOTPFields() {
    currentOTP.value = '';
    otpController.clear();
  }

  Future<void> resendOTP() async {
    if (!canResend.value) return;

    try {
      isLoading.value = true;
      
      if (flow.value == 'login') {
        await _resendLoginOTP();
        ClarityService.to.trackUserAction(ClarityConfig.eventLoginMobileResendOtp, properties: {
          'status': 'resend_attempt',
          'screen': 'email_verification',
          'flow': flow.value
        });
      } else if (flow.value == 'register') {
        await _resendSignUpOTP();
        ClarityService.to.trackUserAction(ClarityConfig.eventSignUpMobileResendOtp, properties: {
          'status': 'resend_attempt',
          'screen': 'email_verification',
          'flow': flow.value
        });
      } else if (flow.value == 'profile') {
        await _resendUpdateOTP();
      } else if (flow.value == 'delete_account') {
        await _resendDeleteAccountOTP();
      } else {
        await Future.delayed(const Duration(seconds: 1));
        Logger.i('Mobile OTP resent successfully');
      }
      
      _startResendCountdown();
      _clearOTPFields();
    } catch (e) {
      Logger.e('Failed to resend mobile OTP', error: e);
      final errorMessage = ApiErrorHandler.handleError(e);
      ToastService.error(errorMessage);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _resendLoginOTP() async {
    String loginTokenId = tokenId.value;
    if (loginTokenId.isEmpty) {
      final tokens = await _tokenStorageService.getLoginTokens();
      loginTokenId = tokens['loginTokenId'] ?? '';
    }

    if (loginTokenId.isEmpty) {
      ToastService.error('Login token not found. Please login again.');
      return;
    }

    final platform = Platform.isAndroid ? 'android' : 'ios';
    Logger.d('Platform: $platform');

    Logger.d('Generating reCAPTCHA token for resend login OTP');
    final reCaptchaToken = await _recaptchaService.generateResendLoginOTPToken();
    Logger.d('reCAPTCHA token generated successfully');

    Logger.d('Making resend login OTP API call');
    final resendResponse = await _authService.resendLoginOtp(
      loginTokenId: loginTokenId,
      reCaptchaToken: reCaptchaToken,
      platform: platform,
    );

    if (resendResponse.success) {
      Logger.i('Mobile OTP resent successfully');
      
      if (resendResponse.loginTokenId.isNotEmpty) {
        tokenId.value = resendResponse.loginTokenId;
      }
    } else {
      Logger.w('Resend mobile OTP failed: ${resendResponse.error}');
      final errorMessage = resendResponse.error.isNotEmpty 
          ? resendResponse.error 
          : 'Failed to resend OTP. Please try again.';
      ToastService.error(errorMessage);
    }
  }

  Future<void> _resendSignUpOTP() async {
    if (signupTokenId.value.isEmpty) {
      ToastService.error('Signup token not found. Please try again.');
      return;
    }

    final platform = Platform.isAndroid ? 'android' : 'ios';
    Logger.d('Platform: $platform');

    Logger.d('Generating reCAPTCHA token for resend signup OTP');
    final reCaptchaToken = await _recaptchaService.generateResendSignUpOTPToken();
    Logger.d('reCAPTCHA token generated successfully');

    Logger.d('Making resend signup OTP API call');
    final resendResponse = await _authService.resendSignUpOtp(
      tokenId: signupTokenId.value,
      reCaptchaToken: reCaptchaToken,
      platform: platform,
    );

    if (resendResponse.tokenId.isNotEmpty) {
      Logger.i('Mobile OTP resent successfully');
      signupTokenId.value = resendResponse.tokenId;
    } else {
      Logger.w('Resend mobile OTP failed: No tokenId in response');
      ToastService.error('Failed to resend OTP. Please try again.');
    }
  }

  Future<void> _resendUpdateOTP() async {
    Logger.d('Resending update verification OTP for mobile: ${userMobile.value}');

    // Remove '+' from country code for API
    final countryCodeWithoutPlus = countryCode.value.replaceAll('+', '');

    final response = await _authService.sendUpdateVerificationOtp(
      mobileNo: userMobile.value,
      countryCode: countryCodeWithoutPlus,
    );

    if (response['success'] == true) {
      Logger.i('Update verification OTP resent successfully');
    } else {
      Logger.w('Resend update OTP failed: ${response['error']}');
      final errorMessage = response['error'] ?? 'Failed to resend OTP. Please try again.';
      ToastService.error(errorMessage);
    }
  }

  void _startResendCountdown() {
    canResend.value = false;
    resendCountdown.value = 30;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      resendCountdown.value--;
      if (resendCountdown.value <= 0) {
        canResend.value = true;
        timer.cancel();
      }
    });
  }

  Future<void> _resendDeleteAccountOTP() async {
    try {
      Logger.d('Starting resend delete account OTP');
      await _authService.deleteCustomerOtp();
      Logger.d('Delete account OTP resent successfully');
    } catch (e, st) {
      Logger.e('Error resending delete account OTP', error: e, stackTrace: st);
      rethrow;
    }
  }

  Future<void> _verifyDeleteAccountOTP(String otp) async {
    try {
      Logger.d('Starting delete account OTP verification');
      
      // Verify delete customer OTP
      await _authService.verifyDeleteCustomerOtp(otp);
      Logger.d('Delete customer OTP verified successfully');
      
      // Delete customer account
      await _authService.deleteCustomer();
      Logger.d('Customer account deleted successfully');
      
      // Navigate to login view
      Get.offAllNamed('/login');
      
    } catch (e, st) {
      Logger.e('Error in delete account OTP verification', error: e, stackTrace: st);
      final errorMessage = ApiErrorHandler.handleError(e);
      ToastService.error(errorMessage);
      rethrow;
    }
  }

  void navigateBack() {
    Get.back();
  }
}


