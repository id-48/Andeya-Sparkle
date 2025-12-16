import 'package:get/get.dart';

class EnableWifiController extends GetxController {
  
  void onWifiSettingTap() {
    Get.toNamed('/select-wifi');
  }
}
