import 'package:get/get.dart';
import '../controllers/enable_wifi_controller.dart';

class EnableWifiBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EnableWifiController>(() => EnableWifiController());
  }
}
