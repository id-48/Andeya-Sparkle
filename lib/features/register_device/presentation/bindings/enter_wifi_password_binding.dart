import 'package:get/get.dart';
import '../controllers/enter_wifi_password_controller.dart';

class EnterWifiPasswordBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EnterWifiPasswordController>(() => EnterWifiPasswordController());
  }
}


