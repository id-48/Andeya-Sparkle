import 'dart:typed_data';
import 'package:convert/convert.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:get/get.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/utils/preference_utils.dart';
import '../../../../core/services/toast_service.dart';
import '../../../../routes/app_pages.dart';
import '../controllers/enable_bluetooth_controller.dart';

class EnterWifiPasswordController extends GetxController {
  final TextEditingController passwordController = TextEditingController();
  final RxBool showPassword = false.obs;
  final RxBool isProcessing = false.obs;

  void toggleShowPassword() {
    showPassword.value = !showPassword.value;
  }

  void onCancel() {
    Get.back();
  }

  Future<void> onDone() async {
    if (isProcessing.value) return;

    final password = passwordController.text.trim();

    isProcessing.value = true;

    try {
      final arguments = Get.arguments as Map?;
      final wifiIndex = arguments?['wifiIndex'] ?? -1;

      if (wifiIndex == -1) {
        Logger.e('WiFi index not found in arguments');
        isProcessing.value = false;
        return;
      }

      final connectionKey =
          PreferenceUtils.getString('device_connection_key') ?? '';
      final bindKey = PreferenceUtils.getString('device_bind_key') ?? '';

      if (connectionKey.isEmpty || bindKey.isEmpty) {
        Logger.e('Connection key or bind key not found');
        isProcessing.value = false;
        return;
      }

      BluetoothDevice? connectedDevice;

      try {
        if (Get.isRegistered<EnableBluetoothController>()) {
          final bluetoothController = Get.find<EnableBluetoothController>();
          connectedDevice = bluetoothController.connectedDevice.value;
        }
      } catch (e) {
        Logger.e('Error accessing EnableBluetoothController', error: e);
      }

      if (connectedDevice == null) {
        Logger.e('No Bluetooth device connected');
        isProcessing.value = false;
        return;
      }

      Logger.i('Starting BLE write operations...');
      Logger.i('WiFi Index: $wifiIndex');
      Logger.i('Password: ${password.length} characters');
      Logger.i('Connection Key: $connectionKey');
      Logger.i('Bind Key: $bindKey');

      // Request MTU negotiation for better data transfer
      try {
        Logger.d('Requesting MTU negotiation...');
        await connectedDevice.requestMtu(512);
        await Future.delayed(const Duration(milliseconds: 500));
        Logger.d('MTU negotiation completed');
      } catch (e) {
        Logger.w('MTU negotiation failed, continuing with default MTU');
      }

      // Discover services if not already done
      List<BluetoothService> services = await connectedDevice
          .discoverServices();

      // Add delay to ensure services are ready
      await Future.delayed(const Duration(milliseconds: 200));

      // Write WiFi index + password to UUID 0xAB05
      // Format: "index;password" as string, convert to hex string, then to bytes
      final String wifiDataString = '$wifiIndex;$password';

      // Convert string to hex string
      final hexString = wifiDataString.codeUnits
          .map((byte) => byte.toRadixString(16).padLeft(2, '0').toUpperCase())
          .join();

      // Convert hex string to bytes using the provided method
      final wifiDataBytes = _hexStringToBytes(hexString);

      Logger.d('WiFi data string: "$wifiDataString"');
      Logger.d('WiFi data hex string: "$hexString"');
      Logger.d('WiFi data bytes: ${wifiDataBytes.join(", ")}');

      await _writeToCharacteristicSafely(
        connectedDevice,
        services,
        'AB05',
        wifiDataBytes,
      );
      Logger.i('✅ Written WiFi data "$wifiDataString" to UUID 0xAB05');

      // Add delay between writes
      await Future.delayed(const Duration(milliseconds: 300));

      // Write Connection key to UUID 0xAB02
      Uint8List connectionKeyBytes = Uint8List.fromList(
        hex.decode(connectionKey),
      );
      await _writeToCharacteristicSafely(
        connectedDevice,
        services,
        'AB02',
        connectionKeyBytes,
      );
      Logger.i(
        '✅ Written connection key to UUID 0xAB02 ${connectionKeyBytes.toString()}',
      );

      // Add delay between writes
      await Future.delayed(const Duration(milliseconds: 300));

      // Write Binding key to UUID 0xAB03
      Uint8List bindKeyBytes = Uint8List.fromList(hex.decode(bindKey));

      await _writeToCharacteristicSafely(
        connectedDevice,
        services,
        'AB03',
        bindKeyBytes,
      );
      Logger.i('✅ Written bind key to UUID 0xAB03');
      Logger.i('✅ Written bind key to UUID 0xAB03 ${bindKeyBytes.toString()}');

      // Add delay between writes
      await Future.delayed(const Duration(milliseconds: 300));

      // Write 1 (as byte) to UUID 0xAB09
      await _writeToCharacteristicSafely(
        connectedDevice,
        services,
        'AB09',
        Uint8List.fromList([1]),
      );
      Logger.i('✅ Written 1 to UUID 0xAB09');

      // Get device name from preferences
      final deviceName = PreferenceUtils.getString('registered_device_name') ?? 'Device';

      // Navigate to connecting screen with device and services
      Get.toNamed(AppPages.connecting, arguments: {
        'device': connectedDevice,
        'services': services,
        'deviceName': deviceName,
      });
    } catch (e, stackTrace) {
      Logger.e(
        'Error in onDone BLE operations',
        error: e,
        stackTrace: stackTrace,
      );
    } finally {
      isProcessing.value = false;
    }
  }

