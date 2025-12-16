import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../core/utils/translation_helper.dart';
import '../../../../core/utils/status_bar_util.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/clarity_service.dart';
import '../controllers/ble_device_connected_controller.dart';

class BLEDeviceConnectedView extends GetView<BLEDeviceConnectedController> {
  const BLEDeviceConnectedView({super.key});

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
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 60),
              _buildHeader(),
              const SizedBox(height: 16),
              _buildSubtitle(),
              const Spacer(),
              _buildSuccessIcon(context),
              const Spacer(),
              _buildNextButton(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Obx(
      () => Center(
        child: Text(
          controller.isError.value
              ? Tr.deviceNotConnected
              : Tr.deviceSuccessfullyConnected,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildSubtitle() {
    return Obx(
      () => Center(
        child: Text(
          controller.isError.value
              ? controller.errorMessage.value
              : Tr.deviceSuccessfullyConnectedSubtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: controller.isError.value
                ? AppColors.error
                : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessIcon(BuildContext context) {
    print("controller.isError.value::: ${controller.isError.value.toString()}");
    return SvgPicture.asset(
      controller.isError.value  ? AppImages.deviceNotConnected : AppImages.devicesConnected,
      fit: BoxFit.cover,
      height: MediaQuery.sizeOf(context).height * 0.25,
      width: MediaQuery.sizeOf(context).width,
    );
  }

  Widget _buildNextButton() {
    return Obx(
      () => SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          onPressed: () {
            if (controller.isError.value) {
              AnalyticsService.to.logEvent('ble_device_connected_retry');
              ClarityService.to.trackEvent('ble_device_connected_retry');
            } else {
              AnalyticsService.to.logEvent('ble_device_connected_next');
              ClarityService.to.trackEvent('ble_device_connected_next');
            }
            controller.onNext();
          },
          child: Text(
            controller.isError.value ? Tr.retry : Tr.next,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
