import '../services/json_translation_service.dart';

class T {
  static String get(String key) {
    try {
      return JsonTranslationService.to.getTranslation(key);
    } catch (e) {
      return key;
    }
  }
}

class Tr {
  static String get appName => T.get('appName');
  static String get error => T.get('error');
  static String get success => T.get('success');
  static String get splashSubtitle => T.get('splashSubtitle');
  static String get languageChanged => T.get('languageChanged');
  static String get unknownError => T.get('unknownError');
  static String get noDataFound => T.get('noDataFound');
  static String get appVersion => T.get('appVersion');

  // Home / Bottom Nav
  static String get homeTitle => T.get('homeTitle');
  static String get support => T.get('support');
  static String get profile => T.get('profile');

  // Profile
  static String get accountSetting => T.get('accountSetting');
  static String get personalInformation => T.get('personalInformation');
  static String get personalInformationTitle => T.get('personalInformationTitle');
  static String get billingInformation => T.get('billingInformation');
  static String get signOut => T.get('signOut');
  static String get changeNumber => T.get('changeNumber');
  static String get changeEmail => T.get('changeEmail');
  static String get saveDetails => T.get('saveDetails');
  static String get updatePhoneNumber => T.get('updatePhoneNumber');

  // Login
  static String get loginTitle => T.get('loginTitle');
  static String get loginSubtitle => T.get('loginSubtitle');
  static String get back => T.get('back');
  static String get backToLogin => T.get('backToLogin');
  static String get backToRegister => T.get('backToRegister');
  static String get verifyEmail => T.get('verifyEmail');
  static String get verifyMono => T.get('verifyMono');
  static String get enterCodeEmail => T.get('enterCodeEmail');
  static String get enterCodeMo => T.get('enterCodeMo');
  static String get phoneRequired => T.get('phoneRequired');
  static String get emailRequired => T.get('emailRequired');
  static String get email => T.get('email');
  static String get mono => T.get('mono');
  static String get useMobileNumber => T.get('useMobileNumber');
  static String get useEmail => T.get('useEmail');
  static String get enterEmail => T.get('enterEmail');
  static String get enterMobileNumber => T.get('enterMobileNumber');
  static String get sendOtp => T.get('sendOtp');
  static String get verifyOtp => T.get('verifyOtp');
  static String get didntReciveEmail => T.get('didntReciveEmail');
  static String get clickToSend => T.get('clickToSend');
  static String get codeResendAfter => T.get('codeResendAfter');
  static String get enter10DigitMobileNumber => T.get('enter10DigitMobileNumber');
  static String get pleaseEnterValidEmail => T.get('pleaseEnterValidEmail');
  static String get or => T.get('or');
  static String get signInWithGoogle => T.get('signInWithGoogle');
  static String get dontHaveAccount => T.get('dontHaveAccount');
  static String get signUp => T.get('signUp');

  // Register
  static String get registerTitle => T.get('registerTitle');
  static String get registerSubtitle => T.get('registerSubtitle');
  static String get firstName => T.get('firstName');
  static String get lastName => T.get('lastName');
  static String get phoneNumber => T.get('phoneNumber');
  static String get enterFirstName => T.get('enterFirstName');
  static String get enterLastName => T.get('enterLastName');
  static String get enterPhoneNumber => T.get('enterPhoneNumber');
  static String get byProviding => T.get('byProviding');
  static String get and => T.get('and');
  static String get inuseOfApp => T.get('inuseOfApp');
  static String get signWithGoogle => T.get('signWithGoogle');
  static String get termsOfService => T.get('termsOfService');
  static String get privacyPolicy => T.get('privacyPolicy');
  static String get alreadyHaveAccount => T.get('alreadyHaveAccount');
  static String get signIn => T.get('signIn');
  static String get language => T.get('language');
  static String get selectLanguage => T.get('selectLanguage');
  static String get optional => T.get('optional');
  static String get cancel => T.get('cancel');
  static String get updateEmail => T.get('updateEmail');


