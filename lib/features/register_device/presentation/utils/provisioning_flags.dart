class ProvisioningFlags {
  // Provisioning Status Flags
  static const int BLE_DB_INITIALIZED   = 0x0001;
  static const int WIFI_INITIALIZED     = 0x0002;
  static const int CONN_KEY_SET         = 0x0004;
  static const int BINDING_SECRET_SET   = 0x0008;
  static const int WIFI_SCANNED         = 0x0010;
  static const int WIFI_CRED_SET        = 0x0020;
  static const int WIFI_CONNECTED       = 0x0040;
  static const int REGION_CODE_SET      = 0x0080;

  // Provisioning Workflow Flags
  static const int PROV_START_REQUESTED = 0x0100;
  static const int PROV_IN_PROGRESS     = 0x0200;
  static const int PROV_SUCCESS         = 0x0400;

  // Error Flags
  static const int ERR_INVALID_WIFI_CRED = 0x0800;
  static const int ERR_WIFI_CONN_FAILED  = 0x1000;
  static const int ERR_PROV_FAILED       = 0x2000;
  static const int ERR_PROV_RESET        = 0x4000;
}

bool isFlagSet(int value, int flag) {
  return (value & flag) != 0;
}

void analyzeProvisioningStatus(int bitmask) {
  print("Bitmask Received: 0x${bitmask.toRadixString(16).toUpperCase()}");
  
  final flags = {
    ProvisioningFlags.BLE_DB_INITIALIZED:   "BLE DB Initialized",
    ProvisioningFlags.WIFI_INITIALIZED:     "WiFi Initialized",
    ProvisioningFlags.CONN_KEY_SET:         "Connection Key Set",
    ProvisioningFlags.BINDING_SECRET_SET:   "Binding Secret Set",
    ProvisioningFlags.WIFI_SCANNED:         "WiFi Scan Completed",
    ProvisioningFlags.WIFI_CRED_SET:        "WiFi Credentials Stored",
    ProvisioningFlags.WIFI_CONNECTED:       "WiFi Connected",
    ProvisioningFlags.REGION_CODE_SET:      "Region Code Set",
    ProvisioningFlags.PROV_START_REQUESTED: "Provisioning Start Requested",
    ProvisioningFlags.PROV_IN_PROGRESS:     "Provisioning In Progress",
    ProvisioningFlags.PROV_SUCCESS:         "Provisioning Success",
    ProvisioningFlags.ERR_INVALID_WIFI_CRED: "Invalid WiFi Credentials",
    ProvisioningFlags.ERR_WIFI_CONN_FAILED:  "WiFi Connection Failed",
    ProvisioningFlags.ERR_PROV_FAILED:       "Provisioning Failed",
    ProvisioningFlags.ERR_PROV_RESET:        "Provisioning Reset/Aborted",
  };

  flags.forEach((flag, name) {
    if (isFlagSet(bitmask, flag)) {
      print("-> $name");
    }
  });
}

