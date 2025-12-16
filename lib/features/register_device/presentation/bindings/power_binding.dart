import 'package:get/get.dart';
import '../controllers/power_controller.dart';

class PowerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PowerController>(() => PowerController());
  }
}

