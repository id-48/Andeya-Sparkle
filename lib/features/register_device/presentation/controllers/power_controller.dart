import 'package:get/get.dart';
import '../../../../core/utils/logger.dart';

class PowerController extends GetxController {
  final RxBool isProcessing = false.obs;

  void onContinue() {
    if (isProcessing.value) return;
    isProcessing.value = true;
    try {
      Logger.d('Power screen continue clicked, navigating to enable bluetooth');
      // Navigate to Bluetooth enable screen
      Get.toNamed('/enable-bluetooth');
    } finally {
      isProcessing.value = false;
    }
  }
}

