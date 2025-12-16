import 'package:get/get.dart';
import '../controllers/filter_settings_controller.dart';

class FilterSettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FilterSettingsController>(() => FilterSettingsController());
  }
}
