import 'package:get/get.dart';
import '../controllers/select_wifi_controller.dart';

class SelectWifiBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SelectWifiController>(() => SelectWifiController());
  }
}
