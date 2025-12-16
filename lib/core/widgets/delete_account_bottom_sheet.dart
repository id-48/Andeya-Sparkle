import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../constants/app_images.dart';
import '../utils/translation_helper.dart';
import '../services/analytics_service.dart';
import '../services/clarity_service.dart';
import 'verify_identity_dialog.dart';

class DeleteAccountBottomSheet {
  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return const DeleteAccountBottomSheetContent();
      },
    );
  }
}

class DeleteAccountBottomSheetContent extends StatelessWidget {
  const DeleteAccountBottomSheetContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.textSecondary.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: AppConstants.largePadding),

          // Icon
          _buildDeleteAccountIcon(),
          const SizedBox(height: AppConstants.largePadding),

          // Title
          Text(
            Tr.deleteAccountPermanently,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),

          // Message
          Text(
            Tr.deleteAccountMessage,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppConstants.extraLargePadding),

          // Action buttons
          Row(
            children: [
              // Cancel button
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    border: Border.all(color: AppColors.border, width: 1),
                    borderRadius: BorderRadius.circular(
                      AppConstants.defaultRadius,
                    ),
                  ),
                  child: TextButton(
                    onPressed: () {
                      AnalyticsService.to.logEvent(
                        'delete_account_bottom_sheet_cancel_clicked',
                      );
                      ClarityService.to.trackEvent(
                        'delete_account_bottom_sheet_cancel_clicked',
                      );
                      Get.back();
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppConstants.defaultRadius,
                        ),
                      ),
                    ),
                    child: Text(
                      Tr.cancel,
                      style: const TextStyle(
                        fontSize: AppConstants.defaultFontSize,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppConstants.defaultPadding),

              // Continue button
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(
                      AppConstants.defaultRadius,
                    ),
                  ),
                  child: TextButton(
                    onPressed: () {
                      AnalyticsService.to.logEvent(
                        'delete_account_bottom_sheet_continue_clicked',
                      );
                      ClarityService.to.trackEvent(
                        'delete_account_bottom_sheet_continue_clicked',
                      );
                      _onContinuePressed(context);
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppConstants.defaultRadius,
                        ),
                      ),
                    ),
                    child: Text(
                      Tr.continues,
                      style: const TextStyle(
                        fontSize: AppConstants.defaultFontSize,
                        fontWeight: FontWeight.w500,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Add bottom padding for safe area
          SizedBox(
            height:
                MediaQuery.of(context).padding.bottom +
                AppConstants.defaultPadding,
          ),
        ],
      ),
    );
  }

  Widget _buildDeleteAccountIcon() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.red.withValues(alpha: 0.1),
          ),
        ),
        Container(
          width: 60,
          height: 60,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.red,
          ),
        ),
        SvgPicture.asset(
          AppImages.trash,
          color: AppColors.white,
          fit: BoxFit.contain,
          height: 30,
          width: 30,
        ),
      ],
    );
  }

  void _onContinuePressed(BuildContext context) {
    // Close the bottom sheet
    Get.back();

    // Show verify identity dialog
    VerifyIdentityDialog.show(context);
  }
}
