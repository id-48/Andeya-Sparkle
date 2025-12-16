import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/translation_helper.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/clarity_service.dart';
import '../controllers/personal_info_controller.dart';

class UpdatePhoneNumberDialog extends StatelessWidget {
  const UpdatePhoneNumberDialog({super.key});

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
                    Tr.updatePhoneNumber,
                    style: const TextStyle(
                      fontSize: AppConstants.titleHomeSize,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      AnalyticsService.to.logEvent('update_phone_dialog_closed');
                      ClarityService.to.trackEvent('update_phone_dialog_closed');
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
                Tr.phoneNumber,
                style: const TextStyle(
                  fontSize: AppConstants.defaultFontSize,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: AppConstants.smallPadding),
              Obx(
                () => CustomTextField(
                  key: ValueKey('dialog_phone_${controller.selectedCountryCode.value}'),
                  controller: controller.phoneController,
                  hintText: Tr.enterPhoneNumber,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
              prefixIcon: CountryCodePicker(
                onChanged: (countryCode) {
                  AnalyticsService.to.logEvent('country_code_changed_update_phone', parameters: {
                    'country_code': countryCode.dialCode,
                    'country_name': countryCode.name,
                  });
                  ClarityService.to.trackEvent('country_code_changed_update_phone', properties: {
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
                    onPressed: (controller.isSendingOtp.value || !controller.isPhoneUpdated.value)
                        ? null 
                        : () {
                            AnalyticsService.to.logEvent('send_otp_update_phone');
                            ClarityService.to.trackEvent('send_otp_update_phone');
                            controller.onSendOtp();
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0,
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
}


