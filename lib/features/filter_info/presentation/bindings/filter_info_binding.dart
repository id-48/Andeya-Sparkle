import 'package:get/get.dart';
import '../controllers/filter_info_controller.dart';

class FilterInfoBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FilterInfoController>(() => FilterInfoController());
  }
}
