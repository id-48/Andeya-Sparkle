import 'package:get/get.dart';
import '../controllers/share_device_controller.dart';

class ShareDeviceBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ShareDeviceController>(() => ShareDeviceController());
  }
}
