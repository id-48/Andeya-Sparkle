import 'package:get/get.dart';
import '../../../../routes/app_pages.dart';

class NoDeviceFoundController extends GetxController {

  void onCancel() {
    Get.back();
  }

  void onRetry() {
    // Navigate to Device Connected screen as requested
    Get.toNamed(AppPages.deviceConnected);
  }
}
