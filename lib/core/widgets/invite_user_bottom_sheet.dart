import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../features/profile/presentation/controllers/profile_controller.dart';
import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../utils/translation_helper.dart';
import '../services/analytics_service.dart';
import '../services/clarity_service.dart';
import '../../features/share_device/presentation/controllers/share_device_controller.dart';

class InviteUserBottomSheet {
  static void show(BuildContext context, ContactModel contact) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return InviteUserBottomSheetContent(contact: contact);
      },
    );
  }
}

class InviteUserBottomSheetContent extends StatelessWidget {
  final ContactModel contact;

  const InviteUserBottomSheetContent({super.key, required this.contact});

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
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_add_alt_1,
              color: AppColors.white,
              size: 32,
            ),
          ),
          const SizedBox(height: AppConstants.largePadding),

          // Title
          Text(
            Tr.inviteUser,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),

          // Message
          Text(
            Tr.inviteUserMessage
                .replaceAll('{name}', contact.name)
                .replaceAll('{phone}', contact.phoneNumber),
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
                        'invite_user_bottom_sheet_cancel_clicked',
                      );
                      ClarityService.to.trackEvent(
                        'invite_user_bottom_sheet_cancel_clicked',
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

              // Invite button
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(
                      AppConstants.defaultRadius,
                    ),
                  ),
                  child: TextButton(
                    onPressed: () {
                      AnalyticsService.to.logEvent(
                        'invite_user_bottom_sheet_invite_clicked',
                      );
                      ClarityService.to.trackEvent(
                        'invite_user_bottom_sheet_invite_clicked',
                      );
                      _onInvitePressed(context);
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
                      Tr.invite,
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

  void _onInvitePressed(BuildContext context) async {
    Get.back();
    await _shareAppWithContact();
  }

  Future<void> _shareAppWithContact() async {
    try {
      final profileController = Get.find<ProfileController>();
      final customer = profileController.customer.value;

      String currentUserName = 'User';
      if (customer != null) {
        currentUserName = '${customer.firstName} ${customer.lastName}';
      }

      String appUrl;
      if (Platform.isAndroid) {
        appUrl = "https://play.google.com/store/apps/details?id=com.anedya.sparkle";
      } else if (Platform.isIOS) {
        appUrl = "AppConstants.iosAppUrl";
      } else {
        appUrl = "https://play.google.com/store/apps/details?id=com.anedya.sparkle";
      }

      String message =
          '$currentUserName invited you to Andeya system.\n\n$appUrl';
      await SharePlus.instance.share(ShareParams(text: message));
    } catch (e) {}
  }
}
