import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/translation_helper.dart';
import '../../../../core/utils/status_bar_util.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../controllers/enter_wifi_password_controller.dart';

class EnterWifiPasswordView extends GetView<EnterWifiPasswordController> {
  const EnterWifiPasswordView({super.key});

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
              const SizedBox(height: 20),
              _buildHeader(),
              const SizedBox(height: 16),
              _buildConnectToText(),
              const SizedBox(height: 40),
              _buildPasswordLabel(),
              const SizedBox(height: 8),
              _buildPasswordField(),
              const Spacer(),
              _buildBottomButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Center(
      child: Text(
        Tr.enterWifiPassword,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildConnectToText() {
    final String ssid = (Get.arguments as Map?)?['ssid'] ?? '';
    return Center(
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '${Tr.connectTo} ',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
            TextSpan(
              text: '”$ssid”',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
            const TextSpan(
              text: ' it',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordLabel() {
    return Text(
      Tr.enterYourPassword,
      style: const TextStyle(
        fontSize: 14,
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w400,
      ),
    );
  }

  Widget _buildPasswordField() {
    return Obx(
      () => CustomTextField(
        controller: controller.passwordController,
        obscureText: !controller.showPassword.value,
        borderRadius: AppConstants.extraLargeRadius,
        fillColor: AppColors.white,
        borderColor: AppColors.border,
        focusedBorderColor: AppColors.primary,
        suffixIcon: IconButton(
          onPressed: controller.toggleShowPassword,
          icon: Icon(
            controller.showPassword.value
                ? Icons.visibility_off
                : Icons.visibility,
            color: AppColors.grey,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomButtons() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              onPressed: controller.onCancel,
              child: Text(
                Tr.cancel,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: SizedBox(
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              onPressed: controller.onDone,
              child: Text(
                Tr.done,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
