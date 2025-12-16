import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/translation_helper.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/clarity_service.dart';
import '../controllers/personal_info_controller.dart';

class UpdateEmailDialog extends StatelessWidget {
  const UpdateEmailDialog({super.key});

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
                    Tr.updateEmail,
                    style: const TextStyle(
                      fontSize: AppConstants.titleHomeSize,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      AnalyticsService.to.logEvent('update_email_dialog_closed');
                      ClarityService.to.trackEvent('update_email_dialog_closed');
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
                Tr.email,
                style: const TextStyle(
                  fontSize: AppConstants.defaultFontSize,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: AppConstants.smallPadding),
              CustomTextField(
                controller: controller.emailController,
                hintText: Tr.enterEmail,
                keyboardType: TextInputType.emailAddress,
                validator: controller.validateEmail,
              ),
              const SizedBox(height: AppConstants.extraLargePadding),
              SizedBox(
                width: double.infinity,
                child: Obx(() => ElevatedButton(
                  onPressed: (controller.isSendingOtp.value || !controller.isEmailUpdated.value) 
                      ? null 
                      : () {
                    AnalyticsService.to.logEvent('send_otp_update_email');
                    ClarityService.to.trackEvent('send_otp_update_email');
                    controller.onSendEmailOtp();
                  },
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: controller.isSendingOtp.value
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        )
                      : Text(
                          Tr.sendOtp,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                )),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


