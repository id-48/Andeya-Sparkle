import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/status_bar_util.dart';
import '../../../../core/utils/translation_helper.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/clarity_service.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';
import '../controllers/scan_qr_controller.dart';

class ScanQrView extends GetView<ScanQrController> {
  const ScanQrView({super.key});

  @override
  Widget build(BuildContext context) {
    StatusBarUtil.setStatusBarStyle();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 35),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
              child: _buildHeader(),
            ),
            const SizedBox(height: 24),
            // Scanner must live in a non-scrollable, fixed-height widget
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
              child: _buildScanner(context),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: _buildContinueButton(),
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
              Tr.scanQrTitle,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          Tr.scanQrSubtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildScanner(BuildContext context) {
    final double height = MediaQuery.sizeOf(context).height * 0.52;
    return SizedBox(
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: QRView(
          key: controller.qrKey,
          overlay: QrScannerOverlayShape(
            borderColor: AppColors.textPrimary,
            borderRadius: 8,
            borderLength: 40,
            borderWidth: 8,
            cutOutHeight: height * 0.6,
            cutOutWidth: MediaQuery.sizeOf(context).width - (AppConstants.defaultPadding * 2 + 48),
          ),
          onQRViewCreated: controller.onQRViewCreated,
          onPermissionSet: (ctrl, p) => controller.onPermissionSet(context, ctrl, p),
        ),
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
            onPressed: controller.isProcessing.value
                ? null
                : () {
                    AnalyticsService.to.logEvent('scan_qr_continue');
                    ClarityService.to.trackEvent('scan_qr_continue');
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

  Widget _corner() { return const SizedBox(); }
}


