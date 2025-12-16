import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/utils/translation_helper.dart';
import '../../../../core/utils/status_bar_util.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/clarity_service.dart';
import '../controllers/register_device_controller.dart';

class RegisterDeviceView extends GetView<RegisterDeviceController> {
  const RegisterDeviceView({super.key});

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
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 35),
                _buildHeader(),
                const SizedBox(height: 35),
                _buildIllustration(context),
                const SizedBox(height: 24),
                _buildDeviceNameField(),
                const SizedBox(height: 16),
                _buildSerialNumberField(),
                const SizedBox(height: 12),
                _buildScanLink(),
                const SizedBox(height: 24),
                _buildContinueButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              Tr.registerDeviceTitle,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          Tr.registerDeviceSubtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildIllustration(BuildContext context) {
    return Center(
      child: SvgPicture.asset(
        AppImages.registerDevice,
        height: MediaQuery.sizeOf(context).height *0.25,
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildDeviceNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          Tr.deviceName,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        CustomTextField(
          controller: controller.deviceNameController,
          hintText: Tr.enterDeviceName,
          borderRadius: AppConstants.extraLargeRadius,
          fillColor: AppColors.white,
          borderColor: AppColors.border.withOpacity(0.5),
          focusedBorderColor: AppColors.primary,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildSerialNumberField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          Tr.serialNumber,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        CustomTextField(
          controller: controller.serialNumberController,
          hintText: Tr.enterSerialNumber,
          borderRadius: 16,
          fillColor: AppColors.white,
          borderColor: AppColors.border.withOpacity(0.5),
          focusedBorderColor: AppColors.primary,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildScanLink() {
    return Center(
      child: Column(
        children: [
          Text(
            Tr.or,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: () async {
              AnalyticsService.to.logEvent('scan_qr_clicked');
              ClarityService.to.trackEvent('scan_qr_clicked');
              final result = await Get.toNamed('/scan-qr');
              if (result != null && result is String && result.isNotEmpty) {
                controller.serialNumberController.text = result;
              }
            },
            child: Text(
              Tr.scanSerialNumberQrCode,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildContinueButton() {
    return SizedBox(
      width: double.infinity,
      child: Obx(() => ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            onPressed: controller.isSubmitting.value
                ? null
                : () {
                    AnalyticsService.to.logEvent('register_device_continue');
                    ClarityService.to.trackEvent('register_device_continue');
                    controller.onContinue();
                  },
            child: Text(
              Tr.continues,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          )),
    );
  }
}


