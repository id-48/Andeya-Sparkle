import 'package:get/get.dart';
import '../services/remote_config_service.dart';

class ApiConfig {

  static String get baseUrl => RemoteConfigService.to.baseUrl;
}


