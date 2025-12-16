import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../../core/utils/logger.dart';
import '../widgets/bluetooth_device_bottom_sheet.dart';

class EnableBluetoothController extends GetxController {
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  final RxList<BluetoothDevice> discoveredDevices = <BluetoothDevice>[].obs;
  final RxList<BluetoothDevice> spkDevices = <BluetoothDevice>[].obs;
  final RxBool isScanning = false.obs;
  final RxBool isBluetoothEnabled = false.obs;
  final Map<String, ScanResult> _deviceScanResults = {};
  final Rx<BluetoothDevice?> connectedDevice = Rx<BluetoothDevice?>(null);

  @override
  void onInit() {
    super.onInit();
    _checkBluetoothState();
    _listenToBluetoothState();
  }

  @override
  void onClose() {
    // Only stop scanning, but don't disconnect the device
    // Device should remain connected even when navigating away
    _stopScanning();
    super.onClose();
  }

  void _checkBluetoothState() async {
    try {
      BluetoothAdapterState state = await FlutterBluePlus.adapterState.first;
      isBluetoothEnabled.value = state == BluetoothAdapterState.on;
      Logger.i('Bluetooth state: $state');
    } catch (e) {
      Logger.e('Error checking Bluetooth state', error: e);
    }
  }

  void fullCleanup() {
    try {
      // Stop scanning
      _stopScanning();

      // Disconnect device if connected
      if (connectedDevice.value != null) {
        connectedDevice.value!.disconnect();
        connectedDevice.value = null;
      }

      // Clear lists
      discoveredDevices.clear();
      spkDevices.clear();

      Logger.i("Full cleanup done");
    } catch (e) {
      Logger.e("Cleanup error: $e");
    }
  }


  void _listenToBluetoothState() {
    FlutterBluePlus.adapterState.listen((state) {
      isBluetoothEnabled.value = state == BluetoothAdapterState.on;
      Logger.i('Bluetooth state changed: $state');
      if (state != BluetoothAdapterState.on) {
        _stopScanning();
      }
    });
  }

  Future<void> onBluetoothSettingTap() async {
    try {
      // Check and request Bluetooth permissions only
      await _requestBluetoothPermissions();

      // Check if Bluetooth is enabled
      BluetoothAdapterState state = await FlutterBluePlus.adapterState.first;
      
      if (state != BluetoothAdapterState.on) {
        Logger.w('Bluetooth is not enabled. Current state: $state');
        // Try to turn on Bluetooth
        await FlutterBluePlus.turnOn();
        // Wait a bit for Bluetooth to turn on
        await Future.delayed(const Duration(seconds: 2));
        state = await FlutterBluePlus.adapterState.first;
        
        if (state != BluetoothAdapterState.on) {
          Logger.e('Failed to enable Bluetooth');
          return;
        }
      }

      Logger.i('Bluetooth is enabled. Navigating to searching device view...');
      
      // Navigate to searching device view - connection logic will be handled there
      Get.toNamed('/searching-device');
      
    } catch (e, stackTrace) {
      print('Error Hi');

      Logger.e('Error in onBluetoothSettingTap', error: e, stackTrace: stackTrace);
    }
  }

  Future<void> _requestBluetoothPermissions() async {
    try {
      // Request location permission (required for Bluetooth scanning on Android)
      if (await Permission.location.isDenied) {
        await Permission.location.request();
      }
      
      // Request Bluetooth permission
      if (await Permission.bluetoothScan.isDenied) {
        await Permission.bluetoothScan.request();
      }
      
      if (await Permission.bluetoothConnect.isDenied) {
        await Permission.bluetoothConnect.request();
      }
      
      Logger.i('Bluetooth permissions checked');
    } catch (e) {
      Logger.e('Error requesting Bluetooth permissions', error: e);
    }
  }

  Future<void> startScanning() async {
    if (isScanning.value) {
      Logger.w('Scan already in progress');
      return;
    }

    try {
      isScanning.value = true;
      Logger.i('Starting Bluetooth scan...');

      // Navigate to searching device view when scanning starts
      Get.toNamed('/searching-device');

      // Start scanning with a timeout
      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 15),
        androidUsesFineLocation: true,
      );

