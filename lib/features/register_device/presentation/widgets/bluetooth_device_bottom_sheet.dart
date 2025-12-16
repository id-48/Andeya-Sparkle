import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../controllers/enable_bluetooth_controller.dart';

class BluetoothDeviceBottomSheet extends StatelessWidget {
  const BluetoothDeviceBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<EnableBluetoothController>();
    
    return SafeArea(
      child: Container(
        height: MediaQuery.of(context).size.height * 0.70,
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(AppConstants.extraLargeRadius),
            topRight: Radius.circular(AppConstants.extraLargeRadius),
          ),
        ),
        child: Column(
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
            
            // Header
            Padding(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Available Devices',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Obx(() => Text(
                    '${controller.discoveredDevices.length} devices',
                    style: const TextStyle(
                      fontSize: AppConstants.defaultFontSize,
                      color: AppColors.textSecondary,
                    ),
                  )),
                ],
              ),
            ),
            
            // Device list
            Expanded(
              child: Obx(() {
                if (controller.discoveredDevices.isEmpty) {
                  return const Center(
                    child: Text(
                      'No devices found',
                      style: TextStyle(
                        fontSize: AppConstants.defaultFontSize,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  );
                }
                
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.defaultPadding,
                  ),
                  itemCount: controller.discoveredDevices.length,
                  itemBuilder: (context, index) {
                    final device = controller.discoveredDevices[index];
                    return _buildDeviceCard(
                      device, 
                      controller,
                      key: ValueKey(device.remoteId.toString()),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceCard(
    BluetoothDevice device, 
    EnableBluetoothController controller, {
    Key? key,
  }) {
    final deviceName = device.platformName.isNotEmpty 
        ? device.platformName 
        : 'Unknown Device';
    final deviceId = device.remoteId.toString();
    
    // Check if there are multiple devices with same name
    final sameNameCount = controller.discoveredDevices
        .where((d) => d.platformName == device.platformName && 
                     d.platformName.isNotEmpty)
        .length;
    final showIdInName = sameNameCount > 1;
    
    return Container(
      key: key,
      margin: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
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
          // Device info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  showIdInName 
                      ? '$deviceName (${deviceId.substring(0, 8)}...)'
                      : deviceName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppConstants.smallPadding),
                Text(
                  'ID: $deviceId',
                  style: const TextStyle(
                    fontSize: AppConstants.defaultFontSize,
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          
          const SizedBox(width: AppConstants.defaultPadding),
          
          // Connect button
          ElevatedButton(
            onPressed: () async {
              await controller.connectToDevice(device);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
              ),
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.largePadding,
                vertical: AppConstants.smallPadding,
              ),
            ),
            child: const Text(
              'Connect',
              style: TextStyle(
                color: Colors.white,
                fontSize: AppConstants.defaultFontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

