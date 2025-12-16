import 'package:get/get.dart';
import '../controllers/enable_bluetooth_controller.dart';

class EnableBluetoothBinding extends Bindings {
  @override
  void dependencies() {
    // Use permanent: true to keep controller alive across route changes
    // This ensures the Bluetooth connection is maintained when navigating
    // Device will not disconnect when navigating to other screens
    if (!Get.isRegistered<EnableBluetoothController>()) {
      Get.put<EnableBluetoothController>(
        EnableBluetoothController(),
        permanent: true,
      );
    } else {
      // If controller already exists, ensure it's permanent
      // This handles cases where the controller might have been created elsewhere
      try {
        Get.find<EnableBluetoothController>();
      } catch (e) {
        Get.put<EnableBluetoothController>(
          EnableBluetoothController(),
          permanent: true,
        );
      }
    }
  }
}
