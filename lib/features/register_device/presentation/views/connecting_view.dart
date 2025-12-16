import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../core/utils/translation_helper.dart';
import '../../../../core/utils/status_bar_util.dart';
import '../controllers/connecting_controller.dart';

class ConnectingView extends GetView<ConnectingController> {
  const ConnectingView({super.key});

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
              _buildAnimatedHourglass(),
              const Spacer(),
              _buildStatusList(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Center(
      child: Text(
        Tr.connecting,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildSubtitle() {
    return Center(
      child: Text(
        Tr.connectingSubtitle,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildAnimatedHourglass() {
    return SizedBox(
      width: 280,
      height: 280,
      child: Lottie.asset(
        AppImages.connecting,
        fit: BoxFit.contain,
        repeat: true,
        animate: true,
      ),
    );
  }

  Widget _buildStatusList() {
    return Obx(() => Column(
          children: [
            _buildStatusItem(
              text: Tr.wifiConnected,
              isCompleted: controller.isWifiConnected.value,
            ),
            const SizedBox(height: 16),
            _buildStatusItem(
              text: Tr.provisioningStarted,
              isCompleted: controller.isProvisioningStarted.value,
            ),
            const SizedBox(height: 16),
            _buildStatusItem(
              text: Tr.provisioningSuccessful,
              isCompleted: controller.isProvisioningSuccessful.value,
            ),
          ],
        ));
  }

  Widget _buildStatusItem({
    required String text,
    required bool isCompleted,
  }) {
    return Row(
      children: [
        SvgPicture.asset(
          isCompleted ? AppImages.greenCheck : AppImages.greyCheck,
          width: 24,
          height: 24,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: isCompleted
                  ? AppColors.textPrimary
                  : AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

