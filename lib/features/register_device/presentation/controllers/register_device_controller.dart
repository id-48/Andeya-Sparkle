import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/toast_service.dart';
import '../../../../core/utils/api_error_handler.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/utils/preference_utils.dart';

class RegisterDeviceController extends GetxController {
  final TextEditingController deviceNameController = TextEditingController();
  final TextEditingController serialNumberController = TextEditingController();

  final RxBool isSubmitting = false.obs;

  final AuthService _authService = AuthService();

  @override
  void onInit() {
    super.onInit();
    // Check if we're coming from retry (via arguments)
    final arguments = Get.arguments;
    if (arguments != null && arguments['clearFields'] == true) {
      clearFields();
    }
  }

  void clearFields() {
    deviceNameController.clear();
    serialNumberController.clear();
    Logger.d('Register device fields cleared');
  }

  void onScanQr() {
    // TODO: Integrate QR scanning if required in the future
  }

  Future<void> onContinue() async {
    if (isSubmitting.value) return;

    final serialNo = serialNumberController.text.trim();
    final deviceName = deviceNameController.text.trim();

    // Basic validation
    if (serialNo.isEmpty) {
      ToastService.error('Please enter serial number');
      return;
    }

    if (deviceName.isEmpty) {
      ToastService.error('Please enter device name');
      return;
    }

    isSubmitting.value = true;
    try {
      // Step 1: Validate Serial Number
      Logger.d('Validating serial number: $serialNo');
      await _authService.validateSerialNo(
        serialNo: serialNo,
      );

      Logger.d('Serial number validation successful');
      
      // Step 2: Register Device (only called if validation succeeds)
      Logger.d('Registering device with serialNo: $serialNo, deviceName: $deviceName');
      final registerResponse = await _authService.registerDevice(
        serialNo: serialNo,
        deviceName: deviceName,
      );

      Logger.d('Register response: $registerResponse');

      if (registerResponse['success'] == true) {
        Logger.d('Device registration successful');

        // Print connectionKey and bindKey
        final connectionKey = registerResponse['connectionKey']?.toString() ?? '';
        final bindKey = registerResponse['bindKey']?.toString() ?? '';
        
        Logger.i('Connection Key: $connectionKey');
        Logger.i('Bind Key: $bindKey');
        print('🔑 Connection Key: $connectionKey');
        print('🔑 Bind Key: $bindKey');

        // Store connectionKey and bindKey for later use
        if (connectionKey.isNotEmpty) {
          await PreferenceUtils.setString('device_connection_key', connectionKey);
        }
        if (bindKey.isNotEmpty) {
          await PreferenceUtils.setString('device_bind_key', bindKey);
        }

        // Store device name and serial number for later use
        await PreferenceUtils.setString('registered_device_name', deviceName);
        await PreferenceUtils.setString('registered_serial_number', serialNo);

        // Navigate to Power screen
        Get.toNamed('/power');

      } else {
        final error = registerResponse['error']?.toString().trim();
        final errorMessage = error != null && error.isNotEmpty 
            ? error 
            : 'Failed to register device';
        Logger.w('Device registration failed: $errorMessage');
        ToastService.error(errorMessage);
      }
    } catch (e) {
      final errorMessage = ApiErrorHandler.handleError(e);
      Logger.e('Error in device registration process', error: e);
      ToastService.error(errorMessage);
    } finally {
      isSubmitting.value = false;
    }
  }
}


