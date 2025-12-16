import 'package:get/get.dart';
import '../controllers/ble_device_connected_controller.dart';

class BLEDeviceConnectedBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BLEDeviceConnectedController>(() => BLEDeviceConnectedController());
  }
}


