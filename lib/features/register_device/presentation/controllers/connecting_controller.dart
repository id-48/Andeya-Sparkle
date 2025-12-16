import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:get/get.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/services/toast_service.dart';
import '../../../../routes/app_pages.dart';
import '../controllers/enable_bluetooth_controller.dart';
import '../utils/provisioning_flags.dart';

class ConnectingController extends GetxController with GetSingleTickerProviderStateMixin {
  final RxBool isWifiConnected = false.obs;
  final RxBool isProvisioningStarted = false.obs;
  final RxBool isProvisioningSuccessful = false.obs;
  final RxString deviceName = ''.obs;
  
  late AnimationController rotationController;
  late Animation<double> _rotationAnimation;
  
  Animation<double> get rotationAnimation => _rotationAnimation;

  BluetoothDevice? connectedDevice;
  List<BluetoothService>? services;

  @override
  void onInit() {
    super.onInit();
    _initializeFromArguments();
    _initializeAnimation();
    _startStatusCheck();
  }

  void _initializeFromArguments() {
    final arguments = Get.arguments;
    if (arguments != null) {
      connectedDevice = arguments['device'] as BluetoothDevice?;
      services = arguments['services'] as List<BluetoothService>?;
      deviceName.value = arguments['deviceName'] as String? ?? 'Device';
    }
  }

