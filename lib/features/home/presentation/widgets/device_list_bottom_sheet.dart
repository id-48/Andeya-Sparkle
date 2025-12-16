import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../core/models/device_model.dart';
import '../../../../core/utils/translation_helper.dart';
import '../controllers/home_controller.dart';
import 'device_list_shimmer.dart';

class DeviceListBottomSheet extends StatefulWidget {
  final List<DeviceModel> devices;
  final bool isLoading;
  
  const DeviceListBottomSheet({
    super.key,
    required this.devices,
    this.isLoading = false,
  });

  @override
  State<DeviceListBottomSheet> createState() => _DeviceListBottomSheetState();
}

class _DeviceListBottomSheetState extends State<DeviceListBottomSheet> {
  int selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        height: MediaQuery.of(context).size.height * 0.70,
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(AppConstants.titleFontSize),
            topRight: Radius.circular(AppConstants.titleFontSize),
          ),
        ),
        child: widget.isLoading 
            ? const DeviceListShimmer()
            : Column(
                children: [
            // Drag handle
            Container(
              margin: const EdgeInsets.only(top: AppConstants.smallPadding),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.grey,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header with segmented control
            Padding(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              child: Column(
                children: [
                  // Segmented control
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.greyLight,
                      borderRadius: BorderRadius.circular(
                        AppConstants.largeRadius,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => selectedTabIndex = 0),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppConstants.smallPadding,
                                ),
                                decoration: BoxDecoration(
                                  color: selectedTabIndex == 0
                                      ? AppColors.white
                                      : AppColors.transprent,
                                  borderRadius: BorderRadius.circular(
                                    AppConstants.largeRadius,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: Text(
                                    Tr.myDevices,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: AppConstants.defaultFontSize,
                                      fontWeight: selectedTabIndex == 0
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      color: selectedTabIndex == 0
                                          ? AppColors.textPrimary
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() => selectedTabIndex = 1);
                                // Load shared devices when Shared tab is selected
                                final homeController = Get.find<HomeController>();
                                if (homeController.sharedDevices.isEmpty) {
                                  homeController.getSharedDevicesData();
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppConstants.smallPadding,
                                ),
                                decoration: BoxDecoration(
                                  color: selectedTabIndex == 1
                                      ? AppColors.white
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(
                                    AppConstants.defaultRadius,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: Text(
                                    Tr.shared,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: AppConstants.defaultFontSize,
                                      fontWeight: selectedTabIndex == 1
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      color: selectedTabIndex == 1
                                          ? AppColors.textPrimary
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppConstants.defaultPadding),

                  // Device count and Add Device button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Obx(() {
                        final homeController = Get.find<HomeController>();
                        final deviceCount = selectedTabIndex == 0 
                            ? widget.devices.length 
                            : homeController.sharedDevices.length;
                        return Text(
                          '$deviceCount ${Tr.devices}',
                          style: const TextStyle(
                            fontSize: AppConstants.defaultFontSize,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textPrimary,
                          ),
                        );
                      }),
                      // Only show Add Device button for My Devices tab (index 0)
                      if (selectedTabIndex == 0)
                        GestureDetector(
                          onTap: () {
                            Get.toNamed('/register-device');
                          },
                          child: Text(
                            '+ ${Tr.addDevice}',
                            style: const TextStyle(
                              fontSize: AppConstants.defaultFontSize,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // Device list
            Expanded(
              child: _buildDeviceList(),
            ),
                ],
              ),
      ),
    );
  }


  Widget _buildDeviceCard(DeviceModel device) {
    return GestureDetector(
      onTap: () {
        // Get the HomeController and select this device
        final homeController = Get.find<HomeController>();
        homeController.selectDevice(device);
        Navigator.pop(context); // Close the bottom sheet
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppConstants.extraLargeRadius),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
          boxShadow: [
            BoxShadow(
              color: AppColors.border.withValues(alpha: 0.1),
              spreadRadius: 0,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Device image
            Expanded(
              flex: 1,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(
                        AppConstants.defaultRadius,
                      ),
                      child: _buildDeviceImage(device.imagePath),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(width: AppConstants.defaultPadding),

            // Device info
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      device.name,
                      style: const TextStyle(
                        fontSize: AppConstants.defaultFontSize,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: AppConstants.smallPadding),

                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppConstants.smallPadding,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: device.status == DeviceStatus.active
                                ? AppColors.success.withValues(alpha: 0.1)
                                : AppColors.error.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(
                              AppConstants.smallRadius,
                            ),
                          ),
                          child: Text(
                            device.status == DeviceStatus.active
                                ? Tr.active
                                : Tr.inactive,
                            style: TextStyle(
                              fontSize: AppConstants.defaultFontSize,
                              fontWeight: FontWeight.w500,
                              color: device.status == DeviceStatus.active
                                  ? AppColors.success
                                  : AppColors.error,
                            ),
                          ),
                        ),

                        if (device.hasSettingsIcon) ...[
                          const SizedBox(width: AppConstants.smallPadding),
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: AppColors.error.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(
                                AppConstants.extraLargePadding,
                              ),
                            ),
                            child: SvgPicture.asset(
                              AppImages.settings,
                              width: AppConstants.titleHomeSize,
                              height: AppConstants.titleHomeSize,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceImage(String imagePath) {
    // Check if it's a network URL
    if (imagePath.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: imagePath,
        fit: BoxFit.contain,
        placeholder: (context, url) => Container(
          color: AppColors.greyLight,
          child: const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
        errorWidget: (context, url, error) => Image.asset(
          AppImages.filter2,
          fit: BoxFit.contain,
          scale: 4,
        ),
      );
    } else {
      // Asset image
      return Image.asset(
        imagePath,
        fit: BoxFit.contain,
        scale: 4,
      );
    }
  }

  Widget _buildDeviceList() {
    return Obx(() {
      final homeController = Get.find<HomeController>();
      
      if (selectedTabIndex == 0) {
        // My Devices Tab
        if (widget.devices.isEmpty) {
          return Center(
            child: Text(
              Tr.noDevicesFound,
              style: const TextStyle(
                fontSize: AppConstants.defaultFontSize,
                color: AppColors.textSecondary,
              ),
            ),
          );
        }
        
        return RefreshIndicator(
          onRefresh: () async {
            await homeController.forceRefreshDevices();
          },
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.defaultPadding,
            ),
            itemCount: widget.devices.length,
            itemBuilder: (context, index) {
              final device = widget.devices[index];
              return _buildDeviceCard(device);
            },
          ),
        );
      } else {
        // Shared Devices Tab
        if (homeController.isSharedDevicesLoading.value) {
          return const DeviceListShimmer();
        }
        
        if (homeController.sharedDevices.isEmpty) {
          return Center(
            child: Text(
              Tr.noDevicesFound,
              style: const TextStyle(
                fontSize: AppConstants.defaultFontSize,
                color: AppColors.textSecondary,
              ),
            ),
          );
        }
        
        return RefreshIndicator(
          onRefresh: () async {
            await homeController.loadSharedDevices();
          },
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.defaultPadding,
            ),
            itemCount: homeController.sharedDevices.length,
            itemBuilder: (context, index) {
              final device = homeController.sharedDevices[index];
              return _buildDeviceCard(device);
            },
          ),
        );
      }
    });
  }
}