  void analyzeProvisioningStatus(int bitmask) {
    print("Bitmask Received: 0x${bitmask.toRadixString(16).toUpperCase()}");

    final flags = {
      ProvisioningFlags.BLE_DB_INITIALIZED: "BLE DB Initialized",
      ProvisioningFlags.WIFI_INITIALIZED: "WiFi Initialized",
      ProvisioningFlags.CONN_KEY_SET: "Connection Key Set",
      ProvisioningFlags.BINDING_SECRET_SET: "Binding Secret Set",
      ProvisioningFlags.WIFI_SCANNED: "WiFi Scan Completed",
      ProvisioningFlags.WIFI_CRED_SET: "WiFi Credentials Stored",
      ProvisioningFlags.WIFI_CONNECTED: "WiFi Connected",
      ProvisioningFlags.REGION_CODE_SET: "Region Code Set",

      ProvisioningFlags.PROV_START_REQUESTED: "Provisioning Start Requested",
      ProvisioningFlags.PROV_IN_PROGRESS: "Provisioning In Progress",
      ProvisioningFlags.PROV_SUCCESS: "Provisioning Success",

      ProvisioningFlags.ERR_INVALID_WIFI_CRED: "Invalid WiFi Credentials",
      ProvisioningFlags.ERR_WIFI_CONN_FAILED: "WiFi Connection Failed",
      ProvisioningFlags.ERR_PROV_FAILED: "Provisioning Failed",
      ProvisioningFlags.ERR_PROV_RESET: "Provisioning Reset/Aborted",
    };

    flags.forEach((flag, name) {
      if (isFlagSet(bitmask, flag)) {
        print("Valueeeee-> $name");
      }
    });
  }

  bool isFlagSet(int value, int flag) {
    return (value & flag) != 0;
  }

  Future<void> _writeToCharacteristicSafely(
    BluetoothDevice device,
    List<BluetoothService> services,
    String uuidSuffix,
    Uint8List data,
  ) async {
    try {
      BluetoothCharacteristic? characteristic = _findCharacteristic(
        services,
        uuidSuffix,
      );

      if (characteristic == null) {
        throw Exception(
          'Characteristic with UUID suffix $uuidSuffix not found',
        );
      }

      // Check if device is still connected
      final connectionState = await device.connectionState.first;
      if (connectionState != BluetoothConnectionState.connected) {
        throw Exception('Device is not connected. State: $connectionState');
      }

      Logger.d('Writing to UUID $uuidSuffix: ${data.length} bytes');

      const int maxChunkSize = 20;

      if (data.length <= maxChunkSize) {
        await _writeCharacteristicWithRetry(characteristic, data);
      } else {
        Logger.d(
          'Splitting ${data.length} bytes into chunks of $maxChunkSize bytes',
        );
        for (int i = 0; i < data.length; i += maxChunkSize) {
          final end = (i + maxChunkSize < data.length)
              ? i + maxChunkSize
              : data.length;
          final chunk = data.sublist(i, end);

          Logger.d(
            'Writing chunk ${(i ~/ maxChunkSize) + 1}: ${chunk.length} bytes',
          );
          await _writeCharacteristicWithRetry(characteristic, chunk);

          if (end < data.length) {
            await Future.delayed(const Duration(milliseconds: 100));
          }
        }
      }

      Logger.d('✅ Successfully wrote to UUID $uuidSuffix');
    } catch (e) {
      Logger.e('Error writing to characteristic $uuidSuffix', error: e);
      rethrow;
    }
  }

