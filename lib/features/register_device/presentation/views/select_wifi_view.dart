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
import '../controllers/select_wifi_controller.dart';
import '../widgets/wifi_list_shimmer.dart';

class SelectWifiView extends GetView<SelectWifiController> {
  const SelectWifiView({super.key});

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
              const SizedBox(height: 50),
              _buildRouterIllustration(),
              const SizedBox(height: 50),
              _buildWifiListHeader(),
              const SizedBox(height: 16),
              Expanded(
                child: _buildWifiList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Center(
      child: Text(
        Tr.selectWifi,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildRouterIllustration() {
    return Center(
      child: SvgPicture.asset(AppImages.selectWifi,height: 100,width: 100)
    );
  }

  Widget _buildWifiListHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          Tr.availableWifiConnections,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        InkWell(
          onTap: () {
            AnalyticsService.to.logEvent('wifi_refresh_clicked');
            ClarityService.to.trackEvent('wifi_refresh_clicked');
            controller.refreshWifiList();
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                AppImages.reload,
                width: 24,
                height: 24,
                colorFilter: const ColorFilter.mode(
                  AppColors.primary,
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                Tr.refresh,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWifiList() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const WifiListShimmer();
      }
      
      if (controller.errorMessage.value.isNotEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.wifi_off,
                size: 48,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 16),
              Text(
                controller.errorMessage.value,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => controller.refreshWifiList(),
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      }
      
      if (controller.wifiNetworks.isEmpty) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.wifi_off,
                size: 48,
                color: AppColors.textSecondary,
              ),
              SizedBox(height: 16),
              Text(
                'No WiFi networks found',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        );
      }
      
      return ListView.separated(
        itemCount: controller.wifiNetworks.length,
        separatorBuilder: (context, index) => const Divider(
          height: 1,
          color: AppColors.border,
        ),
        itemBuilder: (context, index) {
          final wifi = controller.wifiNetworks[index];
          final isSelected = controller.selectedWifiIndex.value == index;
          
          return _buildWifiItem(
            wifi: wifi,
            isSelected: isSelected,
            onTap: () => controller.selectWifi(index),
          );
        },
      );
    });
  }

  Widget _buildWifiItem({
    required WifiNetwork wifi,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.border.withValues(alpha: 0.3) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Stack(
              children: [
                SvgPicture.asset(
                  AppImages.wifi,
                  width: 24,
                  height: 24,
                  colorFilter: const ColorFilter.mode(
                    AppColors.primary,
                    BlendMode.srcIn,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                wifi.name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WifiNetwork {
  final int index;
  final String name;
  final bool isSecured;
  final int signalStrength;
  final int frequency;

  WifiNetwork({
    required this.index,
    required this.name,
    required this.isSecured,
    this.signalStrength = 0,
    this.frequency = 0,
  });
}

