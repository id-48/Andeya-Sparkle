import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:country_code_picker/country_code_picker.dart';
import '../../../../core/constants/clarity_config.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/utils/api_error_handler.dart';
import '../../../../core/services/toast_service.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/recaptcha_service.dart';
import '../../../../core/services/clarity_service.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/utils/translation_helper.dart';

class LoginController extends GetxController {
  final TextEditingController emailController = TextEditingController();
  
  final RxBool isEmailInput = false.obs;
  final RxBool isLoading = false.obs;
  final Rx<CountryCode> selectedCountry = CountryCode.fromCountryCode('IN').obs;
  
  GlobalKey<FormState> get formKey => _formKey;
  late final GlobalKey<FormState> _formKey;

  final AuthService _authService = AuthService();
  final RecaptchaService _recaptchaService = RecaptchaService();
  

  @override
  void onInit() {
    super.onInit();
    _formKey = GlobalKey<FormState>(debugLabel: 'LoginForm_${DateTime.now().millisecondsSinceEpoch}');
    ClarityService.to.trackScreenView(ClarityConfig.screenLogin);
  }
  
  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }
  
  void toggleInputType() {
    final from = isEmailInput.value ? 'email' : 'mobile';
    isEmailInput.value = !isEmailInput.value;
    final to = isEmailInput.value ? 'email' : 'mobile';
    emailController.clear();
    
    Logger.d('Input type toggled to: $to');
    
    // Analytics
    AnalyticsService.to.logEvent('toggle_input_type', parameters: {
      'from': from,
      'to': to,
    });
    ClarityService.to.trackUserAction(ClarityConfig.actionToggleInputType, properties: {
      'from': from,
      'to': to,
    });
  }

  void selectCountry(CountryCode country) {
    selectedCountry.value = country;
    Logger.d('Country selected: ${country.name} (${country.dialCode})');
    
    // Analytics
    AnalyticsService.to.logEvent('country_code_changed_login', parameters: {
      'country_code': country.dialCode,
      'country_name': country.name,
    });
    ClarityService.to.trackUserAction(ClarityConfig.actionSelectCountry, properties: {
      'country_name': country.name,
      'country_code': country.dialCode,
    });
  }
  
  Future<void> sendOtp() async {
    // Validate form first
    if (!_formKey.currentState!.validate()) {
      ClarityService.to.trackUserAction(ClarityConfig.actionSendOtp, properties: {'status': 'validation_failed'});
      return;
    }
    
    try {
      isLoading.value = true;
      final inputValue = emailController.text.trim();
      
      // Analytics
      AnalyticsService.to.logEvent('send_otp_login', parameters: {
        'input_type': isEmailInput.value ? 'email' : 'mobile',
      });
      ClarityService.to.trackUserAction(ClarityConfig.actionSendOtp, properties: {
        'input_type': isEmailInput.value ? 'email' : 'mobile',
        'country_code': selectedCountry.value.dialCode,
        'status': 'attempt'
      });
      
      final reCaptchaToken = await _recaptchaService.generateLoginToken();
      print('reCAPTCHA Token: $reCaptchaToken');
      Logger.d('reCAPTCHA Token: $reCaptchaToken');
      final platform = Platform.isAndroid ? 'android' : 'ios';

      Logger.d('Making login API call with ${isEmailInput.value ? 'email: $inputValue' : 'mobileNo: $inputValue'}');
      final loginResponse = await _authService.login(
        mobileNo: isEmailInput.value ? null : inputValue,
        email: isEmailInput.value ? inputValue : null,
        reCaptchaToken: reCaptchaToken,
        platform: platform,
      );

      if (loginResponse.success) {
        Logger.d('Login API call successful');
        
        ClarityService.to.trackAuthEvent(ClarityConfig.eventOtpSent, properties: {
          'input_type': isEmailInput.value ? 'email' : 'mobile',
        });

        if (isEmailInput.value) {
          ClarityService.to.trackNavigation(ClarityConfig.screenLogin, ClarityConfig.screenEmailVerification);
          Get.toNamed('/email-verification', arguments: {
            'email': inputValue,
            'flow': 'login'
          });
        } else {
          ClarityService.to.trackNavigation(ClarityConfig.screenLogin, ClarityConfig.screenMobileVerification);
          Get.toNamed('/mobile-verification', arguments: {
            'mobileNo': inputValue,
            'countryCode': selectedCountry.value.dialCode ?? "",
            'flow': 'login'
          });
        }
      } else {
        Logger.w('Login API call failed: ${loginResponse.error}');
        ClarityService.to.trackAuthEvent(ClarityConfig.eventOtpFailed, properties: {
          'error': loginResponse.error,
          'input_type': isEmailInput.value ? 'email' : 'mobile',
        });
        final errorMessage = loginResponse.error.isNotEmpty
            ? loginResponse.error 
            : 'Login failed. Please try again.';
        _showErrorToast(errorMessage);
      }
      
    } catch (e) {
      final errorMessage = ApiErrorHandler.handleError(e);
      ClarityService.to.trackError(ClarityConfig.errorApi, errorMessage, properties: {
        'input_type': isEmailInput.value ? 'email' : 'mobile',
        'action': 'send_otp'
      });
      _showErrorToast(errorMessage);
    } finally {
      isLoading.value = false;
    }
  }
  
  bool _isValidInput() {
    final input = emailController.text.trim();
    
    if (isEmailInput.value) {
      return GetUtils.isEmail(input);
    } else {
      final fullNumber = '${selectedCountry.value.dialCode}$input';
      return GetUtils.isPhoneNumber(fullNumber);
    }
  }
  
  void navigateToSignUp() {
    Logger.d('Navigate to Sign Up');
    
    // Analytics
    AnalyticsService.to.logEvent('navigate_to_signup_from_login');
    ClarityService.to.trackNavigation(ClarityConfig.screenLogin, ClarityConfig.screenRegister);
    
    Get.toNamed('/register');
  }
  
  void _showErrorToast(String message) {
    ToastService.error(message);
  }
  
  String? validateEmailOrPhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return isEmailInput.value ? Tr.emailRequired : Tr.phoneRequired;
    }
    
    if (isEmailInput.value) {
      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (!emailRegex.hasMatch(value.trim())) {
        return 'Please enter a valid email address';
      }
    } else {
      if (value.trim().length != 10) {
        return 'Phone number must be 10 digits';
      }
      if (!RegExp(r'^[0-9]+$').hasMatch(value.trim())) {
        return 'Phone number must contain only digits';
      }
    }
    return null;
  }
}