      // Listen to scan results
      _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
        for (ScanResult result in results) {
          _onDeviceFound(result.device, result);
        }
      }, onError: (error) {
        Logger.e('Error during scan', error: error);
        isScanning.value = false;
      });

      // Stop scanning after timeout
      Future.delayed(const Duration(seconds: 15), () {
        _stopScanning();
        _handleSpkDevicesFound();
      });

    } catch (e, stackTrace) {
      Logger.e('Error starting scan', error: e, stackTrace: stackTrace);
      isScanning.value = false;
    }
  }

  void _onDeviceFound(BluetoothDevice device, ScanResult result) {
    // Check if device is already in the list
    if (discoveredDevices.any((d) => d.remoteId == device.remoteId)) {
      return;
    }

    // Add device to list
    discoveredDevices.add(device);
    
    // Store scan result for later use
    _deviceScanResults[device.remoteId.toString()] = result;

    // Print all device information
    _printDeviceInfo(device, result);

    // Collect SPK devices instead of auto-connecting
    final deviceName = device.platformName.toUpperCase();
    final advertisementName = result.advertisementData.advName.toUpperCase();
    final localName = result.advertisementData.localName.toUpperCase();
    
    if (deviceName.contains('SPK') || 
        advertisementName.contains('SPK') || 
        localName.contains('SPK')) {
      Logger.i('SPK device found: ${device.platformName}');
      if (!spkDevices.any((d) => d.remoteId == device.remoteId)) {
        spkDevices.add(device);
    }
  }
  }

  void _handleSpkDevicesFound() async {
    if (spkDevices.isEmpty) {
      Logger.w('No SPK devices found');
      return;
    }

    Logger.i('Found ${spkDevices.length} SPK device(s)');
    
    if (spkDevices.length == 1) {
      // Single SPK device - connect and navigate to device_connected_view
      await _connectToSingleDevice(spkDevices.first);
    } else {
      // Multiple SPK devices - navigate to device_connected_view
      // Pass device count, controller will access devices directly
      // For multiple devices, we'll use the first device's name or a default
      final firstDeviceName = spkDevices.isNotEmpty && spkDevices.first.platformName.isNotEmpty
          ? spkDevices.first.platformName
          : "Unknown";
      Get.toNamed('/device-connected', arguments: {
        'isMultiple': true,
        'spkDeviceCount': spkDevices.length,
        'deviceName': firstDeviceName,
      });
    }
  }

  Future<void> _connectToSingleDevice(BluetoothDevice device) async {
    try {
      // Connect to device
      await connectToDevice(device);
      
      // Navigate to device_connected_view with single device info
      if (connectedDevice.value != null) {
        Logger.i('Connected to single SPK device, navigating to device_connected');
        final deviceName = device.platformName.isNotEmpty ? device.platformName : "Unknown";
        Get.toNamed('/device-connected', arguments: {
          'device': device,
          'isMultiple': false,
          'deviceName': deviceName,
        });
      }
    } catch (e, stackTrace) {
      Logger.e('Error connecting to SPK device', error: e, stackTrace: stackTrace);
    }
  }

  void _printDeviceInfo(BluetoothDevice device, ScanResult result) {
    print('========================================');
    print('Bluetooth Device Found:');
    print('Device ID: ${device.remoteId}');
    print('Device Name: ${device.platformName.isNotEmpty ? device.platformName : "Unknown"}');
    print('Advertisement Name: ${result.advertisementData.advName}');
    print('Local Name: ${result.advertisementData.localName}');
    print('RSSI: ${result.rssi} dBm');
    print('Connectable: ${result.advertisementData.connectable}');
    print('Tx Power Level: ${result.advertisementData.txPowerLevel}');
    print('Manufacturer Data: ${result.advertisementData.manufacturerData}');
    print('Service UUIDs: ${result.advertisementData.serviceUuids}');
    print('Service Data: ${result.advertisementData.serviceData}');
    print('========================================');
  }

  Future<void> connectToDevice(BluetoothDevice device) async {
    try {
      print('========================================');
      print('Connecting to device: ${device.remoteId}');
      print('Device Name: ${device.platformName.isNotEmpty ? device.platformName : "Unknown"}');
      Logger.i('Connecting to device: ${device.remoteId}');
      
      await device.connect(
        timeout: const Duration(seconds: 15),
        license: License.free,
      );
      
      // Update connected device
      connectedDevice.value = device;
      
      // Listen to connection state changes
      device.connectionState.listen((state) {
        if (state == BluetoothConnectionState.disconnected) {
          print('Device disconnected: ${device.remoteId}');
          connectedDevice.value = null;
        }
      });
      
      print('✅ Connected to device: ${device.remoteId}');
      Logger.i('Connected to device: ${device.remoteId}');
      
      // Discover services
      List<BluetoothService> services = await device.discoverServices();
      print('Discovered ${services.length} services');
      Logger.i('Discovered ${services.length} services');
      
      print('========================================');
      print('ALL SERVICES:');
      print('========================================');
      
      List<String> unknownServiceUuids = [];
      BluetoothService? primaryService;
      
      for (BluetoothService service in services) {
        final serviceUuid = service.uuid.toString();
        final uuidLower = serviceUuid.toLowerCase();
        final isKnown = serviceUuid.isNotEmpty && 
                       !uuidLower.contains('unknown');
        
        print('----------------------------------------');
        print('Service UUID: $serviceUuid');
        print('Service Type: ${isKnown ? "Known" : "Unknown"}');
        print('Characteristics Count: ${service.characteristics.length}');
        
        Logger.i('Service UUID: ${service.uuid}');
        Logger.i('Service Characteristics: ${service.characteristics.length}');
        
        // Check for 0xAB04 service
        if (uuidLower.contains('ab04') || serviceUuid.contains('AB04')) {
          primaryService = service;
          print('✅ PRIMARY SERVICE FOUND: 0xAB04');
        }
        
        // Collect unknown service UUIDs
        if (!isKnown || uuidLower.contains('unknown')) {
          unknownServiceUuids.add(serviceUuid);
          print('⚠️ UNKNOWN SERVICE DETECTED:');
          print('   UUID: $serviceUuid');
          print('   Characteristics: ${service.characteristics.length}');
        }
        
        // Print characteristics
        for (var characteristic in service.characteristics) {
          print('  - Characteristic UUID: ${characteristic.uuid}');
          print('    Properties: ${characteristic.properties}');
        }
      }
      
      // Print unknown services at the end
      print('========================================');
      print('UNKNOWN SERVICES (Last):');
      print('========================================');
      if (unknownServiceUuids.isEmpty) {
        print('No unknown services found');
      } else {
        for (int i = 0; i < unknownServiceUuids.length; i++) {
          print('${i + 1}. UUID: ${unknownServiceUuids[i]}');
        }
      }
      
      // Process primary service (0xAB04) and extract WiFi names
      // Also check all services for characteristic with UUID ab04
      BluetoothCharacteristic? ab04Characteristic;
      
      // Search for characteristic with UUID ab04 in all services
      for (BluetoothService service in services) {
        for (var characteristic in service.characteristics) {
          final charUuid = characteristic.uuid.toString().toLowerCase();
          if (charUuid.contains('ab04')) {
            ab04Characteristic = characteristic;
            print('✅ FOUND CHARACTERISTIC UUID: ab04 in service: ${service.uuid}');
            break;
          }
        }
        if (ab04Characteristic != null) break;
      }
      
      if (primaryService != null) {
        print('========================================');
        print('PRIMARY SERVICE (0xAB04) - HEX VALUES:');
        print('========================================');
        await _processPrimaryService(primaryService);
      } else if (ab04Characteristic != null) {
        print('========================================');
        print('CHARACTERISTIC UUID (0xAB04) - HEX VALUES:');
        print('========================================');
        await _processAb04Characteristic(ab04Characteristic);
      } else {
        print('========================================');
        print('PRIMARY SERVICE (0xAB04) NOT FOUND');
        print('========================================');
      }
      
      print('========================================');
      print('Connection Summary:');
      print('Total Services: ${services.length}');
      print('Unknown Services: ${unknownServiceUuids.length}');
      print('========================================');
      
    } catch (e, stackTrace) {
      print('❌ Error connecting to device: $e');
      Logger.e('Error connecting to device', error: e, stackTrace: stackTrace);
      connectedDevice.value = null;
    }
  }
  
  Future<void> _processAb04Characteristic(BluetoothCharacteristic characteristic) async {
    try {
      print('Processing characteristic UUID: ${characteristic.uuid}');
      print('Properties: ${characteristic.properties}');
      
      if (characteristic.properties.read) {
        try {
          // Read the value from ab04 characteristic
          List<int> value = await characteristic.read();
          
          if (value.isNotEmpty) {
            // Convert to hex string with hyphens (as shown in screenshot)
            String hexString = value.map((byte) => 
              byte.toRadixString(16).padLeft(2, '0').toUpperCase()
            ).join('-');
            
            print('Hex Value (0x): $hexString');
            print('Raw Bytes: $value');
            print('Total Bytes: ${value.length}');
            
            // Parse the data - format appears to be: index;WiFiName;RSSI;index;WiFiName;RSSI;...
            String parsedString = String.fromCharCodes(value);
            print('Parsed String: "$parsedString"');
            
            // Extract WiFi names from the parsed string
            List<String> wifiNames = _parseWifiNamesFromString(parsedString);
            print('Parsed String: "$parsedString"');

            // Also try extracting from hex
            List<String> extractedFromHex = _extractWifiNames(value);
            wifiNames.addAll(extractedFromHex);
            
            // Remove duplicates and print all WiFi names in list
            List<String> uniqueWifiNames = wifiNames.toSet().toList();
            uniqueWifiNames.sort();
            
            print('========================================');
            print('WiFi NAMES LIST:');
            print('========================================');
            if (uniqueWifiNames.isEmpty) {
              print('No WiFi names found in hex values');
            } else {
              print('Total WiFi Networks Found: ${uniqueWifiNames.length}');
              for (int i = 0; i < uniqueWifiNames.length; i++) {
                print('${i + 1}. ${uniqueWifiNames[i]}');
              }
            }
            print('========================================');
          } else {
            print('No value in ab04 characteristic');
          }
        } catch (e) {
          print('Error reading ab04 characteristic: $e');
        }
      } else {
        print('ab04 characteristic cannot be read');
      }
    } catch (e, stackTrace) {
      print('Error processing ab04 characteristic: $e');
      Logger.e('Error processing ab04 characteristic', error: e, stackTrace: stackTrace);
    }
  }
  
  List<String> _parseWifiNamesFromString(String data) {
    List<String> wifiNames = [];
    try {
      // Format: "0;CCIT02;-32;1;CCT 4g;-50;2;Jio_4G;-51;3;Jio_5G;-53;4;Dhruvisha;-60"
      // Pattern: index;WiFiName;RSSI;index;WiFiName;RSSI;...
      
      List<String> parts = data.split(';');
      
      for (int i = 0; i < parts.length; i += 3) {
        if (i + 1 < parts.length) {
          String wifiName = parts[i + 1].trim();
          // Validate WiFi name
          if (wifiName.isNotEmpty && 
              wifiName.length >= 2 && 
              wifiName.length <= 32 &&
              _isValidWifiName(wifiName) &&
              !wifiNames.contains(wifiName)) {
            wifiNames.add(wifiName);
          }
        }
      }
      
      // Also try to find WiFi names that might not follow the exact pattern
      // Look for strings that look like WiFi names
      final wifiPattern = RegExp(r'[A-Za-z0-9\s\-_]{2,32}');
      final matches = wifiPattern.allMatches(data);
      for (var match in matches) {
        String potentialName = match.group(0)!.trim();
        // Skip if it's just a number or RSSI value
        if (!potentialName.startsWith('-') && 
            !RegExp(r'^-?\d+$').hasMatch(potentialName) &&
            _isValidWifiName(potentialName) &&
            potentialName.length >= 2 &&
            !wifiNames.contains(potentialName)) {
          wifiNames.add(potentialName);
        }
      }
      
    } catch (e) {
      print('Error parsing WiFi names from string: $e');
    }
    return wifiNames;
  }
  
  Future<void> _processPrimaryService(BluetoothService service) async {
    try {
      print('Processing service: ${service.uuid}');
      print('Characteristics: ${service.characteristics.length}');
      
      List<String> wifiNames = [];
      BluetoothCharacteristic? ab04Characteristic;
      
      // First, find the characteristic with UUID "ab04"
      for (var characteristic in service.characteristics) {
        final charUuid = characteristic.uuid.toString().toLowerCase();
        print('----------------------------------------');
        print('Characteristic UUID: ${characteristic.uuid}');
        print('Properties: ${characteristic.properties}');
        print('characteristicUuid: ${characteristic.characteristicUuid}');
        print('instanceId: ${characteristic.instanceId}');
        print('primaryServiceUuid: ${characteristic.primaryServiceUuid}');
        print('serviceUuid: ${characteristic.serviceUuid}');




        if (characteristic.uuid == 'ab04') {
          ab04Characteristic = characteristic;
          print('✅ FOUND CHARACTERISTIC UUID: ab04');
        }
      }
      
      // Process all characteristics for hex values
      for (var characteristic in service.characteristics) {
        // Check if characteristic can be read
        if (characteristic.properties.read) {
          try {
            // Read the value
            List<int> value = await characteristic.read();
            
            if (value.isNotEmpty) {
              // Convert to hex string
              String hexString = value.map((byte) => 
                byte.toRadixString(16).padLeft(2, '0').toUpperCase()
              ).join(' ');
              
              print('Hex Value (0x): $hexString');
              print('Raw Bytes: $value');
            }
          } catch (e) {
            print('Error reading characteristic: $e');
          }
        }
      }
      
      // Specifically process the ab04 characteristic for WiFi names
      if (ab04Characteristic != null) {
        print('========================================');
        print('PROCESSING CHARACTERISTIC UUID: ab04');
        print('========================================');
        
        if (ab04Characteristic.properties.read) {
          try {
            // Read the value from ab04 characteristic
            List<int> value = await ab04Characteristic.read();
            
            if (value.isNotEmpty) {
              // Convert to hex string
              String hexString = value.map((byte) => 
                byte.toRadixString(16).padLeft(2, '0').toUpperCase()
              ).join(' ');
              
              print('Hex Value (0x): $hexString');
              print('Raw Bytes: $value');
              print('Total Bytes: ${value.length}');
              
              // Extract WiFi names from the data
              List<String> extractedNames = _extractWifiNames(value);
              if (extractedNames.isNotEmpty) {
                wifiNames.addAll(extractedNames);
                print('WiFi Names Extracted: ${extractedNames.length}');
              }
              
              // Also try to parse as string
              try {
                String asString = String.fromCharCodes(value.where((b) => b >= 32 && b <= 126));
                if (asString.isNotEmpty && asString.length > 2) {
                  print('As String: $asString');
                }
              } catch (e) {
                // Ignore string conversion errors
              }
            } else {
              print('No value in ab04 characteristic');
            }
          } catch (e) {
            print('Error reading ab04 characteristic: $e');
          }
        } else {
          print('ab04 characteristic cannot be read');
        }
      } else {
        print('========================================');
        print('CHARACTERISTIC UUID ab04 NOT FOUND');
        print('========================================');
      }
      
      // Remove duplicates and print all WiFi names in list
      List<String> uniqueWifiNames = wifiNames.toSet().toList();
      uniqueWifiNames.sort();
      
      print('========================================');
      print('WiFi NAMES LIST:');
      print('========================================');
      if (uniqueWifiNames.isEmpty) {
        print('No WiFi names found in hex values');
      } else {
        print('Total WiFi Networks Found: ${uniqueWifiNames.length}');
        for (int i = 0; i < uniqueWifiNames.length; i++) {
          print('${i + 1}. ${uniqueWifiNames[i]}');
        }
      }
      print('========================================');
      
    } catch (e, stackTrace) {
      print('Error processing primary service: $e');
      Logger.e('Error processing primary service', error: e, stackTrace: stackTrace);
    }
  }
  
  List<String> _extractWifiNames(List<int> bytes) {
    List<String> wifiNames = [];
    try {
      // Try to find printable strings in the byte array
      String currentString = '';
      
      for (int byte in bytes) {
        // Check if byte is printable ASCII
        if (byte >= 32 && byte <= 126) {
          currentString += String.fromCharCode(byte);
        } else {
          // If we have a string of reasonable length, save it
          if (currentString.length >= 3 && currentString.length <= 32) {
            // Check if it looks like a WiFi name (contains alphanumeric and common WiFi chars)
            String trimmed = currentString.trim();
            if (_isValidWifiName(trimmed) && !wifiNames.contains(trimmed)) {
              wifiNames.add(trimmed);
            }
          }
          currentString = '';
        }
      }
      
      // Check last string
      if (currentString.length >= 3 && currentString.length <= 32) {
        String trimmed = currentString.trim();
        if (_isValidWifiName(trimmed) && !wifiNames.contains(trimmed)) {
          wifiNames.add(trimmed);
        }
      }
      
      // Also try to extract from the entire byte array as UTF-8
      try {
        String fullString = String.fromCharCodes(bytes);
        // Look for potential WiFi names in the full string
        final wifiPattern = RegExp(r'[a-zA-Z0-9\s\-_]{3,32}');
        final matches = wifiPattern.allMatches(fullString);
        for (var match in matches) {
          String potentialName = match.group(0)!.trim();
          if (_isValidWifiName(potentialName) && 
              potentialName.length >= 3 && 
              !wifiNames.contains(potentialName)) {
            wifiNames.add(potentialName);
          }
        }
      } catch (e) {
        // Ignore UTF-8 conversion errors
      }
      
      return wifiNames;
    } catch (e) {
      return [];
    }
  }
  
  bool _isValidWifiName(String name) {
    // WiFi names typically contain alphanumeric, dash, underscore, and spaces
    final wifiNamePattern = RegExp(r'^[a-zA-Z0-9\s\-_]+$');
    return wifiNamePattern.hasMatch(name) && 
           name.trim().isNotEmpty &&
           !name.trim().startsWith('0x') &&
           !name.trim().startsWith('0X');
  }
  
  Future<void> disconnectDevice() async {
    try {
      final device = connectedDevice.value;
      if (device == null) {
        print('No device connected to disconnect');
        return;
      }
      
      print('========================================');
      print('Disconnecting from device: ${device.remoteId}');
      print('Device Name: ${device.platformName.isNotEmpty ? device.platformName : "Unknown"}');
      Logger.i('Disconnecting from device: ${device.remoteId}');
      
      await device.disconnect();
      
      print('✅ Disconnected from device: ${device.remoteId}');
      Logger.i('Disconnected from device: ${device.remoteId}');
      
      // Clear connected device
      connectedDevice.value = null;
      
      print('========================================');
      
    } catch (e, stackTrace) {
      print('❌ Error disconnecting from device: $e');
      Logger.e('Error disconnecting from device', error: e, stackTrace: stackTrace);
    }
  }
  
  void _showDeviceBottomSheet() {
    if (discoveredDevices.isNotEmpty) {
      Get.bottomSheet(
        const BluetoothDeviceBottomSheet(),
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
      );
    }
  }

  void _stopScanning() {
    if (isScanning.value) {
      FlutterBluePlus.stopScan();
      _scanSubscription?.cancel();
      _scanSubscription = null;
      isScanning.value = false;
      Logger.i('Bluetooth scan stopped');
      // Don't show bottom sheet - devices will auto-connect if SPK found
    }
  }
  
  // Public method to show bottom sheet manually
  void showDeviceBottomSheet() {
    _showDeviceBottomSheet();
  }
}
