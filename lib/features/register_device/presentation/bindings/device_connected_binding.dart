import 'package:get/get.dart';
import '../controllers/device_connected_controller.dart';

class DeviceConnectedBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DeviceConnectedController>(() => DeviceConnectedController());
  }
}
