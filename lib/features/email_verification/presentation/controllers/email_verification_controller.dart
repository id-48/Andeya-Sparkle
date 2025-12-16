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

class EmailVerificationController extends GetxController {
  final TextEditingController otpController = TextEditingController();

  final RxString userEmail = ''.obs;
  final RxString loginTokenId = ''.obs;
  final RxString tokenId = ''.obs;
  final RxString signupTokenId = ''.obs;
  final RxString mobileNumber = ''.obs;
  final RxString mobileOtp = ''.obs;
  final RxBool isLoading = false.obs;
  final RxBool canResend = true.obs;
  RxString flow = ''.obs;
  final RxInt resendCountdown = 0.obs;
  final RxString currentOTP = ''.obs;
  Map<String, dynamic>? arguments = Get.arguments as Map<String, dynamic>?;

  final AuthService _authService = AuthService();
  final TokenStorageService _tokenStorageService = TokenStorageService();
  final RecaptchaService _recaptchaService = RecaptchaService();

  Timer? _resendTimer;

  @override
  void onInit() {
    super.onInit();
    ClarityService.to.trackScreenView(ClarityConfig.screenEmailVerification);
    _initializeEmail();

    flow.value = arguments?["flow"] ?? "";
    
    // Start the 30-second resend countdown automatically
    _startResendCountdown();
    
    Logger.i('EmailVerificationController initialized');
  }

  @override
  void onClose() {
    otpController.dispose();
    _resendTimer?.cancel();

    super.onClose();
  }

  void _initializeEmail() {
    final arguments = Get.arguments;
    if (arguments != null && arguments is Map<String, dynamic>) {
      userEmail.value = arguments['email'] ?? '';
      loginTokenId.value = arguments['loginTokenId'] ?? '';
      tokenId.value = arguments['tokenId'] ?? '';
      signupTokenId.value = arguments['tokenId'] ?? '';
      mobileNumber.value = arguments['mobile'] ?? '';
      mobileOtp.value = arguments['mobileOtp'] ?? '';
    }
  }

  void onOTPChanged(String value) {
    currentOTP.value = value;
  }

