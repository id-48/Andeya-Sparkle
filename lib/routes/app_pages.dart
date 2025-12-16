import 'package:get/get.dart';
import '../features/splash/presentation/views/splash_view.dart';
import '../features/splash/presentation/bindings/splash_binding.dart';
import '../features/main/presentation/views/main_view.dart';
import '../features/main/presentation/bindings/main_binding.dart';
import '../features/login/presentation/views/login_view.dart';
import '../features/login/presentation/bindings/login_binding.dart';
import '../features/register/presentation/views/register_view.dart';
import '../features/register/presentation/bindings/register_binding.dart';
import '../features/email_verification/presentation/views/email_verification_view.dart';
import '../features/email_verification/presentation/bindings/email_verification_binding.dart';
import '../features/mobile_verification/presentation/views/mobile_verification_view.dart';
import '../features/mobile_verification/presentation/bindings/mobile_verification_binding.dart';
import '../features/profile/presentation/views/personal_info_view.dart';
import '../features/profile/presentation/bindings/personal_info_binding.dart';
import '../features/filter_info/presentation/views/filter_info_view.dart';
import '../features/filter_info/presentation/bindings/filter_info_binding.dart';
import '../features/filter_settings/presentation/views/filter_settings_view.dart';
import '../features/filter_settings/presentation/bindings/filter_settings_binding.dart';
import '../features/share_device/presentation/views/share_device_view.dart';
import '../features/share_device/presentation/bindings/share_device_binding.dart';
import '../features/support/presentation/views/support_view.dart';
import '../features/support/presentation/bindings/support_binding.dart';
import '../features/support/presentation/views/support_second_view.dart';
import '../features/support/presentation/bindings/support_second_binding.dart';
import '../features/register_device/presentation/views/register_device_view.dart';
import '../features/register_device/presentation/bindings/register_device_binding.dart';
import '../features/register_device/presentation/views/scan_qr_view.dart';
import '../features/register_device/presentation/bindings/scan_qr_binding.dart';
import '../features/register_device/presentation/views/power_view.dart';
import '../features/register_device/presentation/bindings/power_binding.dart';
import '../features/register_device/presentation/views/enable_bluetooth_view.dart';
import '../features/register_device/presentation/bindings/enable_bluetooth_binding.dart';
import '../features/register_device/presentation/views/enable_wifi_view.dart';
import '../features/register_device/presentation/bindings/enable_wifi_binding.dart';
import '../features/register_device/presentation/views/searching_device_view.dart';
import '../features/register_device/presentation/bindings/searching_device_binding.dart';
import '../features/register_device/presentation/views/select_wifi_view.dart';
import '../features/register_device/presentation/bindings/select_wifi_binding.dart';
import '../features/register_device/presentation/views/enter_wifi_password_view.dart';
import '../features/register_device/presentation/bindings/enter_wifi_password_binding.dart';
import '../features/register_device/presentation/views/connecting_view.dart';
import '../features/register_device/presentation/bindings/connecting_binding.dart';
import '../features/register_device/presentation/views/ble_device_connected_view.dart';
import '../features/register_device/presentation/bindings/ble_device_connected_binding.dart';
import '../features/register_device/presentation/views/no_device_found_view.dart';
import '../features/register_device/presentation/bindings/no_device_found_binding.dart';
import '../features/register_device/presentation/views/device_connected_view.dart';
import '../features/register_device/presentation/bindings/device_connected_binding.dart';

class AppPages {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String emailVerification = '/email-verification';
  static const String mobileVerification = '/mobile-verification';
  static const String main = '/main';
  static const String personalInfo = '/personal-info';
  static const String filterInfo = '/filter-info';
  static const String filterSettings = '/filter-settings';
  static const String shareDevice = '/share-device';
  static const String support = '/support';
  static const String supportSecond = '/support-second';
  static const String registerDevice = '/register-device';
  static const String scanQr = '/scan-qr';
    static const String power = '/power';
  static const String enableBluetooth = '/enable-bluetooth';
  static const String enableWifi = '/enable-wifi';
  static const String searchingDevice = '/searching-device';
  static const String selectWifi = '/select-wifi';
    static const String enterWifiPassword = '/enter-wifi-password';
    static const String connecting = '/connecting';
    static const String bleDeviceConnected = '/ble-device-connected';
    static const String noDeviceFound = '/no-device-found';
    static const String deviceConnected = '/device-connected';
  
  static final List<GetPage> routes = [
    GetPage(
      name: splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: login,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: register,
      page: () => const RegisterView(),
      binding: RegisterBinding(),
    ),
    GetPage(
      name: emailVerification,
      page: () =>const  EmailVerificationView(),
      binding: EmailVerificationBinding(),
    ),
    GetPage(
      name: mobileVerification,
      page: () => const MobileVerificationView(),
      binding: MobileVerificationBinding(),
    ),
    GetPage(
      name: main,
      page: () => const MainView(),
      binding: MainBinding(),
    ),
    GetPage(
      name: personalInfo,
      page: () => const PersonalInfoView(),
      binding: PersonalInfoBinding(),
    ),
    GetPage(
      name: filterInfo,
      page: () => const FilterInfoView(),
      binding: FilterInfoBinding(),
    ),
    GetPage(
      name: filterSettings,
      page: () => const FilterSettingsView(),
      binding: FilterSettingsBinding(),
    ),
    GetPage(
      name: shareDevice,
      page: () => const ShareDeviceView(),
      binding: ShareDeviceBinding(),
    ),
    GetPage(
      name: support,
      page: () => const SupportView(),
      binding: SupportBinding(),
    ),
    GetPage(
      name: supportSecond,
      page: () => const SupportSecondView(),
      binding: SupportSecondBinding(),
    ),
    GetPage(
      name: registerDevice,
      page: () => const RegisterDeviceView(),
      binding: RegisterDeviceBinding(),
    ),
    GetPage(
      name: scanQr,
      page: () => const ScanQrView(),
      binding: ScanQrBinding(),
    ),
    GetPage(
      name: power,
      page: () => const PowerView(),
      binding: PowerBinding(),
    ),
    GetPage(
      name: enableBluetooth,
      page: () => const EnableBluetoothView(),
      binding: EnableBluetoothBinding(),
    ),
    GetPage(
      name: enableWifi,
      page: () => const EnableWifiView(),
      binding: EnableWifiBinding(),
    ),
    GetPage(
      name: searchingDevice,
      page: () => const SearchingDeviceView(),
      binding: SearchingDeviceBinding(),
    ),
    GetPage(
      name: selectWifi,
      page: () => const SelectWifiView(),
      binding: SelectWifiBinding(),
    ),
    GetPage(
      name: enterWifiPassword,
      page: () => const EnterWifiPasswordView(),
      binding: EnterWifiPasswordBinding(),
    ),
    GetPage(
      name: connecting,
      page: () => const ConnectingView(),
      binding: ConnectingBinding(),
    ),
    GetPage(
      name: bleDeviceConnected,
      page: () => const BLEDeviceConnectedView(),
      binding: BLEDeviceConnectedBinding(),
    ),
    GetPage(
      name: noDeviceFound,
      page: () => const NoDeviceFoundView(),
      binding: NoDeviceFoundBinding(),
    ),
    GetPage(
      name: deviceConnected,
      page: () => const DeviceConnectedView(),
      binding: DeviceConnectedBinding(),
    ),
  ];
}
