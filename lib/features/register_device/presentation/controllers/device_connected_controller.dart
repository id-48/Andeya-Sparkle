import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:get/get.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/utils/preference_utils.dart';
import 'enable_bluetooth_controller.dart';

class DeviceConnectedController extends GetxController {
  final RxList<BluetoothDevice> spkDevices = <BluetoothDevice>[].obs;
  final Rx<BluetoothDevice?> selectedDevice = Rx<BluetoothDevice?>(null);
  final RxBool isMultiple = false.obs;
  final RxBool isConnecting = false.obs;
  final RxBool isReadingWifi = false.obs;
  
  String? deviceName; // Bluetooth device name (for title)
  String? userDeviceName; // User-entered device name (for Model Number)
  String? serialNumber; // User-entered serial number

  @override
  void onInit() {
    super.onInit();
    _initializeFromArguments();
  }

  void _initializeFromArguments() {
    final arguments = Get.arguments;
    if (arguments != null) {
      isMultiple.value = arguments['isMultiple'] ?? false;
      
      // Get device name from arguments if provided
      final deviceNameFromArgs = arguments['deviceName'] as String?;
      if (deviceNameFromArgs != null && deviceNameFromArgs.isNotEmpty) {
        deviceName = deviceNameFromArgs;
      }
      
      if (isMultiple.value) {
        // Multiple SPK devices - get from EnableBluetoothController
        try {
          if (Get.isRegistered<EnableBluetoothController>()) {
            final bluetoothController = Get.find<EnableBluetoothController>();
            spkDevices.value = bluetoothController.spkDevices.toList();
            // Select first device by default
            if (spkDevices.isNotEmpty) {
              selectedDevice.value = spkDevices.first;
              // Use device name from first device if not provided in arguments
              if (deviceName == null || deviceName!.isEmpty) {
                final firstDevice = spkDevices.first;
                deviceName = firstDevice.platformName.isNotEmpty 
                    ? firstDevice.platformName 
                    : "Unknown";
              }
            }
          }
        } catch (e) {
          Logger.e('Error accessing EnableBluetoothController', error: e);
        }
      } else {
        // Single SPK device
        final device = arguments['device'] as BluetoothDevice?;
        if (device != null) {
          selectedDevice.value = device;
          // Use device name from device if not provided in arguments
          if (deviceName == null || deviceName!.isEmpty) {
            deviceName = device.platformName.isNotEmpty 
                ? device.platformName 
                : "Unknown";
          }
        } else {
          // Try to get from connected device
          try {
            if (Get.isRegistered<EnableBluetoothController>()) {
              final bluetoothController = Get.find<EnableBluetoothController>();
              if (bluetoothController.connectedDevice.value != null) {
                selectedDevice.value = bluetoothController.connectedDevice.value;
                final connectedDevice = bluetoothController.connectedDevice.value!;
                // Use device name from connected device if not provided in arguments
                if (deviceName == null || deviceName!.isEmpty) {
                  deviceName = connectedDevice.platformName.isNotEmpty 
                      ? connectedDevice.platformName 
                      : "Unknown";
                }
              }
            }
          } catch (e) {
            Logger.e('Error accessing connected device', error: e);
          }
        }
      }
    }
    
    // Load device name and serial number from preferences (user-entered values)
    _loadDeviceInfo();
  }

  Future<void> _loadDeviceInfo() async {
    try {
      // Load user-entered device name and serial number from preferences
      // These will be used for Model Number and Serial Number display
      userDeviceName = PreferenceUtils.getString('registered_device_name');
      serialNumber =  PreferenceUtils.getString('registered_serial_number');
      
      Logger.d('Loaded device info - User Device Name: $userDeviceName, Serial: $serialNumber');
    } catch (e) {
      Logger.e('Error loading device info', error: e);
    }
  }

  void selectDevice(BluetoothDevice device) {
    selectedDevice.value = device;
  }

  Future<void> onContinue() async {
    if (isConnecting.value || isReadingWifi.value) return;
    
    final device = selectedDevice.value;
    if (device == null) {
      Logger.w('No device selected');
      return;
    }

    // If multiple devices, connect to selected device first
    if (isMultiple.value) {
      await _connectToDevice(device);
    }

    // Read WiFi and navigate to select_wifi_view
    await _readWifiAndNavigate();
  }

  Future<void> _connectToDevice(BluetoothDevice device) async {
    if (isConnecting.value) return;
    
    try {
      isConnecting.value = true;
      Logger.i('Connecting to device: ${device.platformName}');
      
      // Get EnableBluetoothController to use its connectToDevice method
      EnableBluetoothController? bluetoothController;
      try {
        if (Get.isRegistered<EnableBluetoothController>()) {
          bluetoothController = Get.find<EnableBluetoothController>();
          await bluetoothController.connectToDevice(device);
        } else {
          // Fallback: connect directly
          await device.connect(
            timeout: const Duration(seconds: 15),
            license: License.free,
          );
        }
      } catch (e) {
        Logger.e('Error connecting to device', error: e);
        // Try direct connection
        await device.connect(
          timeout: const Duration(seconds: 15),
          license: License.free,
        );
      }
      
      Logger.i('Successfully connected to device');
    } catch (e, stackTrace) {
      Logger.e('Error connecting to device', error: e, stackTrace: stackTrace);
      rethrow;
    } finally {
      isConnecting.value = false;
    }
  }

  Future<void> _readWifiAndNavigate() async {
    if (isReadingWifi.value) return;
    
    try {
      isReadingWifi.value = true;
      final device = selectedDevice.value;
      
      if (device == null) {
        Logger.w('No device available to read WiFi');
        return;
      }

      Logger.i('Reading WiFi from device: ${device.platformName}');
      
      // Discover services if not already discovered
      List<BluetoothService> services = await device.discoverServices();
      
      // Find the characteristic with UUID ab04
      BluetoothCharacteristic? ab04Characteristic;
      
      for (BluetoothService service in services) {
        for (var characteristic in service.characteristics) {
          final charUuid = characteristic.uuid.toString().toLowerCase();
          if (charUuid.contains('ab04')) {
            ab04Characteristic = characteristic;
            Logger.i('Found WiFi characteristic UUID: ab04');
            break;
          }
        }
        if (ab04Characteristic != null) break;
      }

      if (ab04Characteristic == null) {
        Logger.w('WiFi characteristic not found');
        // Navigate anyway, let select_wifi_view handle the error
        Get.toNamed('/select-wifi');
        return;
      }

      if (!ab04Characteristic.properties.read) {
        Logger.w('WiFi characteristic cannot be read');
        // Navigate anyway
        Get.toNamed('/select-wifi');
        return;
      }

      // Read WiFi data from characteristic
      List<int> value = await ab04Characteristic.read();
      
      if (value.isEmpty) {
        Logger.w('No WiFi data received');
        // Navigate anyway
        Get.toNamed('/select-wifi');
        return;
      }

      Logger.i('WiFi data read successfully, navigating to select_wifi');
      
      // Navigate to select_wifi_view after reading WiFi
      Get.toNamed('/select-wifi');
      
    } catch (e, stackTrace) {
      Logger.e('Error reading WiFi', error: e, stackTrace: stackTrace);
      // Navigate anyway, let select_wifi_view handle the error
      Get.toNamed('/select-wifi');
    } finally {
      isReadingWifi.value = false;
    }
  }
}
