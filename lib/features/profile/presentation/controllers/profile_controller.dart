import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../../../core/constants/clarity_config.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/utils/api_error_handler.dart';
import '../../../../core/services/toast_service.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/clarity_service.dart';
import '../../../../core/models/auth/profile/customer.dart';
import '../widgets/language_selection_dialog.dart';

class ProfileController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxBool isProfileLoading = false.obs;
  final AuthService _authService = AuthService();
  
  final Rx<Customer?> customer = Rx<Customer?>(null);
  final RxString appVersion = ''.obs;
  
  // Cache keys and expiry duration
  static const String _cacheKey = 'profile_cache';
  static const String _cacheTimestampKey = 'profile_cache_timestamp';
  static const Duration _cacheExpiry = Duration(minutes: 5); // Cache expires after 5 minutes

  @override
  void onInit() {
    super.onInit();
    ClarityService.to.trackScreenView(ClarityConfig.screenProfile);
    Logger.i('ProfileController initialized');
    _fetchProfileData();
    _fetchAppVersion();
  }
  
  Future<void> _fetchAppVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      appVersion.value = packageInfo.version;
      Logger.d('App version fetched: ${appVersion.value}');
    } catch (e) {
      Logger.e('Error fetching app version', error: e);
      appVersion.value = '1.0.0'; // Fallback version
    }
  }

  /// Check if cached profile data is expired
  Future<bool> _isCacheExpired() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final timestampStr = prefs.getString(_cacheTimestampKey);
      
      if (timestampStr == null) {
        Logger.d('No cache timestamp found, cache is expired');
        return true;
      }
      
      final timestamp = DateTime.parse(timestampStr);
      final now = DateTime.now();
      final difference = now.difference(timestamp);
      
      final isExpired = difference > _cacheExpiry;
      Logger.d('Cache age: ${difference.inMinutes} minutes, expired: $isExpired');
      
      return isExpired;
    } catch (e, st) {
      Logger.e('Error checking cache expiry', error: e, stackTrace: st);
      return true; // If error, consider cache expired
    }
  }
  
  /// Get cached profile data
  Future<Customer?> _getCachedProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = prefs.getString(_cacheKey);
      
      if (cachedData == null) {
        Logger.d('No cached profile data found');
        return null;
      }
      
      final jsonData = json.decode(cachedData) as Map<String, dynamic>;
      final cachedCustomer = Customer.fromJson(jsonData);
      Logger.d('Cached profile data retrieved: ${cachedCustomer.fullName}');
      
      return cachedCustomer;
    } catch (e, st) {
      Logger.e('Error getting cached profile', error: e, stackTrace: st);
      return null;
    }
  }
  
  /// Save profile data to cache
  Future<void> _cacheProfile(Customer customer) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonData = json.encode(customer.toJson());
      
      await prefs.setString(_cacheKey, jsonData);
      await prefs.setString(_cacheTimestampKey, DateTime.now().toIso8601String());
      
      Logger.d('Profile data cached successfully with timestamp');
    } catch (e, st) {
      Logger.e('Error caching profile data', error: e, stackTrace: st);
    }
  }
  
  /// Fetch profile data with cache management
  Future<void> _fetchProfileData({bool forceRefresh = false}) async {
    try {
      // Check if cache is valid and not forcing refresh
      if (!forceRefresh) {
        final isCacheExpired = await _isCacheExpired();
        
        if (!isCacheExpired) {
          // Cache is valid, use cached data WITHOUT showing loading
          Logger.d('Using cached profile data (no loading indicator)');
          final cachedCustomer = await _getCachedProfile();
          
          if (cachedCustomer != null) {
            customer.value = cachedCustomer;
            Logger.d('Profile loaded from cache: ${cachedCustomer.fullName}');
            return; // Exit early, no loading shown
          }
        } else {
          Logger.d('Cache expired, fetching fresh data from API');
        }
      } else {
        Logger.d('Force refresh requested, fetching fresh data from API');
      }
      
      // Only show loading when actually fetching from API
      isProfileLoading.value = true;
      
      // Cache is expired or force refresh, fetch from API
      Logger.d('Fetching profile data from API');
      final profileResponse = await _authService.getCustomerProfile();
      
      if (profileResponse.success) {
        customer.value = profileResponse.customer;
        
        // Cache the fresh data
        await _cacheProfile(profileResponse.customer);
        
        Logger.d('Profile data loaded from API and cached: ${profileResponse.customer.fullName}');
      } else {
        Logger.w('Failed to load profile data: ${profileResponse.error}');
      }
      
    } catch (e, st) {
      Logger.e('Error fetching profile data', error: e, stackTrace: st);
      
      // On error, try to use cached data even if expired
      final cachedCustomer = await _getCachedProfile();
      if (cachedCustomer != null) {
        customer.value = cachedCustomer;
        Logger.d('Using expired cache due to API error');
      }
    } finally {
      isProfileLoading.value = false;
    }
  }
  
  /// Refresh profile - always fetch fresh data from API
  void refreshProfile() {
    _fetchProfileData(forceRefresh: true);
  }
  
  /// Load profile - checks cache first
  void loadProfile() {
    _fetchProfileData(forceRefresh: false);
  }

  void navigateToPersonalInfo() {
    Logger.d('Navigate to Personal Info');
    Get.toNamed('/personal-info');
  }

  void navigateToBillingInfo() {
    Logger.d('Navigate to Billing Info');
  }

  Future<void> signOut() async {
    if (isLoading.value) return;
    
    try {
      isLoading.value = true;
      Logger.d('Sign out requested');
      
      final logoutResponse = await _authService.logout();
      
      if (logoutResponse.success) {
        Logger.d('Logout successful');
        
        Get.offAllNamed('/login');
      } else {
        Logger.w('Logout failed: ${logoutResponse.error}');
        final errorMessage = logoutResponse.error.isNotEmpty 
            ? logoutResponse.error 
            : 'Logout failed. Please try again.';
        ToastService.error(errorMessage);
      }
      
    } catch (e, st) {
      Logger.e('Error during logout', error: e, stackTrace: st);
      final errorMessage = ApiErrorHandler.handleError(e);
      ToastService.error(errorMessage);
      
      try {
        await _authService.clearLocalTokens();
        Logger.d('Local tokens cleared after logout error');
        Get.offAllNamed('/login');
      } catch (clearError) {
        Logger.e('Failed to clear local tokens', error: clearError);
        Get.offAllNamed('/login');
      }
    } finally {
      isLoading.value = false;
    }
  }

  void showLanguageDialog() {
    Logger.d('Show language selection dialog');
    
    if (Get.context != null) {
      Get.dialog(
        const LanguageSelectionDialog(),
        barrierDismissible: true,
      );
    } else {
      Logger.e('No valid context available for showing dialog');
    }
  }
}
