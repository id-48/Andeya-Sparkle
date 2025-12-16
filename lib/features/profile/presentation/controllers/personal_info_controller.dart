import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/clarity_config.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/services/clarity_service.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/toast_service.dart';
import '../../../../core/utils/api_error_handler.dart';
import '../widgets/update_phone_number_dialog.dart';
import '../widgets/update_email_dialog.dart';
import 'profile_controller.dart';
import '../../../../core/models/auth/profile/customer.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';


class PersonalInfoController extends GetxController {
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  final RxBool isSaving = false.obs;
  final RxBool isSendingOtp = false.obs;
  final Rx<File?> avatarFile = Rx<File?>(null);

  final RxString selectedCountryCode = '+91'.obs;
  final RxString selectedCountryFlag = '🇮🇳'.obs;
  
  // Track if phone/email has been updated from original value
  final RxBool isPhoneUpdated = false.obs;
  final RxBool isEmailUpdated = false.obs;

  final AuthService _authService = AuthService();

  GlobalKey<FormState> get formKey => _formKey;
  late final GlobalKey<FormState> _formKey;
  
  // Store the ever worker to dispose it later
  Worker? _profileUpdateWorker;

  @override
  void onInit() {
    super.onInit();
    _formKey = GlobalKey<FormState>(debugLabel: 'PersonalInfoForm_${DateTime.now().millisecondsSinceEpoch}');

    ClarityService.to.trackScreenView(ClarityConfig.screenPersonalInfo);
    Logger.i('PersonalInfoController initialized');

    // Refresh profile data from API before prefilling
    _refreshAndPrefillProfile();
    _listenToProfileUpdates();
  }

  String _getFileExtension(String filePath) {
    try {
      final extension = filePath.split('.').last.toLowerCase();
      // Validate that it's a supported image format
      if (['png', 'jpg', 'jpeg'].contains(extension)) {
        return extension;
      } else {
        Logger.w('Unsupported image format: $extension, defaulting to jpg');
        return 'jpg'; // Default fallback
      }
    } catch (e) {
      Logger.w('Error getting file extension: $e, defaulting to jpg');
      return 'jpg'; // Default fallback
    }
  }

  void onChangeNumber() {
    // Reset phone updated flag
    checkPhoneUpdated();
    
    // Set up listener to check phone updates
    phoneController.addListener(checkPhoneUpdated);
    
    if (Get.context != null) {
      Get.dialog(const UpdatePhoneNumberDialog(), barrierDismissible: false).then((_) {
        // Remove listener when dialog closes
        phoneController.removeListener(checkPhoneUpdated);
      });
    }
  }
  
  void checkPhoneUpdated() {
    try {
      final ProfileController profileController = Get.find<ProfileController>();
      final currentCustomer = profileController.customer.value;
      if (currentCustomer != null) {
        final currentMobileNo = currentCustomer.mobileNo;
        final currentCountryCode = currentCustomer.countryCode.startsWith('+')
            ? currentCustomer.countryCode
            : '+${currentCustomer.countryCode}';
        
        final newMobileNo = phoneController.text.trim();
        final newCountryCode = selectedCountryCode.value;
        
        // Check if phone or country code has changed
        isPhoneUpdated.value = (currentMobileNo != newMobileNo || currentCountryCode != newCountryCode);
      } else {
        isPhoneUpdated.value = false;
      }
    } catch (e) {
      isPhoneUpdated.value = false;
    }
  }

  void _refreshAndPrefillProfile() {
    try {
      final ProfileController profileController = Get.find<ProfileController>();
      
      // First, prefill with existing data (if available)
      final Customer? customer = profileController.customer.value;
      if (customer != null) {
        _applyCustomerToFields(customer);
      }
      
      // Defer the API call until after the current build is complete
      // This prevents "setState() or markNeedsBuild() called during build" error
      Future.microtask(() {
        Logger.d('Triggering profile refresh to fetch fresh data from API');
        profileController.refreshProfile();
      });
    } catch (e) {
      Logger.w('ProfileController not found when pre-filling personal info: $e');
    }
  }

