import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../utils/translation_helper.dart';
import '../widgets/custom_text_field.dart';
import '../services/analytics_service.dart';
import '../services/clarity_service.dart';
import '../services/toast_service.dart';
import '../services/auth_service.dart';
import '../../features/profile/presentation/controllers/personal_info_controller.dart';
import '../../features/profile/presentation/controllers/profile_controller.dart';
import '../../features/mobile_verification/presentation/views/mobile_verification_view.dart';

class VerifyIdentityDialog {
  static void show(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const VerifyIdentityDialogContent();
      },
    );
  }
}

class VerifyIdentityDialogContent extends StatelessWidget {
  const VerifyIdentityDialogContent({super.key});

  @override
  Widget build(BuildContext context) {
    final PersonalInfoController controller = Get.find<PersonalInfoController>();

    return Material(
      type: MaterialType.transparency,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppConstants.largePadding),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    Tr.verifyYourIdentity,
                    style: const TextStyle(
                      fontSize: AppConstants.titleHomeSize,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      AnalyticsService.to.logEvent('verify_identity_dialog_closed');
                      ClarityService.to.trackEvent('verify_identity_dialog_closed');
                      Get.back();
                    },
                    child: const Icon(
                      Icons.close,
                      color: AppColors.textSecondary,
                      size: 24,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.largePadding),
              Text(
                Tr.mono,
                style: const TextStyle(
                  fontSize: AppConstants.defaultFontSize,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: AppConstants.smallPadding),
              Obx(
                () => CustomTextField(
                  key: ValueKey('verify_identity_phone_${controller.selectedCountryCode.value}'),
                  controller: controller.phoneController,
                  readOnly: true,
                  hintText: Tr.enterPhoneNumber,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  prefixIcon: CountryCodePicker(
                    onChanged: (countryCode) {
                      AnalyticsService.to.logEvent('country_code_changed_verify_identity', parameters: {
                        'country_code': countryCode.dialCode,
                        'country_name': countryCode.name,
                      });
                      ClarityService.to.trackEvent('country_code_changed_verify_identity', properties: {
                        'country_code': countryCode.dialCode,
                        'country_name': countryCode.name,
                      });
                      controller.onCountryChanged(countryCode);
                    },
                    initialSelection: controller.selectedCountryCode.value,
                    favorite: const ['+91', 'IN'],
                    showCountryOnly: false,
                    showOnlyCountryWhenClosed: false,
                    alignLeft: false,
                    showDropDownButton: true,
                    showFlag: true,
                    hideMainText: true,
                    flagWidth: 30,
                    textStyle: const TextStyle(
                      fontSize: AppConstants.defaultFontSize,
                      color: AppColors.textSecondary,
                    ),
                    dialogTextStyle: const TextStyle(
                      fontSize: AppConstants.defaultFontSize,
                      color: AppColors.textSecondary,
                    ),
                    padding: EdgeInsets.zero,
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.smallPadding),
              Text(
                Tr.enter10DigitMobileNumber,
                style: const TextStyle(
                  fontSize: AppConstants.defaultFontSize,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppConstants.largePadding),
              Obx(
                () => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: controller.isSendingOtp.value
                        ? null 
                        : () {
                            AnalyticsService.to.logEvent('send_otp_verify_identity');
                            ClarityService.to.trackEvent('send_otp_verify_identity');
                            _sendDeleteOtp();
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      elevation: 0,
                      disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: controller.isSendingOtp.value
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                            ),
                          )
                        : Text(
                            Tr.sendOtp,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _sendDeleteOtp() async {
    final PersonalInfoController controller = Get.find<PersonalInfoController>();
    final ProfileController profileController = Get.find<ProfileController>();
    
    try {
      controller.isSendingOtp.value = true;
      
      final authService = AuthService();
      await authService.deleteCustomerOtp();
      
      ToastService.success('OTP sent successfully');
      
      // Get user's mobile number from profile
      final customer = profileController.customer.value;
      final mobileNo = customer?.mobileNo ?? '';
      final countryCode = customer?.countryCode ?? '+91';
      
      // Close dialog and navigate to MobileVerificationView
      Get.back();
      Get.toNamed('/mobile-verification', 
        arguments: {
          'flow': 'delete_account',
          'mobileNo': mobileNo,
          'countryCode': countryCode,
        }
      );
      
    } catch (e) {
      ToastService.error('Failed to send OTP. Please try again.');
    } finally {
      controller.isSendingOtp.value = false;
    }
  }
}
