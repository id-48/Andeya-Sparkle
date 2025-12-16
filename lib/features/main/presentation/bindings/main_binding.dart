import 'package:get/get.dart';
import '../controllers/main_controller.dart';
import '../../../profile/presentation/bindings/profile_binding.dart';
import '../../../support/presentation/bindings/support_binding.dart';
import '../../../support/presentation/bindings/support_second_binding.dart';
import '../../../home/presentation/bindings/home_binding.dart';

class MainBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MainController>(() => MainController(), fenix: false);
    HomeBinding().dependencies();
    SupportSecondBinding().dependencies();
    ProfileBinding().dependencies();
    // SupportBinding().dependencies();
  }
}
