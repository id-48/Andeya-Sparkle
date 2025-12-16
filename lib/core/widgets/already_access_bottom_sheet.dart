import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/app_colors.dart';
import '../utils/translation_helper.dart';
import '../services/analytics_service.dart';
import '../services/clarity_service.dart';
import '../../features/share_device/presentation/controllers/share_device_controller.dart';

class AlreadyAccessBottomSheet {
  static void show(BuildContext context, ContactModel contact, String customerId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return AlreadyAccessBottomSheetContent(contact: contact, customerId: customerId);
      },
    );
  }
}

class AlreadyAccessBottomSheetContent extends StatelessWidget {
  final ContactModel contact;
  final String customerId;

  const AlreadyAccessBottomSheetContent({
    super.key,
    required this.contact,
    required this.customerId,
  });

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
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 24,
      ),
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
          const SizedBox(height: 24),
          
          // Icon
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.open_in_new,
              color: AppColors.white,
              size: 32,
            ),
          ),
          const SizedBox(height: 24),
          
          // Title
          Text(
            Tr.alreadyHaveAccess,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          
          // Message
          Text(
            Tr.shareDeviceAccessMessage,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 32),
          
          // Action button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                AnalyticsService.to.logEvent('already_access_bottom_sheet_share_clicked');
                ClarityService.to.trackEvent('already_access_bottom_sheet_share_clicked');
                _onSharePressed(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                Tr.share,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
          
          // Add bottom padding for safe area
          SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
        ],
      ),
    );
  }

  void _onSharePressed(BuildContext context) {
    // Close the bottom sheet
    Get.back();
    
    // Call share device with customer
    final controller = Get.find<ShareDeviceController>();
    controller.shareDeviceWithCustomer(customerId);
  }
}
