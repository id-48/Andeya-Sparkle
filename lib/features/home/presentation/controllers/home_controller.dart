import 'package:get/get.dart' hide Response;
import 'dart:convert';
import '../../../../core/constants/clarity_config.dart';
import '../../../../core/services/token_storage_service.dart';
import '../../../../core/utils/translation_helper.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/services/toast_service.dart';
import '../../../../core/services/clarity_service.dart';
import '../../../../core/services/device_service.dart';
import '../../../../core/services/anedya_service.dart';
import '../../../../core/models/device_model.dart';
import '../../../../core/models/unit_details.dart';
import '../../../../core/models/tds_data_model.dart';
import '../../../../core/utils/preference_utils.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/services/api_client.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;
import '../../../../routes/app_pages.dart';

class HomeController extends GetxController {
  
  final RxBool isLoading = false.obs;
  final RxList<DeviceModel> devices = <DeviceModel>[].obs;
  final RxList<DeviceModel> sharedDevices = <DeviceModel>[].obs;
  final RxBool isSharedDevicesLoading = false.obs;
  final Rx<UnitDetails?> selectedUnitDetails = Rx<UnitDetails?>(null);
  final Rx<DeviceModel?> selectedDevice = Rx<DeviceModel?>(null);
  final RxList<TdsDataPoint> tdsDataPoints = <TdsDataPoint>[].obs;
  final RxString waterConsumptionValue = '-'.obs;
  final RxMap<String, String> filterIndicatorLevels = <String, String>{}.obs;
  final RxBool showFilterIndicators = false.obs;
  final DeviceService _deviceService = DeviceService();
  final AnedyaService _anedyaService = AnedyaService();
  
  @override
  void onInit() {
    super.onInit();
    ClarityService.to.trackScreenView(ClarityConfig.screenHome);
    _initializeHome();
  }

  /// Load saved devices from local storage
  void _loadSavedDevices() {
    try {
      final savedDevicesJson = PreferenceUtils.getString('saved_devices');
      if (savedDevicesJson != null && savedDevicesJson.isNotEmpty) {
        final List<dynamic> devicesList = json.decode(savedDevicesJson);
        final savedDevices = devicesList.map((deviceJson) {
          return DeviceModel(
            id: deviceJson['id'] ?? '',
            name: deviceJson['name'] ?? '',
            imagePath: deviceJson['imagePath'] ?? '',
            status: deviceJson['status'] == 'active' ? DeviceStatus.active : DeviceStatus.inactive,
            hasSettingsIcon: deviceJson['hasSettingsIcon'] ?? false,
            bannerText: deviceJson['bannerText'],
            features: deviceJson['features'] != null ? List<String>.from(deviceJson['features']) : null,
            createdAt: deviceJson['createdAt'],
            updatedAt: deviceJson['updatedAt'],
          );
        }).toList();
        
        devices.value = savedDevices;
        Logger.d('Loaded ${savedDevices.length} saved devices from local storage');
      }
    } catch (e) {
      Logger.e('Error loading saved devices', error: e);
      devices.value = [];
    }
  }

  /// Save devices to local storage
  void _saveDevicesLocally(List<DeviceModel> devicesList) {
    try {
      final devicesJson = devicesList.map((device) => {
        'id': device.id,
        'name': device.name,
        'imagePath': device.imagePath,
        'status': device.status == DeviceStatus.active ? 'active' : 'inactive',
        'hasSettingsIcon': device.hasSettingsIcon,
        'bannerText': device.bannerText,
        'features': device.features,
        'createdAt': device.createdAt,
        'updatedAt': device.updatedAt,
      }).toList();
      
      final jsonString = json.encode(devicesJson);
      PreferenceUtils.setString('saved_devices', jsonString);
      Logger.d('Saved ${devicesList.length} devices to local storage');
    } catch (e) {
      Logger.e('Error saving devices locally', error: e);
    }
  }
  
