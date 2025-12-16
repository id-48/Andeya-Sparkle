import 'package:get/get.dart';
import '../controllers/support_second_controller.dart';

class SupportSecondBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SupportSecondController>(() => SupportSecondController());
  }
}
