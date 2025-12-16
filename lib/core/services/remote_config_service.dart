import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:get/get.dart';
import '../utils/logger.dart';

class RemoteConfigService extends GetxService {
  static RemoteConfigService get to => Get.find<RemoteConfigService>();

  late final FirebaseRemoteConfig _remoteConfig;

  Future<RemoteConfigService> init() async {
    try {
      _remoteConfig = FirebaseRemoteConfig.instance;

      await _remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 30),
          minimumFetchInterval: const Duration(hours: 1),
        ),
      );

      await _remoteConfig.setDefaults(const {
        'baseUrl': 'https://4wjn4k6yxc.execute-api.ap-south-1.amazonaws.com/development',
      });

      // Try to fetch and activate, but don't fail if it doesn't work
      try {
        await _remoteConfig.fetchAndActivate();
        Logger.i('Remote Config fetched and activated successfully');
      } catch (fetchError) {
        Logger.w('Remote Config fetch failed, using cached/default values', tag: 'RemoteConfig');
        Logger.e('Remote Config fetch error', error: fetchError);
        
        // Try to activate cached values if available
        try {
          await _remoteConfig.activate();
          Logger.i('Remote Config activated with cached values');
        } catch (activateError) {
          Logger.w('Remote Config activation failed, using defaults only', tag: 'RemoteConfig');
          Logger.e('Remote Config activation error', error: activateError);
        }
      }
    } catch (e, st) {
      Logger.e('Remote Config initialization failed', error: e, stackTrace: st);
      // Continue with defaults even if initialization fails
    }

    return this;
  }

  String getString(String key, {String defaultValue = ''}) {
    try {
      final value = _remoteConfig.getString(key);
      if (value.isEmpty) return defaultValue;
      return value;
    } catch (e) {
      Logger.w('Remote Config getString failed for key: $key');
      return defaultValue;
    }
  }

  String get baseUrl => getString('baseUrl', defaultValue: 'https://4wjn4k6yxc.execute-api.ap-south-1.amazonaws.com/development');
}


