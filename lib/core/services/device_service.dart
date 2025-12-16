import '../models/device_model.dart';
import '../models/unit_details.dart';
import 'auth_service.dart';
import '../utils/logger.dart';

class DeviceService {
  static final DeviceService _instance = DeviceService._internal();
  factory DeviceService() => _instance;
  DeviceService._internal();

  final AuthService _authService = AuthService();

  /// Get customer devices with pagination
  Future<List<DeviceModel>> getCustomerDevices({
    int limit = 10,
    int offset = 0,
    String orderBy = 'updatedAt',
    String order = 'asc',
  }) async {
    try {
      Logger.d('Starting get customer devices call');

      final response = await _authService.getCustomerUnits(
        limit: limit,
        offset: offset,
        orderBy: orderBy,
        order: order,
      );

      if (response.success) {
        // Convert API response to DeviceModel list
        final devices = response.units.map((unit) => DeviceModel.fromApiResponse(
          id: unit.id,
          unitName: unit.unitName,
          status: unit.status,
          productImage: unit.productImage,
          createdAt: unit.createdAt,
          updatedAt: unit.updatedAt,
        )).toList();

        Logger.d('Successfully converted ${devices.length} API units to DeviceModel');
        return devices;
      } else {
        Logger.w('Get customer devices failed: ${response.error}');
        throw Exception(response.error);
      }
    } catch (e, st) {
      Logger.e('Device service failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Get customer devices with default pagination (for initial load)
  Future<List<DeviceModel>> getInitialDevices() async {
    return getCustomerDevices(
      limit: 10,
      offset: 0,
      orderBy: 'updatedAt',
      order: 'asc',
    );
  }

  /// Get customer shared devices with pagination
  Future<List<DeviceModel>> getCustomerSharedDevices({
    int limit = 10,
    int offset = 0,
    String orderBy = 'updatedAt',
    String order = 'asc',
  }) async {
    try {
      Logger.d('Starting get customer shared devices call');

      final response = await _authService.getCustomerSharedUnits(
        limit: limit,
        offset: offset,
        orderBy: orderBy,
        order: order,
      );

      if (response.success) {
        // Convert API response to DeviceModel list
        final devices = response.units.map((unit) => DeviceModel.fromApiResponse(
          id: unit.id,
          unitName: unit.unitName,
          status: unit.status,
          productImage: unit.productImage,
          createdAt: unit.createdAt,
          updatedAt: unit.updatedAt,
        )).toList();

        Logger.d('Successfully converted ${devices.length} API shared units to DeviceModel');
        return devices;
      } else {
        Logger.w('Get customer shared devices failed: ${response.error}');
        throw Exception(response.error);
      }
    } catch (e, st) {
      Logger.e('Device service getCustomerSharedDevices failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Get customer shared devices with default pagination (for initial load)
  Future<List<DeviceModel>> getInitialSharedDevices() async {
    return getCustomerSharedDevices(
      limit: 10,
      offset: 0,
      orderBy: 'updatedAt',
      order: 'asc',
    );
  }

  /// Get unit details by unit ID
  Future<UnitDetails> getUnitDetails({
    required String unitId,
  }) async {
    try {
      Logger.d('Starting get unit details call for unitId: $unitId');

      final unitDetails = await _authService.getUnitDetails(unitId: unitId);

      Logger.d('Successfully retrieved unit details for: ${unitDetails.unitName}');
      return unitDetails;
    } catch (e, st) {
      Logger.e('Device service getUnitDetails failed', error: e, stackTrace: st);
      rethrow;
    }
  }
}