  Future<void> _writeCharacteristicWithRetry(
    BluetoothCharacteristic characteristic,
    Uint8List data,
  ) async {
    const maxRetries = 3;
    int retryCount = 0;

    while (retryCount < maxRetries) {
      try {
        if (data.length > 20 &&
            characteristic.properties.writeWithoutResponse) {
          await characteristic.write(data, withoutResponse: true);
          await Future.delayed(const Duration(milliseconds: 150));
          return;
        } else if (characteristic.properties.write) {
          await characteristic.write(data, withoutResponse: false);
          return;
        } else if (characteristic.properties.writeWithoutResponse) {
          await characteristic.write(data, withoutResponse: true);
          await Future.delayed(const Duration(milliseconds: 150));
          return;
        } else {
          throw Exception('Characteristic does not support any write method');
        }
      } catch (e) {
        retryCount++;
        final errorMsg = e.toString();

        // Check if it's a GATT error 133 (connection issue)
        if (errorMsg.contains('133') || errorMsg.contains('GATT_ERROR')) {
          if (retryCount < maxRetries) {
            Logger.w(
              'GATT_ERROR detected, waiting longer before retry $retryCount...',
            );
            // Wait longer for GATT errors
            await Future.delayed(Duration(milliseconds: 500 * retryCount));
            continue;
          }
        }

        if (retryCount >= maxRetries) {
          Logger.e('Failed to write after $maxRetries retries', error: e);
          rethrow;
        }

        Logger.w('Write attempt $retryCount failed, retrying...');
        await Future.delayed(Duration(milliseconds: 200 * retryCount));
      }
    }
  }

  Future<List<int>?> _readFromCharacteristic(
    List<BluetoothService> services,
    String uuidSuffix,
  ) async {
    try {
      BluetoothCharacteristic? characteristic = _findCharacteristic(
        services,
        uuidSuffix,
      );

      if (characteristic == null) {
        Logger.w('Characteristic with UUID suffix $uuidSuffix not found');
        return null;
      }

      if (!characteristic.properties.read) {
        Logger.w('Characteristic $uuidSuffix does not support read');
        return null;
      }

      Logger.d('Reading from UUID $uuidSuffix');
      final value = await characteristic.read();
      Logger.d(
        '✅ Successfully read from UUID $uuidSuffix: ${value.length} bytes',
      );
      return value;
    } catch (e) {
      Logger.e('Error reading from characteristic $uuidSuffix', error: e);
      return null;
    }
  }

  BluetoothCharacteristic? _findCharacteristic(
    List<BluetoothService> services,
    String uuidSuffix,
  ) {
    final targetUuid = uuidSuffix.toLowerCase();

    for (BluetoothService service in services) {
      for (BluetoothCharacteristic characteristic in service.characteristics) {
        final charUuid = characteristic.uuid.toString().toLowerCase();
        if (charUuid.contains(targetUuid) || charUuid.endsWith(targetUuid)) {
          Logger.d('Found characteristic with UUID: ${characteristic.uuid}');
          return characteristic;
        }
      }
    }

    Logger.w(
      'Characteristic with UUID suffix $uuidSuffix not found in any service',
    );
    return null;
  }

