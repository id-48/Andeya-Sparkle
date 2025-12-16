import 'package:get/get.dart';
import 'package:sparkle/features/register_device/presentation/controllers/searching_device_controller.dart';
import '../../../../routes/app_pages.dart';
import '../../../../core/utils/logger.dart';
import 'enable_bluetooth_controller.dart';
import 'register_device_controller.dart';
import 'enter_wifi_password_controller.dart';

class BLEDeviceConnectedController extends GetxController {
  final RxBool isError = false.obs;
  final RxString errorMessage = ''.obs;
  SearchingDeviceController? searchingDeviceController;


  @override
  void onInit() {
    super.onInit();
    _initializeFromArguments();
  }

  void _initializeFromArguments() {
    final arguments = Get.arguments;
    if (arguments != null) {
      isError.value = arguments['isError'] ?? false;
      errorMessage.value = arguments['errorMessage'] ?? '';
    }
  }

  Future<void> onNext() async {
    Logger.i('BLEDeviceConnected: Next button clicked');
    print('========================================');
    print('onNext() called');
    print('isError.value: ${isError.value}');
    print('========================================');

    if (isError.value) {
      // Cleanup: Clear all controllers and disconnect Bluetooth
      await _cleanupOnRetry();

      // Navigate to register device view with clearFields flag
      Logger.i('Navigating to register device view (error case)');
      print('Navigating to register device view (error case)');
      Get.offAllNamed(AppPages.registerDevice, arguments: {'clearFields': true});
    } else {
      // On success, navigate to home view
      Logger.i('Navigating to main view (success case)');
      print('Navigating to main view (success case)');
      print('AppPages.main: ${AppPages.main}');
      
      try {
        Get.offAllNamed(AppPages.main);
        print('✅ Navigation to main view successful');
      } catch (e, stackTrace) {
        Logger.e('Error navigating to main view', error: e, stackTrace: stackTrace);
        print('❌ Error navigating to main view: $e');
        // Fallback: try with string path
        try {
          Get.offAllNamed('/main');
          print('✅ Navigation to /main successful (fallback)');
        } catch (e2) {
          Logger.e('Fallback navigation also failed', error: e2);
          print('❌ Fallback navigation also failed: $e2');
        }
      }
    }
  }

  Future<void> _cleanupOnRetry() async {
    Logger.i('Starting cleanup on retry...');
    print('========================================');
    print('Starting cleanup on retry...');
    print('========================================');

    // 1. Clear password controller
    try {
      if (Get.isRegistered<EnterWifiPasswordController>()) {
        final passwordController = Get.find<EnterWifiPasswordController>();
        passwordController.passwordController.clear();
        passwordController.showPassword.value = false;
        Logger.i('Password controller cleared');
        print('✅ Password controller cleared');
      } else {
        print('⚠️ EnterWifiPasswordController not registered');
      }
    } catch (e) {
      Logger.w('EnterWifiPasswordController not found or error clearing: $e');
      print('⚠️ EnterWifiPasswordController error: $e');
    }

    // 2. Clear register device controller fields
    try {
      if (Get.isRegistered<RegisterDeviceController>()) {
        RegisterDeviceController registerController = Get.find();
        registerController.clearFields();
        Logger.i('Register device fields cleared');
        print('✅ Register device fields cleared');
      } else {
        print('⚠️ RegisterDeviceController not registered (will clear on init)');
      }
    } catch (e) {
      Logger.w('RegisterDeviceController not found or error clearing: $e');
      print('⚠️ RegisterDeviceController error: $e');
    }

    // 3. Full Bluetooth cleanup (disconnect, stop scanning, clear lists)
    try {
      if (Get.isRegistered<EnableBluetoothController>()) {
        final bluetoothController = Get.find<EnableBluetoothController>();
        bluetoothController.fullCleanup();
        Logger.i('Bluetooth full cleanup completed');
        print('✅ Bluetooth full cleanup completed');
      } else {
        print('⚠️ EnableBluetoothController not registered');
      }
    } catch (e) {
      Logger.w('EnableBluetoothController not found or error during cleanup: $e');
      print('⚠️ EnableBluetoothController cleanup error: $e');
    }

    // 4. Delete SearchingDeviceController if exists (prevents navigation to searching view)
    try {
      if (Get.isRegistered<SearchingDeviceController>()) {
        await Get.delete<SearchingDeviceController>(force: true);
        Logger.i('SearchingDeviceController deleted');
        print('✅ SearchingDeviceController deleted');
      } else {
        print('⚠️ SearchingDeviceController not registered');
      }
    } catch (e) {
      Logger.w('SearchingDeviceController not found or error deleting: $e');
      print('⚠️ SearchingDeviceController delete error: $e');
    }

    Logger.i('Cleanup completed');
    print('========================================');
    print('✅ Cleanup completed');
    print('========================================');
  }
}

