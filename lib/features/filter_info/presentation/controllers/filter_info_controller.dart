import 'package:get/get.dart';
import '../../../../core/models/filter_info_model.dart';
import '../../../../core/models/unit_details.dart';
import '../../../../core/models/device_model.dart';
import '../../../../core/services/device_service.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/utils/preference_utils.dart';
import '../../../home/presentation/controllers/home_controller.dart';
import '../../../../core/utils/translation_helper.dart';
import 'package:flutter/material.dart';
import '../widgets/edit_model_name_bottom_sheet.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/services/api_client.dart';
import '../../../../core/services/toast_service.dart';
import '../../../../core/services/token_storage_service.dart';

class FilterInfoController extends GetxController {
  final RxBool isLoading = true.obs;
  final DeviceService _deviceService = DeviceService();
  final Rx<FilterInfoModel?> filterInfo = Rx<FilterInfoModel?>(null);

  @override
  void onInit() {
    super.onInit();
    _loadFromApi();
  }

  Future<void> _loadFromApi() async {
    try {
      isLoading.value = true;

      // Resolve unitId: prefer stored selected_unit_id, otherwise from HomeController
      String? unitId = PreferenceUtils.getString('selected_unit_id');
      if (unitId == null || unitId.isEmpty) {
        if (Get.isRegistered<HomeController>()) {
          unitId = Get.find<HomeController>().selectedDevice.value?.id;
        }
      }
      if (unitId == null || unitId.isEmpty) {
        Logger.w('No unitId available for FilterInfo');
        return;
      }

      final UnitDetails unitDetails = await _deviceService.getUnitDetails(unitId: unitId);

      // Map UnitDetails to FilterInfoModel fields requested by UI
      filterInfo.value = FilterInfoModel(
        id: unitDetails.nodeId,
        title: unitDetails.unitName ?? '',
        manufacturer: unitDetails.productModelName ?? '',
        serialNumber: unitDetails.unitSerialNo ?? '',
        model: unitDetails.productModelName ?? '',
        registeredOn: unitDetails.createdAt ?? '',
        warranty: Tr.notActive,
        imagePath: unitDetails.productImage,
        status: unitDetails.status,
      );
    } catch (e, st) {
      Logger.e('Error loading FilterInfo from API', error: e, stackTrace: st);
    } finally {
      isLoading.value = false;
    }
  }

  void onEditPressed() {
    final current = filterInfo.value;
    if (current == null) return;

    showModalBottomSheet(
      context: Get.context!,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return EditModelNameBottomSheet(
          initialName: current.title,
          onUpdate: (newName) async {
            await _updateModelName(newName);
            // Ensure the bottom sheet is dismissed after success
            Navigator.pop(context);
          },
        );
      },
    );
  }

  Future<void> _updateModelName(String newName) async {
    try {
      final unitId = PreferenceUtils.getString('selected_unit_id');
      if (unitId == null || unitId.isEmpty) {
        ToastService.error('Unit not selected');
        return;
      }

      final jwt = await TokenStorageService().getJWTToken();
      if (jwt == null || jwt.isEmpty) {
        ToastService.error('Not authenticated');
        return;
      }

      final api = ApiClient();
      final res = await api.postJson<Map<String, dynamic>>(
        ApiEndpoints.updateCustomerUnit,
        data: {
          'unitId': unitId,
          'unitName': newName,
        },
        headers: {
          'Authorization': 'Bearer $jwt',
        },
      );

      final data = res.data ?? {};
      if (res.statusCode == 200 || res.statusCode == 201) {
        if (data['success'] == true) {
          final current = filterInfo.value;
          if (current != null) {
            filterInfo.value = FilterInfoModel(
              id: current.id,
              title: newName,
              manufacturer: current.manufacturer,
              serialNumber: current.serialNumber,
              model: current.model,
              registeredOn: current.registeredOn,
              warranty: current.warranty,
              imagePath: current.imagePath,
              status: current.status,
            );
          }

          // Update Home screen state instantly
          if (Get.isRegistered<HomeController>()) {
            final home = Get.find<HomeController>();
            final selected = home.selectedUnitDetails.value;
            if (selected != null) {
              final updatedUnit = UnitDetails(
                success: selected.success,
                error: selected.error,
                reasonCode: selected.reasonCode,
                unitSerialNo: selected.unitSerialNo,
                unitName: newName,
                nodeId: selected.nodeId,
                deviceAddress: selected.deviceAddress,
                registeredAt: selected.registeredAt,
                status: selected.status,
                lastServiceAt: selected.lastServiceAt,
                productModelName: selected.productModelName,
                productImage: selected.productImage,
                dataDefinitions: selected.dataDefinitions,
                createdAt: selected.createdAt,
                updatedAt: selected.updatedAt,
              );
              home.selectedUnitDetails.value = updatedUnit;

              // Update selected device and devices list entry
              final selDevice = home.selectedDevice.value;
              if (selDevice != null) {
                final updatedDevice = DeviceModel(
                  id: selDevice.id,
                  name: newName,
                  imagePath: selDevice.imagePath,
                  status: selDevice.status,
                  hasSettingsIcon: selDevice.hasSettingsIcon,
                  bannerText: selDevice.bannerText,
                  features: selDevice.features,
                  createdAt: selDevice.createdAt,
                  updatedAt: selDevice.updatedAt,
                );
                home.selectedDevice.value = updatedDevice;
                final index = home.devices.indexWhere((d) => d.id == updatedDevice.id);
                if (index != -1) {
                  final list = [...home.devices];
                  list[index] = updatedDevice;
                  home.devices.value = list;
                }
              }
            }
          }
          return;
        }
      }

      final error = data['error']?.toString() ?? 'Failed to update';
      ToastService.error(error);
    } catch (e, st) {
      Logger.e('Update model name failed', error: e, stackTrace: st);
      ToastService.error('Failed to update');
    }
  }

  void onBackPressed() {
    Get.back();
  }
}