  void _prefillFromProfile() {
    try {
      final ProfileController profileController = Get.find<ProfileController>();
      final Customer? customer = profileController.customer.value;
      if (customer != null) {
        _applyCustomerToFields(customer);
      }
    } catch (e) {
      Logger.w('ProfileController not found when pre-filling personal info');
    }
  }

  void _listenToProfileUpdates() {
    try {
      final ProfileController profileController = Get.find<ProfileController>();
      _profileUpdateWorker = ever<Customer?>(profileController.customer, (customer) {
        if (customer != null && !isClosed) {
          _applyCustomerToFields(customer);
        }
      });
    } catch (e) {
    }
  }

  void _applyCustomerToFields(Customer customer) {
    // Check if controller is still active before updating fields
    if (isClosed) return;
    
    try {
      firstNameController.text = customer.firstName;
      lastNameController.text = customer.lastName;
      phoneController.text = customer.mobileNo;
      emailController.text = customer.email ?? '';
      selectedCountryCode.value = customer.countryCode.startsWith('+')
          ? customer.countryCode
          : '+${customer.countryCode}';
    } catch (e) {
      // Controller might be disposed, ignore the error
      Logger.w('Error applying customer fields: $e');
    }
  }

  void onChangeEmail() {
    Logger.d('Change Email tapped');
    
    // Reset email updated flag
    checkEmailUpdated();
    
    // Set up listener to check email updates
    emailController.addListener(checkEmailUpdated);
    
    if (Get.context != null) {
      Get.dialog(const UpdateEmailDialog(), barrierDismissible: false).then((_) {
        // Remove listener when dialog closes
        emailController.removeListener(checkEmailUpdated);
      });
    }
  }
  
  void checkEmailUpdated() {
    try {
      final ProfileController profileController = Get.find<ProfileController>();
      final currentCustomer = profileController.customer.value;
      if (currentCustomer != null) {
        final currentEmail = currentCustomer.email ?? '';
        final newEmail = emailController.text.trim();
        
        // Check if email has changed
        isEmailUpdated.value = (currentEmail != newEmail);
      } else {
        isEmailUpdated.value = false;
      }
    } catch (e) {
      isEmailUpdated.value = false;
    }
  }

  Future<void> onSave() async {
    if (isSaving.value) return;
    

    try {
      isSaving.value = true;
      Logger.d('Saving personal info');
      
      // Convert image to base64 if present
      String? imageBase64;
      if (avatarFile.value != null) {
        imageBase64 = await _convertImageToBase64(avatarFile.value!);
        Logger.d('Image converted to base64');
      }
      
      // Get current customer data for comparison
      String? currentFirstName;
      String? currentLastName;
      String? currentEmail;
      String? currentMobileNo;
      String? currentCountryCode;
      
      try {
        final ProfileController profileController = Get.find<ProfileController>();
        final currentCustomer = profileController.customer.value;
        if (currentCustomer != null) {
          currentFirstName = currentCustomer.firstName;
          currentLastName = currentCustomer.lastName;
          currentEmail = currentCustomer.email;
          currentMobileNo = currentCustomer.mobileNo;
          currentCountryCode = currentCustomer.countryCode;
        }
      } catch (e) {
        Logger.w('Could not get current customer data: $e');
      }
      
      // Remove '+' from country code for API
      final countryCodeWithoutPlus = selectedCountryCode.value.replaceAll('+', '');
      
      // Prepare request data with only changed fields
      final requestData = <String, dynamic>{};
      
      final newFirstName = firstNameController.text.trim();
      final newLastName = lastNameController.text.trim();
      final newEmail = emailController.text.trim();
      final newMobileNo = phoneController.text.trim();
      
      // Only include fields that have changed
      if (currentFirstName == null || currentFirstName != newFirstName) {
        requestData['firstName'] = newFirstName;
      }
      if (currentLastName == null || currentLastName != newLastName) {
        requestData['lastName'] = newLastName;
      }
      if (currentEmail != newEmail) {
        requestData['email'] = newEmail;
      }
      if (currentMobileNo != newMobileNo) {
        requestData['mobileNo'] = newMobileNo;
      }
      if (currentCountryCode != countryCodeWithoutPlus) {
        requestData['countryCode'] = countryCodeWithoutPlus;
      }
      if (imageBase64 != null && imageBase64.isNotEmpty) {
        requestData['image'] = imageBase64;
        // Add image extension
        if (avatarFile.value != null) {
          final extension = _getFileExtension(avatarFile.value!.path);
          requestData['ext'] = extension;
          Logger.d('Adding image extension to request: $extension');
        }
      }
      
      // Call update customer API with only changed fields
      final response = await _authService.updateCustomerWithFields(requestData);
      
      if (response['success'] == true) {
        Logger.d('Customer profile updated successfully');
        
        // Update ProfileController if available
        try {
          final ProfileController profileController = Get.find<ProfileController>();
          profileController.refreshProfile();
        } catch (e) {
          Logger.w('Could not refresh profile after update: $e');
        }
        
        // Navigate to home screen
        Get.offAllNamed('/main');
      } else {
        final error = response['error'] ?? 'Failed to update profile';
        ToastService.error(error);
      }
    } catch (e, st) {
      Logger.e('Error saving personal info', error: e, stackTrace: st);
      final errorMessage = ApiErrorHandler.handleError(e);
      ToastService.error(errorMessage);
    } finally {
      isSaving.value = false;
    }
  }
  
