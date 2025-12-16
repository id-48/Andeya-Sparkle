import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../core/utils/translation_helper.dart';
import '../../../../core/utils/status_bar_util.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/clarity_service.dart';
import '../controllers/filter_settings_controller.dart';

class FilterSettingsView extends GetView<FilterSettingsController> {
  const FilterSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    StatusBarUtil.setStatusBarStyle();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.defaultPadding,
            vertical: AppConstants.defaultPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 24),
              _buildDeviceCard(context),
              const SizedBox(height: 32),
              _buildActionButtons(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: () {
            AnalyticsService.to.logEvent('filter_settings_back_clicked');
            ClarityService.to.trackEvent('filter_settings_back_clicked');
            controller.onBackPressed();
          },
          child: const Icon(
            Icons.arrow_back_ios,
            color: AppColors.textPrimary,
            size: 24,
          ),
        ),
        const SizedBox(width: AppConstants.defaultPadding),
        Text(
          Tr.deviceSetting,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildDeviceCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.extraLargeRadius),
        border: Border.all(color: AppColors.border.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: AppColors.border.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
             InkWell(
               onTap: () {
                 AnalyticsService.to.logEvent('filter_settings_share_clicked');
                 ClarityService.to.trackEvent('filter_settings_share_clicked');
                 controller.onSharePressed();
               },
               child: Align(
                 alignment: AlignmentGeometry.topRight,
                 child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.share,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
               ),
             ),



          Transform.translate(
            offset: Offset(0, -MediaQuery.of(context).size.height * 0.04),
            child: Center(
              child: Image.asset(
                AppImages.filter,
                scale: 4,
              ),
            ),
          ),

          Transform.translate(
            offset: Offset(0, -MediaQuery.of(context).size.height * 0.04),
            child: Center(
              child: Obx(() => Text(
                controller.deviceName.value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              )),
            ),
          ),

          Transform.translate(
            offset: Offset(0, -MediaQuery.of(context).size.height * 0.02),

            child: Center(
              child: Obx(() => Text(
                controller.deviceModel.value,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              )),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              AnalyticsService.to.logEvent('filter_settings_reconnect_wifi_clicked');
              ClarityService.to.trackEvent('filter_settings_reconnect_wifi_clicked');
              controller.onReconnectWifi();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              elevation: 0,
            ),
            icon: const Icon(
              Icons.wifi,
              size: 20,
              color: AppColors.white,
            ),
            label: Text(
              Tr.reconnectWifi,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              AnalyticsService.to.logEvent('filter_settings_unpair_device_clicked');
              ClarityService.to.trackEvent('filter_settings_unpair_device_clicked');
              controller.onUnpairDevice();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.buttonRedColor,
              foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              elevation: 0,
            ),
            child: Text(
              Tr.unpairDevice,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

}
