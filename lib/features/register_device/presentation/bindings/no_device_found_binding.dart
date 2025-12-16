import 'package:get/get.dart';
import '../controllers/no_device_found_controller.dart';

class NoDeviceFoundBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NoDeviceFoundController>(() => NoDeviceFoundController());
  }
}