  // Check provisioning status every 1 second
  Future<void> _checkProvisioningStatusLoop(
    BluetoothDevice device,
    List<BluetoothService> services,
  ) async {
    const maxAttempts = 60; // 60 seconds max
    const checkInterval = Duration(seconds: 1);

    Logger.i('🔄 Starting provisioning status check loop...');
    print('🔄 Starting provisioning status check loop...');

    for (int attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        // Check if device is still connected
        final connectionState = await device.connectionState.first;
        if (connectionState != BluetoothConnectionState.connected) {
          Logger.w('⚠️ Device disconnected during status check');
          print('⚠️ Device disconnected during status check');
          ToastService.error('Device disconnected');
          break;
        }

        // Read status bytes from UUID 0xAB07
        final statusBytes = await _readFromCharacteristic(services, 'AB07');

        if (statusBytes == null || statusBytes.isEmpty) {
          Logger.w('⚠️ Attempt $attempt: Could not read status bytes from UUID AB07');
          print('⚠️ Attempt $attempt: Could not read status bytes from UUID AB07');
          await Future.delayed(checkInterval);
          continue;
        }

        if (statusBytes.length >= 4) {
          // Convert 4 bytes to final status value (big-endian format)
          final statusValue = (statusBytes[0] << 24) |
                             (statusBytes[1] << 16) |
                             (statusBytes[2] << 8) |
                             statusBytes[3];

          final statusValueHex = '0x${statusValue.toRadixString(16).padLeft(8, '0').toUpperCase()}';

          Logger.i('📊 Attempt $attempt: Status Value');
          print('📊 Attempt $attempt: Status Value');
          Logger.i('Successfully read from UUID AB07: 4 bytes');
          print('Successfully read from UUID AB07: 4 bytes');

          // Analyze provisioning status
          analyzeProvisioningStatus(statusValue);

          // Check for error flags first
          if (isFlagSet(statusValue, ProvisioningFlags.ERR_INVALID_WIFI_CRED)) {
            Logger.e('❌ Error: Invalid WiFi credentials');
            print('❌ Error: Invalid WiFi credentials');
            ToastService.error('Invalid WiFi credentials. Please check your password.');
            break;
          }
          if (isFlagSet(statusValue, ProvisioningFlags.ERR_WIFI_CONN_FAILED)) {
            Logger.e('❌ Error: WiFi connection failed');
            print('❌ Error: WiFi connection failed');
            ToastService.error('WiFi connection failed. Please check your network.');
            break;
          }
          if (isFlagSet(statusValue, ProvisioningFlags.ERR_PROV_FAILED)) {
            Logger.e('❌ Error: Provisioning failed');
            print('❌ Error: Provisioning failed');
            ToastService.error('Provisioning failed. Please try again.');
            break;
          }
          if (isFlagSet(statusValue, ProvisioningFlags.ERR_PROV_RESET)) {
            Logger.e('❌ Error: Provisioning reset');
            print('❌ Error: Provisioning reset');
            ToastService.error('Provisioning was reset. Please try again.');
            break;
          }

          // Check if PROV_SUCCESS is set
          if (isFlagSet(statusValue, ProvisioningFlags.PROV_SUCCESS)) {
            Logger.i('✅ PROV_SUCCESS flag detected! Checking AB08...');
            print('✅ PROV_SUCCESS flag detected! Checking AB08...');

            // Read AB08 status
            final ab08Bytes = await _readFromCharacteristic(services, 'AB08');

            if (ab08Bytes != null && ab08Bytes.isNotEmpty) {
              final ab08Value = ab08Bytes[0];
              Logger.i('📊 AB08 value: $ab08Value');
              print('📊 AB08 value: $ab08Value');

              if (ab08Value == 1) {
                Logger.i('✅ Device connected successfully! AB08 = 1');
                print('✅ Device connected successfully! AB08 = 1');
                ToastService.success('Device connected successfully!');
                
                // Navigate to device connected screen
                Get.toNamed(AppPages.deviceConnected);
                return;
              } else {
                Logger.w('⚠️ AB08 value is $ab08Value, expected 1. Device not fully connected.');
                print('⚠️ AB08 value is $ab08Value, expected 1. Device not fully connected.');
                ToastService.error('Device not fully connected. AB08 = $ab08Value');
                break;
              }
            } else {
              Logger.w('⚠️ Could not read AB08 value');
              print('⚠️ Could not read AB08 value');
              ToastService.error('Could not read device connection status');
              break;
            }
          }
        }

        // Wait before next check
        await Future.delayed(checkInterval);

      } catch (e, stackTrace) {
        Logger.e('Error checking provisioning status (attempt $attempt)', error: e, stackTrace: stackTrace);
        print('Error checking provisioning status (attempt $attempt): $e');
        await Future.delayed(checkInterval);
      }
    }

    Logger.w('⚠️ Provisioning status check timed out after $maxAttempts attempts');
    print('⚠️ Provisioning status check timed out after $maxAttempts attempts');
    ToastService.error('Provisioning timeout. Please check device connection.');
  }

  // Convert hex string to bytes
  static Uint8List _hexStringToBytes(String hexString) {
    var result = <int>[];
    // Remove any spaces or 0x prefix
    hexString = hexString
        .replaceAll(' ', '')
        .replaceAll('0x', '')
        .replaceAll('0X', '');

    for (int i = 0; i < hexString.length; i += 2) {
      String hex = hexString.substring(i, i + 2);
      result.add(int.parse(hex, radix: 16));
    }
    return Uint8List.fromList(result);
  }

  @override
  void onClose() {
    passwordController.dispose();
    super.onClose();
  }
}

class ProvisioningFlags {
  // Provisioning Status Flags
  static const int BLE_DB_INITIALIZED = 0x0001;
  static const int WIFI_INITIALIZED = 0x0002;
  static const int CONN_KEY_SET = 0x0004;
  static const int BINDING_SECRET_SET = 0x0008;
  static const int WIFI_SCANNED = 0x0010;
  static const int WIFI_CRED_SET = 0x0020;
  static const int WIFI_CONNECTED = 0x0040;
  static const int REGION_CODE_SET = 0x0080;

  // Provisioning Workflow Flags
  static const int PROV_START_REQUESTED = 0x0100;
  static const int PROV_IN_PROGRESS = 0x0200;
  static const int PROV_SUCCESS = 0x0400;

  // Error Flags
  static const int ERR_INVALID_WIFI_CRED = 0x0800;
  static const int ERR_WIFI_CONN_FAILED = 0x1000;
  static const int ERR_PROV_FAILED = 0x2000;
  static const int ERR_PROV_RESET = 0x4000;
}
