class DeviceModel {
  final String id;
  final String name;
  final String imagePath;
  final DeviceStatus status;
  final bool hasSettingsIcon;
  final String? bannerText;
  final List<String>? features;
  final String? createdAt;
  final String? updatedAt;

  DeviceModel({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.status,
    this.hasSettingsIcon = false,
    this.bannerText,
    this.features,
    this.createdAt,
    this.updatedAt,
  });

  /// Factory constructor to create DeviceModel from API response
  factory DeviceModel.fromApiResponse({
    required String id,
    required String unitName,
    required String status,
    required String productImage,
    String? createdAt,
    String? updatedAt,
  }) {
    return DeviceModel(
      id: id,
      name: unitName,
      imagePath: productImage,
      status: status == 'active' ? DeviceStatus.active : DeviceStatus.inactive,
      hasSettingsIcon: status == 'inactive', // Show settings icon for inactive devices
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

enum DeviceStatus {
  active,
  inactive,
}

extension DeviceStatusExtension on DeviceStatus {
  String get displayName {
    switch (this) {
      case DeviceStatus.active:
        return 'Active';
      case DeviceStatus.inactive:
        return 'Inactive';
    }
  }
}