  // HOme

  static String get active => T.get('active');
  static String get smartWaterPurifier => T.get('smartWaterPurifier');
  static String get lastUpdatedOn => T.get('lastUpdatedOn');

  static String get tds => T.get('tds');
  static String get ppm => T.get('ppm');
  static String get waterConsumption => T.get('waterConsumption');
  static String get ltrs => T.get('ltrs');
  static String get filters => T.get('filters');

  // Support
  static String get noComplaintsFound => T.get('noComplaintsFound');
  static String get noComplaintsDescription => T.get('noComplaintsDescription');
  static String get raiseTicket => T.get('raiseTicket');
  static String get addTicket => T.get('addTicket');
  static String get device => T.get('device');
  static String get problem => T.get('problem');
  static String get comment => T.get('comment');
  static String get selectDevice => T.get('selectDevice');
  static String get selectProblem => T.get('selectProblem');
  static String get enterComment => T.get('enterComment');
  static String get submit => T.get('submit');
  static String get serviceType => T.get('serviceType');
  static String get pleaseSelectDevice => T.get('pleaseSelectDevice');
  static String get pleaseSelectProblem => T.get('pleaseSelectProblem');
  static String get pleaseEnterComment => T.get('pleaseEnterComment');
  static String get ticketSubmittedSuccessfully => T.get('ticketSubmittedSuccessfully');
  static String get helloHowCanWeHelpYou => T.get('helloHowCanWeHelpYou');
  static String get shareYourConcernAndWeWillProvideHelp => T.get('shareYourConcernAndWeWillProvideHelp');
  static String get contactUs => T.get('contactUs');

  // Filter Information
  static String get filterInformation => T.get('filterInformation');
  static String get serialNumber => T.get('serialNumber');
  static String get model => T.get('model');
  static String get registeredOn => T.get('registeredOn');
  static String get warranty => T.get('warranty');
  static String get notActive => T.get('notActive');
  static String get makeBy => T.get('makeBy');
  static String get edit => T.get('edit');
  static String get deviceSetting => T.get('deviceSetting');
  static String get reconnectWifi => T.get('reconnectWifi');
  static String get unpairDevice => T.get('unpairDevice');
  static String get shareDevice => T.get('shareDevice');
  static String get searchByNameOrPhone => T.get('searchByNameOrPhone');
  static String get contactList => T.get('contactList');
  static String get noContactsFound => T.get('noContactsFound');
  static String get share => T.get('share');

  static String get myDevices => T.get('myDevices');
  static String get shared => T.get('shared');
  static String get devices => T.get('devices');
  static String get addDevice => T.get('addDevice');
  static String get inactive => T.get('inactive');

  static String get noDevicesFound => T.get('noDevicesFound');
  static String get connectDevice => T.get('connectDevice');
  static String get pleaseConnectDevice => T.get('pleaseConnectDevice');
  static String get noDeviceConnected => T.get('noDeviceConnected');
  static String get inviteUser => T.get('inviteUser');
  static String get inviteUserMessage => T.get('inviteUserMessage');
  static String get invite => T.get('invite');
  static String get invitationSent => T.get('invitationSent');
  static String get alreadyHaveAccess => T.get('alreadyHaveAccess');
  static String get shareDeviceAccessMessage => T.get('shareDeviceAccessMessage');
  static String get deviceSharedWithUser => T.get('deviceSharedWithUser');
  static String get noUserAvailable => T.get('noUserAvailable');
  static String get pleaseSearchUserAndShareDevice => T.get('pleaseSearchUserAndShareDevice');
  static String get notConnectFilter => T.get('notConnectFilter');

