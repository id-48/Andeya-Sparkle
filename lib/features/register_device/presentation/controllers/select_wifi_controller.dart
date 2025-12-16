import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:get/get.dart';
import '../../../../core/utils/logger.dart';
import 'enable_bluetooth_controller.dart';
import '../views/select_wifi_view.dart';

class SelectWifiController extends GetxController {
  final RxList<WifiNetwork> wifiNetworks = <WifiNetwork>[].obs;
  final RxInt selectedWifiIndex = (-1).obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadWifiNetworks();
  }

  Future<void> _loadWifiNetworks() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Get the connected Bluetooth device from EnableBluetoothController
      EnableBluetoothController? bluetoothController;
      try {
        if (Get.isRegistered<EnableBluetoothController>()) {
          bluetoothController = Get.find<EnableBluetoothController>();
        } else {
          errorMessage.value = 'Bluetooth controller not available';
          return;
        }
      } catch (e) {
        Logger.e('Error accessing EnableBluetoothController', error: e);
        errorMessage.value = 'Bluetooth controller not available';
        return;
      }

      final connectedDevice = bluetoothController.connectedDevice.value;

      if (connectedDevice == null) {
        errorMessage.value = 'No Bluetooth device connected';
        return;
      }

      Logger.i('Loading WiFi networks from Bluetooth device');

      // Discover services if not already discovered
      List<BluetoothService> services = await connectedDevice.discoverServices();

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
        errorMessage.value = 'WiFi characteristic not found';
        return;
      }

      if (!ab04Characteristic.properties.read) {
        errorMessage.value = 'WiFi characteristic cannot be read';
        return;
      }

      // Read WiFi data from characteristic
      List<int> value = await ab04Characteristic.read();
      
      if (value.isEmpty) {
        errorMessage.value = 'No WiFi data received';
        return;
      }

      // Parse the string format: "index;SSID;signal_strength;index;SSID;signal_strength;..."
      String parsedString = String.fromCharCodes(value);
      Logger.d('Parsed WiFi string: "$parsedString"');

      // Parse WiFi networks from the string
      List<WifiNetwork> networks = _parseWifiNetworks(parsedString);
      
      if (networks.isEmpty) {
        errorMessage.value = 'No WiFi networks found';
        return;
      }

      // Sort by index
      networks.sort((a, b) => a.index.compareTo(b.index));
      
      wifiNetworks.value = networks;
      
      Logger.i('Loaded ${networks.length} WiFi networks');
      
    } catch (e, stackTrace) {
      Logger.e('Error loading WiFi networks', error: e, stackTrace: stackTrace);
      errorMessage.value = 'Failed to load WiFi networks: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  List<WifiNetwork> _parseWifiNetworks(String data) {
    List<WifiNetwork> networks = [];
    
    try {
      // Format: "0;CCIT02;-33;1;CC IT 4G;-50;2;Jio_4G;-52;3;Jio_5G;-52;4;KIYANA-4G;-60"
      // Pattern: index;SSID;signal_strength;index;SSID;signal_strength;...
      
      List<String> parts = data.split(';');
      
      // Each WiFi entry has 3 parts: index, SSID, signal_strength
      for (int i = 0; i < parts.length; i += 3) {
        if (i + 2 < parts.length) {
          try {
            // Parse index
            int index = int.parse(parts[i].trim());
            
            // Parse SSID
            String ssid = parts[i + 1].trim();
            
            // Parse signal strength
            int signalStrength = int.parse(parts[i + 2].trim());
            
            // Validate SSID
            if (ssid.isNotEmpty && ssid.length >= 2 && ssid.length <= 32) {
              networks.add(WifiNetwork(
                index: index,
                name: ssid,
                isSecured: true, // Assume secured by default
                signalStrength: signalStrength,
              ));
              
              Logger.d('Parsed WiFi: Index=$index, SSID="$ssid", Signal=$signalStrength dBm');
            }
          } catch (e) {
            Logger.w('Error parsing WiFi entry at index $i: $e');
            // Continue to next entry
          }
        }
      }
    } catch (e) {
      Logger.e('Error parsing WiFi networks from string', error: e);
    }
    
    return networks;
  }

  Future<void> refreshWifiList() async {
    await _loadWifiNetworks();
  }

  void selectWifi(int listIndex) {
    if (listIndex < 0 || listIndex >= wifiNetworks.length) {
      return;
    }
    
    selectedWifiIndex.value = listIndex;
    final wifi = wifiNetworks[listIndex];
    
    // Pass the original device index, not the list index
    Get.toNamed('/enter-wifi-password', arguments: {
      'ssid': wifi.name,
      'wifiIndex': wifi.index, // Use the original index from device
    });
  }
}
