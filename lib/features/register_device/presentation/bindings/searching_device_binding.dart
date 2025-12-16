import 'package:get/get.dart';
import '../controllers/searching_device_controller.dart';

class SearchingDeviceBinding extends Bindings {
  @override
  void dependencies() {
    // Use permanent: true to keep controller alive across route changes
    // This ensures the Bluetooth connection is maintained when navigating
    // Device will not disconnect when navigating to other screens
    if (!Get.isRegistered<SearchingDeviceController>()) {
      Get.put<SearchingDeviceController>(
        SearchingDeviceController(),
        permanent: true,
      );
    } else {
      // If controller already exists, ensure it's permanent
      // This handles cases where the controller might have been created elsewhere
      try {
        Get.find<SearchingDeviceController>();
      } catch (e) {
        Get.put<SearchingDeviceController>(
          SearchingDeviceController(),
          permanent: true,
        );
      }
    }
  }
}