  // Register device
  static String get registerDeviceTitle => T.get('registerDeviceTitle');
  static String get registerDeviceSubtitle => T.get('registerDeviceSubtitle');
  static String get deviceName => T.get('deviceName');
  static String get enterDeviceName => T.get('enterDeviceName');
  static String get enterSerialNumber => T.get('enterSerialNumber');
  static String get scanSerialNumberQrCode => T.get('scanSerialNumberQrCode');
  static String get continues => T.get('continues');
  static String get scanQrTitle => T.get('scanQrTitle');
  static String get scanQrSubtitle => T.get('scanQrSubtitle');
  static String get poweringUpDevice => T.get('poweringUpDevice');
  static String get poweringUpDeviceSubtitle => T.get('poweringUpDeviceSubtitle');

  // Enable Bluetooth
  static String get enableBluetooth => T.get('enableBluetooth');
  static String get enableBluetoothSubtitle => T.get('enableBluetoothSubtitle');
  static String get bluetoothStep1 => T.get('bluetoothStep1');
  static String get bluetoothStep2 => T.get('bluetoothStep2');
  static String get bluetoothStep3 => T.get('bluetoothStep3');
  static String get bluetoothSetting => T.get('bluetoothSetting');

  // Enable WiFi
  static String get enableWifi => T.get('enableWifi');
  static String get enableWifiSubtitle => T.get('enableWifiSubtitle');
  static String get wifiStep1 => T.get('wifiStep1');
  static String get wifiStep2 => T.get('wifiStep2');
  static String get wifiStep3 => T.get('wifiStep3');
  static String get wifiSetting => T.get('wifiSetting');

  // Searching Device
  static String get searching => T.get('searching');
  static String get searchingSubtitle => T.get('searchingSubtitle');

  // Select WiFi
  static String get selectWifi => T.get('selectWifi');
  static String get availableWifiConnections => T.get('availableWifiConnections');
  static String get refresh => T.get('refresh');

  // Enter WiFi password
  static String get enterWifiPassword => T.get('enterWifiPassword');
  static String get connectTo => T.get('connectTo');
  static String get enterYourPassword => T.get('enterYourPassword');
  static String get done => T.get('done');

  // Connecting
  static String get connecting => T.get('connecting');
  static String get connectingSubtitle => T.get('connectingSubtitle');
  static String get wifiConnected => T.get('wifiConnected');
  static String get provisioningStarted => T.get('provisioningStarted');
  static String get provisioningSuccessful => T.get('provisioningSuccessful');

  // No Device Found
  static String get noDeviceFoundTitle => T.get('noDeviceFoundTitle');
  static String get noDeviceFoundInstruction => T.get('noDeviceFoundInstruction');
  static String get retry => T.get('retry');

  // BLE Device Connected
  static String get deviceSuccessfullyConnected => T.get('deviceSuccessfullyConnected');
  static String get deviceSuccessfullyConnectedSubtitle => T.get('deviceSuccessfullyConnectedSubtitle');
  static String get deviceNotConnected => T.get('deviceNotConnected');
  static String get next => T.get('next');

  // Device Connected
  static String get deviceConnectedTitle => T.get('deviceConnectedTitle');
  static String get deviceConnectedSubtitle => T.get('deviceConnectedSubtitle');
  static String get deputyController => T.get('deputyController');
  static String get deviceId => T.get('id');
  static String get deviceModelNumber => T.get('modelNumber');
  static String get deviceSerialNumber => T.get('serialNumber');
  static String get continueAction => T.get('continue');
  static String get deleteAccount => T.get('deleteAccount');
  static String get deleteAccountPermanently => T.get('deleteAccountPermanently');
  static String get deleteAccountMessage => T.get('deleteAccountMessage');
  static String get selectCountry => T.get('selectCountry');
  static String get verifyYourIdentity => T.get('verifyYourIdentity');
  static String get verifyMobileNumberMessage => T.get('verifyMobileNumberMessage');

  static String get update => T.get('update');
  static String get name => T.get('name');
  static String get editModelName => T.get('editModelName');


}