  void _initializeAnimation() {
    rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _rotationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: rotationController,
        curve: Curves.linear,
      ),
    );
  }

  void _startStatusCheck() {
    if (connectedDevice == null || services == null) {
      Logger.e('Device or services not available');
      ToastService.error('Device connection error');
      return;
    }

    _checkProvisioningStatusLoop();
  }

  Future<void> _checkProvisioningStatusLoop() async {
    const maxAttempts = 60; // 60 seconds max
    const checkInterval = Duration(seconds: 1);

    Logger.i('🔄 Starting provisioning status check loop...');
    print('🔄 Starting provisioning status check loop...');

    for (int attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        // Check if device is still connected
        final connectionState = await connectedDevice!.connectionState.first;
        if (connectionState != BluetoothConnectionState.connected) {
          Logger.w('⚠️ Device disconnected during status check');
          print('⚠️ Device disconnected during status check');
          rotationController.stop();
          _navigateToBLEError('Device disconnected');
          break;
        }

        // Read status bytes from UUID 0xAB07
        final statusBytes = await _readFromCharacteristic('AB07');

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

          // Update status flags based on provisioning flags
          _updateStatusFlags(statusValue);

          // Check for error flags first
          if (isFlagSet(statusValue, ProvisioningFlags.ERR_INVALID_WIFI_CRED)) {
            Logger.e('❌ Error: Invalid WiFi credentials');
            print('❌ Error: Invalid WiFi credentials');
            rotationController.stop();
            _navigateToBLEError('Invalid WiFi credentials. Please check your password.');
            break;
          }
          if (isFlagSet(statusValue, ProvisioningFlags.ERR_WIFI_CONN_FAILED)) {
            Logger.e('❌ Error: WiFi connection failed');
            print('❌ Error: WiFi connection failed');
            rotationController.stop();
            _navigateToBLEError('WiFi connection failed. Please check your network.');
            break;
          }
          if (isFlagSet(statusValue, ProvisioningFlags.ERR_PROV_FAILED)) {
            Logger.e('❌ Error: Provisioning failed');
            print('❌ Error: Provisioning failed');
            rotationController.stop();
            _navigateToBLEError('Provisioning failed. Please try again.');
            break;
          }
          if (isFlagSet(statusValue, ProvisioningFlags.ERR_PROV_RESET)) {
            Logger.e('❌ Error: Provisioning reset');
            print('❌ Error: Provisioning reset');
            rotationController.stop();
            _navigateToBLEError('Provisioning was reset. Please try again.');
            break;
          }

          // Check if PROV_SUCCESS is set
          if (isFlagSet(statusValue, ProvisioningFlags.PROV_SUCCESS)) {
            Logger.i('✅ PROV_SUCCESS flag detected! Checking AB08...');
            print('✅ PROV_SUCCESS flag detected! Checking AB08...');

            // Read AB08 status
            final ab08Bytes = await _readFromCharacteristic('AB08');

            if (ab08Bytes != null && ab08Bytes.isNotEmpty) {
              final ab08Value = ab08Bytes[0];
              Logger.i('📊 AB08 value: $ab08Value');
              print('📊 AB08 value: $ab08Value');

              if (ab08Value == 1) {
                Logger.i('✅ Device connected successfully! AB08 = 1');
                print('✅ Device connected successfully! AB08 = 1');
                
                // Stop animation
                rotationController.stop();
                
                // Navigate to BLE device connected screen (success)
                Get.offNamed(AppPages.bleDeviceConnected, arguments: {
                  'isError': false,
                });
                return;
              } else {
                Logger.w('⚠️ AB08 value is $ab08Value, expected 1. Device not fully connected.');
                print('⚠️ AB08 value is $ab08Value, expected 1. Device not fully connected.');
                rotationController.stop();
                _navigateToBLEError('Device not fully connected. AB08 = $ab08Value');
                break;
              }
            } else {
              Logger.w('⚠️ Could not read AB08 value');
              print('⚠️ Could not read AB08 value');
              rotationController.stop();
              _navigateToBLEError('Could not read device connection status');
              break;
            }
          }
        }

        // Wait before next check
        await Future.delayed(checkInterval);

      } catch (e, stackTrace) {
        Logger.e('Error checking provisioning status (attempt $attempt)', error: e, stackTrace: stackTrace);
        print('Error checking provisioning status (attempt $attempt): $e');
        
        // If it's a critical error, navigate to error screen
        if (attempt >= 5) { // After 5 failed attempts, show error
          rotationController.stop();
          _navigateToBLEError('Connection error: ${e.toString()}');
          break;
        }
        
        await Future.delayed(checkInterval);
      }
    }

    Logger.w('⚠️ Provisioning status check timed out after $maxAttempts attempts');
    print('⚠️ Provisioning status check timed out after $maxAttempts attempts');
    rotationController.stop();
    _navigateToBLEError('Provisioning timeout. Please check device connection.');
  }

  void _navigateToBLEError(String errorMessage) {
    Get.offNamed(AppPages.bleDeviceConnected, arguments: {
      'isError': true,
      'errorMessage': errorMessage,
    });
  }

  void _updateStatusFlags(int statusValue) {
    // Check WiFi Connected
    if (isFlagSet(statusValue, ProvisioningFlags.WIFI_CONNECTED)) {
      if (!isWifiConnected.value) {
        isWifiConnected.value = true;
        Logger.i('✅ WiFi Connected status updated');
      }
    }

    // Check Provisioning Started
    if (isFlagSet(statusValue, ProvisioningFlags.PROV_START_REQUESTED) ||
        isFlagSet(statusValue, ProvisioningFlags.PROV_IN_PROGRESS)) {
      if (!isProvisioningStarted.value) {
        isProvisioningStarted.value = true;
        Logger.i('✅ Provisioning Started status updated');
      }
    }

    // Check Provisioning Successful
    if (isFlagSet(statusValue, ProvisioningFlags.PROV_SUCCESS)) {
      if (!isProvisioningSuccessful.value) {
        isProvisioningSuccessful.value = true;
        Logger.i('✅ Provisioning Successful status updated');
      }
    }
  }

  Future<List<int>?> _readFromCharacteristic(String uuidSuffix) async {
    try {
      BluetoothCharacteristic? characteristic = _findCharacteristic(uuidSuffix);
      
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
      Logger.d('✅ Successfully read from UUID $uuidSuffix: ${value.length} bytes');
      return value;
      
    } catch (e) {
      Logger.e('Error reading from characteristic $uuidSuffix', error: e);
      return null;
    }
  }

  BluetoothCharacteristic? _findCharacteristic(String uuidSuffix) {
    if (services == null) return null;
    
    final targetUuid = uuidSuffix.toLowerCase();
    
    for (BluetoothService service in services!) {
      for (BluetoothCharacteristic characteristic in service.characteristics) {
        final charUuid = characteristic.uuid.toString().toLowerCase();
        if (charUuid.contains(targetUuid) || charUuid.endsWith(targetUuid)) {
          Logger.d('Found characteristic with UUID: ${characteristic.uuid}');
          return characteristic;
        }
      }
    }
    
    Logger.w('Characteristic with UUID suffix $uuidSuffix not found in any service');
    return null;
  }


  @override
  void onClose() {
    rotationController.dispose();
    super.onClose();
  }
}