  void onOTPCompleted(String value) {
    if (value.length == 6) {
      _verifyOTP(value);
    }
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
      Logger.d('Starting email OTP verification for: ${userEmail.value}');

      if (flow.value == 'register') {
        await _verifySignupEmailOTP(otp);
      } else if (flow.value == 'profile') {
        await _verifyUpdateEmailOTP(otp);
      } else {
        await _verifyLoginEmailOTP(otp);
      }
      
    } catch (e, st) {
      Logger.e('Error verifying email OTP', error: e, stackTrace: st);
      
      final errorMessage = ApiErrorHandler.handleError(e);
      ToastService.error(errorMessage);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _verifyLoginEmailOTP(String otp) async {
    String loginTokenIdValue = loginTokenId.value;
    if (loginTokenIdValue.isEmpty) {
      final tokens = await _tokenStorageService.getLoginTokens();
      loginTokenIdValue = tokens['loginTokenId'] ?? '';
    }

    if (loginTokenIdValue.isEmpty) {
      ToastService.error('Login token not found. Please login again.');
      return;
    }

    final platform = Platform.isAndroid ? 'android' : 'ios';
    Logger.d('Platform: $platform');
    Logger.d('Making verify login API call');
    final verifyResponse = await _authService.verifyLogin(
      loginTokenId: loginTokenIdValue,
      otp: otp,
      platform: platform,
    );

    if (verifyResponse.success) {
      Logger.d('Email OTP verification successful');
      
      ClarityService.to.trackAuthEvent(ClarityConfig.eventOtpVerified, properties: {
        'type': 'email',
        'flow': 'login'
      });
      
      ClarityService.to.trackNavigation(ClarityConfig.screenEmailVerification, ClarityConfig.screenHome);
      Get.offAllNamed('/main');
    } else {
      Logger.w('Email OTP verification failed: ${verifyResponse.error}');
      ClarityService.to.trackAuthEvent(ClarityConfig.eventOtpFailed, properties: {
        'type': 'email',
        'flow': 'login',
        'error': verifyResponse.error
      });
      final errorMessage = verifyResponse.error.isNotEmpty 
          ? verifyResponse.error 
          : 'OTP verification failed. Please try again.';
      ToastService.error(errorMessage);
    }
  }

  Future<void> _verifySignupEmailOTP(String otp) async {
    if (signupTokenId.value.isEmpty) {
      ToastService.error('Signup token not found. Please try again.');
      return;
    }

    final platform = Platform.isAndroid ? 'android' : 'ios';
    Logger.d('Platform: $platform');

    String mobileOtpToSend = mobileOtp.value;
    String emailOtpToSend = otp;

    if (mobileOtpToSend.isNotEmpty) {
      Logger.d('Making verify signup API call with both mobile and email OTPs');
    } else {
      Logger.d('Making verify signup API call for email-only');
    }

    final verifyResponse = await _authService.verifySignUpOtp(
      tokenId: signupTokenId.value,
      mobileOtp: mobileOtpToSend,
      emailOtp: emailOtpToSend,
      platform: platform,
    );

    if (verifyResponse.success) {
      Logger.d('Email OTP verification successful');
      Get.offAllNamed('/main');
    } else {
      Logger.w('Email OTP verification failed: ${verifyResponse.error}');
      final errorMessage = verifyResponse.error.isNotEmpty 
          ? verifyResponse.error 
          : 'OTP verification failed. Please try again.';
      ToastService.error(errorMessage);
    }
  }

  Future<void> _verifyUpdateEmailOTP(String otp) async {
    Logger.d('Making verify update email API call');
    
    final verifyResponse = await _authService.verifyUpdateVerificationOtpEmail(
      email: userEmail.value,
      otp: otp,
    );

    if (verifyResponse['success'] == true) {
      Logger.d('Email update OTP verification successful');
      
      // Return the updated email to the previous screen
      Get.back(result: {
        'email': userEmail.value,
      });
    } else {
      Logger.w('Email update OTP verification failed: ${verifyResponse['error']}');
      final errorMessage = verifyResponse['error']?.toString() ?? 'OTP verification failed. Please try again.';
      ToastService.error(errorMessage);
    }
  }

  Future<void> verifyOTP() async {
    final otp = _getOTP();
    if (otp.length == 6) {
      ClarityService.to.trackUserAction(ClarityConfig.actionSendOtp, properties: {
        'status': 'verify_attempt',
        'screen': 'email_verification',
        'flow': flow.value
      });
      await _verifyOTP(otp);
    } else {
      ClarityService.to.trackUserAction(ClarityConfig.actionSendOtp, properties: {
        'status': 'incomplete_otp',
        'screen': 'email_verification'
      });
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

        ClarityService.to.trackUserAction(ClarityConfig.eventLoginEmailResendOtp, properties: {
          'status': 'resend_attempt',
          'screen': 'email_verification',
          'flow': flow.value
        });

      } else if (flow.value == 'register') {
        ClarityService.to.trackUserAction(ClarityConfig.eventSignUpEmailResendOtp, properties: {
          'status': 'resend_attempt',
          'screen': 'email_verification',
          'flow': flow.value
        });
        await _resendSignUpOTP();
      } else if (flow.value == 'profile') {
        await _resendUpdateEmailOTP();
      } else {
        await Future.delayed(const Duration(seconds: 1));
        Logger.i('OTP resent successfully');
      }

      _startResendCountdown();
      _clearOTPFields();
    } catch (e) {
      Logger.e('Failed to resend OTP', error: e);
      final errorMessage = ApiErrorHandler.handleError(e);
      ToastService.error(errorMessage);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _resendLoginOTP() async {
    String loginTokenIdValue = loginTokenId.value;
    if (loginTokenIdValue.isEmpty) {
      final tokens = await _tokenStorageService.getLoginTokens();
      loginTokenIdValue = tokens['loginTokenId'] ?? '';
    }

    if (loginTokenIdValue.isEmpty) {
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
      loginTokenId: loginTokenIdValue,
      reCaptchaToken: reCaptchaToken,
      platform: platform,
    );

    if (resendResponse.success) {
      Logger.i('Email OTP resent successfully');
      
      if (resendResponse.loginTokenId.isNotEmpty) {
        loginTokenId.value = resendResponse.loginTokenId;
      }
    } else {
      Logger.w('Resend email OTP failed: ${resendResponse.error}');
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
      Logger.i('Email OTP resent successfully');
      
      signupTokenId.value = resendResponse.tokenId;
    } else {
      Logger.w('Resend email OTP failed: No tokenId in response');
      ToastService.error('Failed to resend OTP. Please try again.');
    }
  }

  Future<void> _resendUpdateEmailOTP() async {
    Logger.d('Making resend update email OTP API call');
    
    final resendResponse = await _authService.sendUpdateVerificationOtpEmail(
      email: userEmail.value,
    );

    if (resendResponse['success'] == true) {
      Logger.i('Update email OTP resent successfully');
    } else {
      Logger.w('Resend update email OTP failed: ${resendResponse['error']}');
      final errorMessage = resendResponse['error']?.toString() ?? 'Failed to resend OTP. Please try again.';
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

  void navigateBack() {
    Get.back();
  }
}
