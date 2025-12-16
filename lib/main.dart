import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_strings.dart';
import 'core/constants/clarity_config.dart';
import 'core/utils/preference_utils.dart';
import 'core/utils/logger.dart';
import 'core/services/json_translation_service.dart';
import 'core/services/clarity_service.dart';
import 'core/services/analytics_service.dart';
import 'core/services/remote_config_service.dart';
import 'firebase_options.dart';
import 'routes/app_pages.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await _initializeServices();
  
  runApp(const MyApp());
}

Future<void> _initializeServices() async {
  try {
    await PreferenceUtils.init();
    Get.put(JsonTranslationService(), permanent: true);
    
    Get.put(ClarityService(), permanent: true);
    
    // Analytics
    try {
      Get.put(AnalyticsService(), permanent: true);
      await AnalyticsService.to.init();
    } catch (e) {
      Logger.e('Analytics initialization failed', error: e);
    }
    
    // Remote Config - Initialize but don't fail app if it doesn't work
    try {
      Get.put(RemoteConfigService(), permanent: true);
      await RemoteConfigService.to.init();
      Logger.i('Remote Config baseUrl: ${RemoteConfigService.to.baseUrl}');
    } catch (e) {
      Logger.e('Remote Config initialization failed', error: e);
      // Create a fallback service if Remote Config fails
      if (!Get.isRegistered<RemoteConfigService>()) {
        Get.put(RemoteConfigService(), permanent: true);
      }
    }
    
    // Clarity
    try {
      await ClarityService.to.initialize(
        projectId: ClarityConfig.projectId,
        enableCrashReporting: ClarityConfig.enableCrashReporting,
        enableLogging: ClarityConfig.enableLogging,
      );
    } catch (e) {
      Logger.e('Clarity initialization failed', error: e);
    }
    
    Logger.i('App services initialized successfully');
  } catch (e) {
    Logger.e('Error initializing services', error: e);
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize Clarity with BuildContext
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ClarityService.to.initializeWithContext(context, ClarityConfig.projectId);
    });
    
    return GetMaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      locale: const Locale('en', ''),
      fallbackLocale: const Locale('en', ''),
      initialRoute: AppPages.splash,
      getPages: AppPages.routes,
      defaultTransition: Transition.cupertino,
      transitionDuration: const Duration(milliseconds: 300),
      enableLog: true,
      logWriterCallback: (text, {bool isError = false}) {
        if (isError) {
          Logger.e('GetX: $text');
        } else {
          Logger.d('GetX: $text');
        }
      },
      navigatorObservers: [AnalyticsService.to.observer],
      builder: (context, child) {
        return GestureDetector(
          onTap: () {
            // Dismiss keyboard when tapping outside
            FocusManager.instance.primaryFocus?.unfocus();
          },
          child: child,
        );
      },
    );
  }
}