  Future<String?> _convertImageToBase64(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      return base64Encode(bytes);
    } catch (e, st) {
      Logger.e('Error converting image to base64', error: e, stackTrace: st);
      return null;
    }
  }

  Future<void> onSendOtp() async {
    if (isSendingOtp.value) return;

    // Validate mobile number is exactly 10 digits
    final mobileNo = phoneController.text.trim();
    if (mobileNo.isEmpty) {
      ToastService.error('Please enter mobile number');
      return;
    }

    if (mobileNo.length != 10) {
      ToastService.error('Mobile number must be 10 digits');
      return;
    }

    // Validate mobile number contains only digits
    if (!RegExp(r'^[0-9]+$').hasMatch(mobileNo)) {
      ToastService.error('Mobile number must contain only digits');
      return;
    }

    // Check if the mobile number has been updated
    if (!isPhoneUpdated.value) {
      return; // Button should be disabled, but just in case
    }

    try {
      isSendingOtp.value = true;
      Logger.d('Sending update verification OTP for mobile: $mobileNo');

      // Remove '+' from country code for API
      final countryCodeWithoutPlus = selectedCountryCode.value.replaceAll('+', '');
      
      final response = await _authService.sendUpdateVerificationOtp(
        mobileNo: mobileNo,
        countryCode: countryCodeWithoutPlus,
      );

      if (response['success'] == true) {
        Logger.d('OTP sent successfully, navigating to mobile verification');
        
        // Close the dialog
        Get.back();
        
        // Navigate to mobile verification screen and wait for result
        final result = await Get.toNamed('/mobile-verification', arguments: {
          'mobileNo': mobileNo,
          'countryCode': selectedCountryCode.value,
          'flow': 'profile',
        });

        // Handle result from mobile verification
        if (result != null && result is Map<String, dynamic>) {
          final updatedMobileNo = result['mobileNo'] as String?;
          final updatedCountryCode = result['countryCode'] as String?;
          
          if (updatedMobileNo != null && updatedCountryCode != null) {
            Logger.d('Mobile verification successful: $updatedMobileNo with country code: $updatedCountryCode');
            phoneController.text = updatedMobileNo;
            selectedCountryCode.value = updatedCountryCode;
            Logger.d('Mobile number updated in text fields - will be saved on final submit');
          }
        }
      } else {
        final error = response['error'] ?? 'Failed to send OTP';
        ToastService.error(error);
      }
    } catch (e, st) {
      Logger.e('Error sending update verification OTP', error: e, stackTrace: st);
      final errorMessage = ApiErrorHandler.handleError(e);
      ToastService.error(errorMessage);
    } finally {
      isSendingOtp.value = false;
    }
  }

  Future<void> onSendEmailOtp() async {
    if (isSendingOtp.value) return;

    // Validate email
    final email = emailController.text.trim();
    if (email.isEmpty) {
      ToastService.error('Please enter email address');
      return;
    }

    if (!GetUtils.isEmail(email)) {
      ToastService.error('Please enter a valid email address');
      return;
    }

    // Check if the email has been updated
    if (!isEmailUpdated.value) {
      return; // Button should be disabled, but just in case
    }

    try {
      isSendingOtp.value = true;
      Logger.d('Sending update verification OTP for email: $email');

      final response = await _authService.sendUpdateVerificationOtpEmail(
        email: email,
      );

      if (response['success'] == true) {
        Logger.d('OTP sent successfully, navigating to email verification');
        
        // Close the dialog
        Get.back();
        
        // Navigate to email verification screen and wait for result
        final result = await Get.toNamed('/email-verification', arguments: {
          'email': email,
          'flow': 'profile',
        });

        // Handle result from email verification
        if (result != null && result is Map<String, dynamic>) {
          final updatedEmail = result['email'] as String?;
          
          if (updatedEmail != null) {
            Logger.d('Email verification successful: $updatedEmail');
            emailController.text = updatedEmail;
            Logger.d('Email updated in text field - will be saved on final submit');
          }
        }
      } else {
        final error = response['error'] ?? 'Failed to send OTP';
        ToastService.error(error);
      }
    } catch (e, st) {
      Logger.e('Error sending update verification OTP for email', error: e, stackTrace: st);
      final errorMessage = ApiErrorHandler.handleError(e);
      ToastService.error(errorMessage);
    } finally {
      isSendingOtp.value = false;
    }
  }

  Future<void> onAvatarTap() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (picked != null) {
        avatarFile.value = File(picked.path);
        Logger.i('Avatar selected: ${picked.path}');
      }
    } catch (e, st) {
      Logger.e('Error picking avatar image', error: e, stackTrace: st);
    }
  }

  String? validateFirstName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'First name is required';
    }
    if (value.trim().length < 2) {
      return 'First name must be at least 2 characters';
    }
    if (value.contains(' ')) {
      return 'Enter valid first name';
    }
    return null;
  }

  String? validateLastName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Last name is required';
    }
    if (value.trim().length < 2) {
      return 'Last name must be at least 2 characters';
    }
    if (value.contains(' ')) {
      return 'Enter valid last name';
    }
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    if (!GetUtils.isEmail(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }


  void onCountryChanged(CountryCode countryCode) {
    final String newCountryCode = countryCode.dialCode ?? '+91';
    final String newCountryFlag = countryCode.flagUri ?? '🇮🇳';

    selectedCountryCode.value = newCountryCode;
    selectedCountryFlag.value = newCountryFlag;

    Logger.d(
      'Country changed to: ${countryCode.name} (${countryCode.dialCode}) - Code: $newCountryCode, Flag: $newCountryFlag',
    );
    Logger.i('Selected country code updated to: ${selectedCountryCode.value}');

    // Check if phone has been updated when country code changes
    checkPhoneUpdated();

    // Trigger form validation to update email field validation
    if (_formKey.currentState != null) {
      _formKey.currentState!.validate();
    }
  }

  @override
  void onClose() {
    // Dispose the profile update worker first
    _profileUpdateWorker?.dispose();
    _profileUpdateWorker = null;
    
    // Refresh profile when leaving PersonalInfo screen
    // This ensures ProfileView shows updated data when user navigates back
    try {
      final ProfileController profileController = Get.find<ProfileController>();
      profileController.refreshProfile();
      Logger.d('Profile refresh triggered on PersonalInfo close');
    } catch (e) {
      Logger.w('Could not refresh profile on close: $e');
    }
    
    firstNameController.dispose();
    lastNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    super.onClose();
  }
}