  Future<void> _initializeHome() async {
    try {
      isLoading.value = true;
      Logger.user('Home screen initialized');
      
      // 1) Fetch access token first
      await _fetchAccessToken();

      // First load saved devices for immediate display
      _loadSavedDevices();
      
      // Then load fresh data from API in background
      await _loadInitialData();
    } catch (e) {
      Logger.e('Error initializing home', error: e);
      ToastService.error(Tr.unknownError);
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetch access token and store as variableToken and variableTokenId
  Future<void> _fetchAccessToken() async {
    try {
      final jwt = await TokenStorageService().getJWTToken();
      if (jwt == null || jwt.isEmpty) {
        Logger.w('JWT token not found. Skipping getAccessToken call.');
        return;
      }

      final api = ApiClient();
      final Response<Map<String, dynamic>> res = await api.get<Map<String, dynamic>>(
        ApiEndpoints.getAccessToken,
        headers: {
          'Authorization': 'Bearer $jwt',
        },
      );

      if (res.statusCode == 200 || res.statusCode == 201) {
        final data = res.data ?? {};
        final success = data['success'] == true;
        if (success) {
          final tokenId = (data['tokenId'] ?? '').toString();
          final token = (data['token'] ?? '').toString();
          // Save locally
          PreferenceUtils.setString('variableTokenId', tokenId);
          PreferenceUtils.setString('variableToken', token);
          Logger.d('getAccessToken success. variableTokenId: $tokenId, token len: ${token.length}');
        } else {
          Logger.w('getAccessToken unsuccessful: ${data['error'] ?? ''}');
        }
      } else {
        if (res.statusCode == 401) {
          Get.offAllNamed(AppPages.login);
          return;
        }
        Logger.w('getAccessToken failed with status: ${res.statusCode}');
      }
    } catch (e, st) {
      Logger.e('Error fetching access token', error: e, stackTrace: st);
    }
  }
  
  Future<void> _loadInitialData() async {
    await _loadDevices();
  }

  /// Load devices from API
  Future<void> _loadDevices() async {
    try {
      Logger.d('Loading devices from API');
      final deviceList = await _deviceService.getInitialDevices();
      devices.value = deviceList;
      
      // Save the fresh data to local storage
      _saveDevicesLocally(deviceList);
      
      // Load details for the first device by default
      if (deviceList.isNotEmpty && selectedDevice.value == null) {
        await loadUnitDetails(deviceList.first);
      }
      
      Logger.d('Loaded ${deviceList.length} devices from API and saved locally');
    } catch (e) {
      Logger.e('Error loading devices', error: e);
      // Don't show error toast for background loading
      // Just log the error and continue with saved data
    }
  }

  /// Refresh devices data
  Future<void> refreshDevices() async {
    try {
      Logger.d('Refreshing devices data');
      await _loadDevices();
      Logger.d('Devices data refreshed successfully');
    } catch (e) {
      Logger.e('Error refreshing devices', error: e);
      // Handle error silently for background refresh
    }
  }

  /// Get devices data (shows saved data immediately, then refreshes from API)
  Future<List<DeviceModel>> getDevicesData() async {
    // First return saved data if available
    if (devices.isNotEmpty) {
      Logger.d('Returning saved devices data: ${devices.length} devices');
      return devices;
    }
    
    // If no saved data, try to load from API
    try {
      isLoading.value = true;
      await _loadDevices();
      isLoading.value = false;
      return devices;
    } catch (e) {
      Logger.e('Error loading devices data', error: e);
      isLoading.value = false;
      return [];
    }
  }

  /// Force refresh devices data (for bottom sheet)
  Future<void> forceRefreshDevices() async {
    try {
      Logger.d('Force refreshing devices data');
      isLoading.value = true;
      await _loadDevices();
      Logger.d('Devices data force refreshed successfully');
    } catch (e) {
      Logger.e('Error force refreshing devices', error: e);
      // Handle error silently
    } finally {
      isLoading.value = false;
    }
  }

  /// Load shared devices from API
  Future<void> loadSharedDevices() async {
    try {
      Logger.d('Loading shared devices from API');
      isSharedDevicesLoading.value = true;
      final sharedDeviceList = await _deviceService.getInitialSharedDevices();
      sharedDevices.value = sharedDeviceList;
      Logger.d('Loaded ${sharedDeviceList.length} shared devices from API');
    } catch (e) {
      Logger.e('Error loading shared devices', error: e);
      final errorMessage = e.toString().replaceAll('Exception: ', '');
      ToastService.error(errorMessage.isNotEmpty ? errorMessage : 'Failed to load shared devices');
    } finally {
      isSharedDevicesLoading.value = false;
    }
  }

  /// Get shared devices data (shows data immediately if available)
  Future<List<DeviceModel>> getSharedDevicesData() async {
    // First return saved data if available
    if (sharedDevices.isNotEmpty) {
      Logger.d('Returning saved shared devices data: ${sharedDevices.length} devices');
      return sharedDevices;
    }
    
    // If no saved data, try to load from API
    try {
      isSharedDevicesLoading.value = true;
      await loadSharedDevices();
      isSharedDevicesLoading.value = false;
      return sharedDevices;
    } catch (e) {
      Logger.e('Error loading shared devices data', error: e);
      isSharedDevicesLoading.value = false;
      return [];
    }
  }
  
  Future<void> refreshData() async {
    try {
      isLoading.value = true;
      ClarityService.to.trackUserAction(ClarityConfig.actionRefreshData);
      await _loadInitialData();
    } catch (e) {
      Logger.e('Error refreshing data', error: e);
      ClarityService.to.trackError(ClarityConfig.errorRefreshData, e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// Load unit details for a specific device
  Future<void> loadUnitDetails(DeviceModel device) async {
    try {
      print('\n🟢 ========== LOADING UNIT DETAILS ==========');
      print('Device: ${device.name} (ID: ${device.id})');
      
      Logger.d('Loading unit details for device: ${device.name}');
      isLoading.value = true;
      
      // Store the selected unitId in SharedPreferences for sharing functionality
      await PreferenceUtils.setString('selected_unit_id', device.id);
      Logger.d('Stored selected unitId: ${device.id} in SharedPreferences');
      
      final unitDetails = await _deviceService.getUnitDetails(unitId: device.id);
      selectedUnitDetails.value = unitDetails;
      selectedDevice.value = device;
      
      print('✅ Unit details loaded successfully');
      print('Unit Name: ${unitDetails.unitName}');
      print('Node ID: ${unitDetails.nodeId}');
      print('==========================================\n');
      
      Logger.d('Unit details loaded successfully for: ${unitDetails.unitName}');
      
      // Fire subsequent API calls in parallel (do not await)
      print('🔄 Now calling fetchTdsData() for last 24 hours...\n');
      fetchTdsData();

      print('🔄 Now calling fetchWaterConsumptionData()...\n');
      fetchWaterConsumptionData();

      print('🔄 Now calling fetchFilterIndicatorLevels()...\n');
      fetchFilterIndicatorLevels();
    } catch (e) {
      print('\n❌ ERROR loading unit details: $e\n');
      Logger.e('Error loading unit details', error: e);
      ToastService.error('Failed to load device details');
    } finally {
      isLoading.value = false;
    }
  }

  /// Select a different device and load its details
  Future<void> selectDevice(DeviceModel device) async {
    if (selectedDevice.value?.id != device.id) {
      await loadUnitDetails(device);
    }
  }

  /// Fetch TDS data from Anedya API
  Future<void> fetchTdsData() async {
    try {
      print('\n🔵 ========== FETCHING TDS DATA START ==========');
      
      // Get the nodeId from selected unit details
      final nodeId = selectedUnitDetails.value?.nodeId;
      
      print('📍 Node ID from unit details: $nodeId');
      
      if (nodeId == null || nodeId.isEmpty) {
        print('❌ No nodeId available to fetch TDS data');
        Logger.w('No nodeId available to fetch TDS data');
        return;
      }

      print('✅ Node ID found: $nodeId');
      print('📊 Calling Anedya API with:');
      print('  - variable: tds1');
      print('  - nodes: [$nodeId]');
      print('  - from/to: last 24 hours (calculated automatically)');
      print('  - limit: 10');
      print('  - order: desc');
      
      // Call Anedya API with all parameters
      final response = await _anedyaService.getTdsData(
        variable: 'tds1',
        nodes: [nodeId],
        limit: 10, // Optional: limit number of records
        order: 'desc', // Optional: order
      );

      // Print the response as requested
      print('\n✅ ========== TDS DATA RESPONSE SUCCESS ==========');
      print(response);
      print('==================================================\n');
      
      // Parse and store TDS data points for graph
      if (response['success'] == true && response['data'] != null) {
        final Map<String, dynamic> dataMap = response['data'];
        final List<TdsDataPoint> allPoints = [];
        
        // Extract data points from all nodes
        dataMap.forEach((nodeId, dataPoints) {
          if (dataPoints is List) {
            for (var point in dataPoints) {
              allPoints.add(TdsDataPoint.fromJson(point));
            }
          }
        });
        
        // Sort by timestamp ascending for graph
        allPoints.sort((a, b) => a.timestamp.compareTo(b.timestamp));
        
        tdsDataPoints.value = allPoints;
        print('📊 Stored ${allPoints.length} TDS data points for graph');
      } else {
        // On unsuccessful response, clear data so card hides
        tdsDataPoints.clear();
      }
      
    } catch (e, st) {
      print('\n❌ ========== ERROR FETCHING TDS DATA ==========');
      print('Error: $e');
      print('StackTrace: $st');
      print('================================================\n');
      Logger.e('Error fetching TDS data', error: e, stackTrace: st);
      // Ensure card hides on error
      tdsDataPoints.clear();
      // Do not show toast on failure; keep TDS card hidden when no data
    }
  }

  /// Fetch Water Consumption data from Anedya API
  Future<void> fetchWaterConsumptionData() async {
    try {
      print('\n💧 ========== FETCHING WATER CONSUMPTION DATA START ==========');
      
      // Get the nodeId from selected unit details
      final nodeId = selectedUnitDetails.value?.nodeId;
      final readableParams = selectedUnitDetails.value?.dataDefinitions.readableparams;
      
      print('📍 Node ID from unit details: $nodeId');
      print('📍 Readable Params: $readableParams');
      
      if (nodeId == null || nodeId.isEmpty) {
        print('❌ No nodeId available to fetch Water Consumption data');
        Logger.w('No nodeId available to fetch Water Consumption data');
        return;
      }

      // Check if WaterCons exists in readableparams
      final waterConsParam = readableParams?.waterConsumption;
      
      if (waterConsParam == null) {
        print('❌ WaterCons not found in readableparams - Water Consumption card will not be displayed');
        Logger.w('WaterCons not found in readableparams');
        return;
      }

      print('✅ Node ID found: $nodeId');
      print('✅ Water Consumption parameter found in readableparams');
      print('💧 Calling Anedya API with:');
      print('  - variable: WaterCons');
      print('  - nodes: [$nodeId]');
      
      // Call Anedya API for water consumption data
      // Using 'WaterCons' as the variable name (similar to 'tds1' for TDS)
      final response = await _anedyaService.getWaterConsumptionData(
        variable: 'WaterCons',
        nodes: [nodeId],
      );

      // Print the response as requested
      print('\n✅ ========== WATER CONSUMPTION DATA RESPONSE SUCCESS ==========');
      print(response);
      print('================================================================\n');
      
      // Parse and store water consumption value
      if (response['success'] == true && response['data'] != null) {
        final data = response['data'];
        
        // Handle both List and Map formats
        if (data is List && data.isNotEmpty) {
          final firstData = data.first;
          final value = firstData['value'];
          waterConsumptionValue.value = value?.toString() ?? '-';
          print('💧 Stored water consumption value from List: ${waterConsumptionValue.value}');
        } else if (data is Map) {
          // If data is a Map, extract value from first node
          final dataMap = data as Map<String, dynamic>;
          if (dataMap.isNotEmpty) {
            final firstNodeData = dataMap.values.first;
            if (firstNodeData is List && firstNodeData.isNotEmpty) {
              final value = firstNodeData.first['value'];
              waterConsumptionValue.value = value?.toString() ?? '-';
              print('💧 Stored water consumption value from Map: ${waterConsumptionValue.value}');
            } else if (firstNodeData is Map) {
              final value = firstNodeData['value'];
              waterConsumptionValue.value = value?.toString() ?? '-';
              print('💧 Stored water consumption value from Map value: ${waterConsumptionValue.value}');
            }
          }
        }
      } else {
        // Unsuccessful response: clear value so card hides
        waterConsumptionValue.value = '-';
      }
      
    } catch (e, st) {
      print('\n❌ ========== ERROR FETCHING WATER CONSUMPTION DATA ==========');
      print('Error: $e');
      print('StackTrace: $st');
      print('==============================================================\n');
      Logger.e('Error fetching Water Consumption data', error: e, stackTrace: st);
      // Ensure card hides on error
      waterConsumptionValue.value = '-';
      // Do not show toast; keep default value so card stays hidden
    }
  }

  /// Fetch Filter Indicator Level data from API
  Future<void> fetchFilterIndicatorLevels() async {
    try {
      print('\n🔧 ========== FETCHING FILTER INDICATOR LEVELS START ==========');
      
      // Get the nodeId from selected unit details
      final nodeId = selectedUnitDetails.value?.nodeId;
      final filterAttributes = selectedUnitDetails.value?.dataDefinitions.filterAttributes;
      
      print('📍 Node ID from unit details: $nodeId');
      print('📍 Filter Attributes: $filterAttributes');
      
      if (nodeId == null || nodeId.isEmpty) {
        print('❌ No nodeId available to fetch Filter Indicator Levels');
        Logger.w('No nodeId available to fetch Filter Indicator Levels');
        return;
      }

      // Check if filterGroup1 exists in filterAttributes
      final filterGroup1 = filterAttributes?.filterGroup1;
      
      if (filterGroup1 == null) {
        print('❌ filterGroup1 not found in filterAttributes - Filter Indicator Levels will not be fetched');
        Logger.w('filterGroup1 not found in filterAttributes');
        return;
      }

      print('✅ Node ID found: $nodeId');
      print('✅ Filter Group1 found in filterAttributes');
      print('🔧 Calling getValue API for filterGroup1...');
      
      // Clear existing indicator levels and hide indicators until success
      filterIndicatorLevels.clear();
      showFilterIndicators.value = false;
      
      // Get filters from filterGroup1
      final filters = filterGroup1.groupDefinition.filters;
      if (filters.isNotEmpty) {
        print('📊 Found ${filters.length} filters to fetch indicator levels for');
        
        try {
          // Fetch filterGroup1 value which contains all filter levels as JSON string
          final response = await _getFilterIndicatorLevel(
            nodeId: nodeId,
            filterKey: "filterGroup1",
          );
          
          print('📥 Raw API Response: $response');
          
          if (response['success'] == true && response['value'] != null) {
            final valueString = response['value'].toString();
            print('📝 Raw Value String: $valueString');
            
            try {
              // Parse the JSON string to get individual filter levels
              final Map<String, dynamic> valueMap = json.decode(valueString);
              print('📋 Parsed Value Map: $valueMap');
              
              // Extract indicator levels for each filter
              valueMap.forEach((filterKey, indicatorLevel) {
                filterIndicatorLevels[filterKey] = indicatorLevel.toString();
                print('✅ Filter $filterKey indicator level: ${indicatorLevel.toString()}');
              });
              // Show indicators only on successful fetch
              showFilterIndicators.value = true;
              
            } catch (jsonError) {
              print('❌ Error parsing JSON value: $jsonError');
              Logger.e('Error parsing JSON value', error: jsonError);
            }
          } else {
            print('❌ Failed to get filter indicator levels: ${response['error'] ?? 'Unknown error'}');
            Logger.w('Failed to get filter indicator levels: ${response['error'] ?? 'Unknown error'}');
            // Keep indicators hidden on failure
            showFilterIndicators.value = false;
          }
          
        } catch (e) {
          print('❌ Error fetching filter indicator levels: $e');
          Logger.e('Error fetching filter indicator levels', error: e);
        }
        
        print('\n✅ ========== FILTER INDICATOR LEVELS RESPONSE SUCCESS ==========');
        print('Total filters processed: ${filters.length}');
        print('Successfully fetched indicator levels: ${filterIndicatorLevels.length}');
        print('Indicator levels: $filterIndicatorLevels');
        print('================================================================\n');
      } else {
        print('❌ No filters found in filterGroup1');
        Logger.w('No filters found in filterGroup1');
      }
      
    } catch (e, st) {
      print('\n❌ ========== ERROR FETCHING FILTER INDICATOR LEVELS ==========');
      print('Error: $e');
      print('StackTrace: $st');
      print('==============================================================\n');
      Logger.e('Error fetching Filter Indicator Levels', error: e, stackTrace: st);
      // Do not show toast on failure; keep indicators hidden
      showFilterIndicators.value = false;
    }
  }

  /// Get filter indicator level from AnedyaService
  Future<Map<String, dynamic>> _getFilterIndicatorLevel({
    required String nodeId,
    required String filterKey,
  }) async {
    try {
      print('\n🔧 ========== GET FILTER INDICATOR LEVEL API CALL ==========');
      print('Node ID: $nodeId');
      print('Filter Key: $filterKey');
      
      // Use AnedyaService for the API call
      final response = await _anedyaService.getFilterIndicatorLevel(
        nodeId: nodeId,
        filterKey: filterKey,
      );

      print('✅ API call successful');
      return response;
    } catch (e, st) {
      print('\n❌ ========== ERROR IN GET FILTER INDICATOR LEVEL API ==========');
      print('Error: $e');
      print('StackTrace: $st');
      print('==============================================================\n');
      Logger.e('Error in getFilterIndicatorLevel API', error: e, stackTrace: st);
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }
}
