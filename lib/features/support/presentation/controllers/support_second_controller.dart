import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/utils/logger.dart';

class SupportSecondController extends GetxController {
  
  @override
  void onInit() {
    super.onInit();
    Logger.i('SupportSecondController initialized');
  }

  void makePhoneCall() async {
    const phoneNumber = '+91 98929 34556';
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
        Logger.d('Phone call initiated to: $phoneNumber');
      } else {
        Logger.e('Could not launch phone call to: $phoneNumber');
        Get.snackbar(
          'Error',
          'Could not make phone call',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Logger.e('Error making phone call: $e');
      Get.snackbar(
        'Error',
        'Could not make phone call',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void sendEmail() async {
    const email = 'rohanshukla32@email.com';
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
    );
    
    try {
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
        Logger.d('Email client opened for: $email');
      } else {
        Logger.e('Could not launch email client for: $email');
        Get.snackbar(
          'Error',
          'Could not open email client',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Logger.e('Error opening email client: $e');
      Get.snackbar(
        'Error',
        'Could not open email client',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
