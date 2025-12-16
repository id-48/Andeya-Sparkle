import 'package:get/get.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../../../core/utils/logger.dart';
import 'enable_bluetooth_controller.dart';

class SearchingDeviceController extends GetxController {
  final RxBool isSearching = true.obs;
  final RxInt searchProgress = 0.obs;
  EnableBluetoothController? _bluetoothController;

  @override
  void onInit() {
    super.onInit();
    _initializeBluetoothListener();
  }

  void _initializeBluetoothListener() {
    try {
      // Get the existing EnableBluetoothController instance
      _bluetoothController = Get.find<EnableBluetoothController>();
      
      // Start scanning when this view is initialized
      _startScanningAndConnecting();
      
      // Listen to connection state changes
      _bluetoothController!.connectedDevice.listen((device) {
        if (device != null) {
          Logger.i('Device connected, navigating to device-connected view');
          isSearching.value = false;
          // Navigate to device-connected view (controller will handle the navigation)
          // The navigation is already handled in enable_bluetooth_controller
        }
      });

      // Listen to scanning state
      _bluetoothController!.isScanning.listen((scanning) {
        if (!scanning && _bluetoothController!.connectedDevice.value == null) {
          // Scanning stopped but no device connected
          // Keep searching state active
          Logger.i('Scanning stopped, waiting for connection');
        }
      });

      Logger.i('Bluetooth listener initialized');
    } catch (e) {
      Logger.e('Error initializing bluetooth listener', error: e);
      // Fallback: simulate searching if controller not found
      _startSearching();
    }
  }

  Future<void> retry() async {
    Logger.i("Retry triggered → full reset starting...");

    // cleanup bluetooth controller
    final bt = Get.find<EnableBluetoothController>();
    bt.fullCleanup();

    // delete this controller instance safely
    await Get.delete<SearchingDeviceController>(force: true);

    // recreate fresh controller instance
    final newController = Get.put(SearchingDeviceController());

    // start scanning again
    newController._startScanningAndConnecting();
  }


  Future<void> _startScanningAndConnecting() async {
    try {
      if (_bluetoothController == null) {
        _bluetoothController = Get.find<EnableBluetoothController>();
      }
      
      // Check if Bluetooth is enabled
      final state = await FlutterBluePlus.adapterState.first;
      if (state != BluetoothAdapterState.on) {
        Logger.w('Bluetooth is not enabled');
        return;
      }

      Logger.i('Starting Bluetooth scan from searching device view...');
      
      // Clear previous devices
      _bluetoothController!.discoveredDevices.clear();
      
      // Start scanning
      await _bluetoothController!.startScanning();
      
    } catch (e) {
      Logger.e('Error starting scan from searching device view', error: e);
    }
  }

  void _startSearching() {
    // Simulate searching progress (fallback)
    Future.delayed(const Duration(seconds: 1), () {
      searchProgress.value = 50;
    });
    
    Future.delayed(const Duration(seconds: 2), () {
      searchProgress.value = 100;
      isSearching.value = false;
    });
  }

  void onContinue() {
    Get.toNamed('/select-wifi');
  }
}
