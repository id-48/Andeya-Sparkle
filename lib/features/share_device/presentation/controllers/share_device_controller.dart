import 'package:get/get.dart';
import 'package:sparkle/routes/app_pages.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/utils/preference_utils.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/clarity_service.dart';
import '../../../../core/services/contact_service.dart';
import '../../../../core/services/share_device_service.dart';
import '../../../../core/widgets/invite_user_bottom_sheet.dart';
import '../../../../core/widgets/already_access_bottom_sheet.dart';
import '../../../../core/services/toast_service.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

class ContactModel {
  final String id;
  final String name;
  final String email;
  final String profileImageUrl;
  final String phoneNumber;

  ContactModel({
    required this.id,
    required this.name,
    required this.email,
    required this.profileImageUrl,
    required this.phoneNumber,
  });
}

class ShareDeviceController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;
  final RxList<ContactModel> contacts = <ContactModel>[].obs;
  final RxList<ContactModel> filteredContacts = <ContactModel>[].obs;
  final RxBool hasContactPermission = false.obs;
  final RxString currentUnitId = ''.obs;

  final ContactService _contactService = ContactService();
  final ShareDeviceService _shareDeviceService = ShareDeviceService();

  @override
  void onInit() {
    super.onInit();
    Logger.i('ShareDeviceController initialized');
    _initializeController();
  }

  void _initializeController() async {
    // Get current unit ID from arguments or storage
    final arguments = Get.arguments;
    if (arguments != null && arguments['unitId'] != null) {
      currentUnitId.value = arguments['unitId'];
    }
    
    await _checkAndRequestContactPermission();
  }

  Future<void> _checkAndRequestContactPermission() async {
    try {
      final hasPermission = await _contactService.hasContactPermission();
      hasContactPermission.value = hasPermission;
      
      if (!hasPermission) {
        Logger.d('Contact permission not granted, requesting permission');
        final granted = await _contactService.requestContactPermission();
        hasContactPermission.value = granted;
        
        if (granted) {
          await _loadContacts();
        } else {
          Logger.w('Contact permission denied by user');
          // Don't show error toast, just show empty state
        }
      } else {
        await _loadContacts();
      }
    } catch (e) {
      Logger.e('Error handling contact permission', error: e);
      ToastService.error('Error accessing contacts');
    }
  }

  Future<void> _loadContacts() async {
    try {
      isLoading.value = true;
      
      if (!hasContactPermission.value) {
        Logger.w('No contact permission, using mock data');
        return;
      }

      final deviceContacts = await _contactService.getContactsWithPhoneNumbers();
      final contactModels = <ContactModel>[];

      for (final contact in deviceContacts) {
        if (contact.phones.isNotEmpty) {
          final primaryPhone = contact.phones.first;
          final mobileNumber = _contactService.extractMobileNumber(primaryPhone);
          
          if (mobileNumber != null && mobileNumber.isNotEmpty) {
            final contactName = contact.displayName.isNotEmpty ? contact.displayName : 'Unknown Contact';
            contactModels.add(ContactModel(
              id: contact.id,
              name: contactName.trim().isNotEmpty ? contactName.trim() : 'Unknown Contact',
              email: '', // Empty email as we only want photo, name, and mobile
              profileImageUrl: contact.photo != null ? contact.photo.toString() : '',
              phoneNumber: primaryPhone.number,
            ));
          }
        }
      }

      contacts.assignAll(contactModels);
      filteredContacts.assignAll(contacts);
      
      Logger.d('Loaded ${contacts.length} contacts from device');
    } catch (e) {
      Logger.e('Error loading contacts', error: e);
      ToastService.error('Error loading contacts');

    } finally {
      isLoading.value = false;
    }
  }


  void onSearchChanged(String query) {
    searchQuery.value = query;
    
    // If search is cleared, show full contact list
    if (query.trim().isEmpty) {
      filteredContacts.assignAll(contacts);
      return;
    }
    
    // If it's a valid 10-digit number, call API
    if (_isValid10DigitNumber(query)) {
      _searchUserByPhone(query);
    } else {
      // For name/text searches, filter existing contacts
      _filterContacts();
    }
  }
  
  bool _isValid10DigitNumber(String query) {
    final cleaned = query.replaceAll(RegExp(r'[^\d]'), '');
    return cleaned.length == 10 && RegExp(r'^[6-9]\d{9}$').hasMatch(cleaned);
  }
  
  Future<void> _searchUserByPhone(String query) async {
    try {
      final cleanedNumber = query.replaceAll(RegExp(r'[^\d]'), '');
      
      isLoading.value = true;
      
      final response = await _shareDeviceService.checkCustomerExists(mobileNo: cleanedNumber);
      
      if (response.exists && response.success) {
        // Show ONLY the API result in the filtered list (don't add to contacts)
        final searchResult = ContactModel(
          id: response.customerId,
          name: response.customerName.isNotEmpty ? response.customerName : 'Unknown',
          email: '',
          profileImageUrl: response.customerImage.isNotEmpty ? response.customerImage : '',
          phoneNumber: response.customerMobileNo,
        );
        
        // Show only this result
        filteredContacts.assignAll([searchResult]);
      } else {
        // No user found, show empty list
        filteredContacts.clear();
      }
      
    } catch (e) {
      Logger.e('Error searching user by phone', error: e);
      // On error, show empty list
      filteredContacts.clear();
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<void> performManualSearch() async {
    final query = searchQuery.value.trim();
    if (query.isEmpty) {
      filteredContacts.assignAll(contacts);
      return;
    }
    
    // If it's a 10-digit number, call the API
    if (_isValid10DigitNumber(query)) {
      await _searchUserByPhone(query);
    } else {
      // For name searches, just filter existing contacts
      _filterContacts();
    }
  }

  void _filterContacts() {
    if (searchQuery.value.isEmpty) {
      filteredContacts.assignAll(contacts);
    } else {
      final filtered = contacts.where((contact) {
        return contact.name.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
               contact.phoneNumber.contains(searchQuery.value);
      }).toList();
      
      filteredContacts.assignAll(filtered);
    }
  }

  void onBackPressed() {
    AnalyticsService.to.logEvent('share_device_back_clicked');
    ClarityService.to.trackEvent('share_device_back_clicked');
    Get.back();
  }

  void onContactSelected(ContactModel contact) async {
    AnalyticsService.to.logEvent('share_device_contact_selected');
    ClarityService.to.trackEvent('share_device_contact_selected');
    
    try {
      isLoading.value = true;
      
      // Extract mobile number from contact
      final mobileNumber = _contactService.cleanPhoneNumber(contact.phoneNumber);
      final cleanMobile = _contactService.extractMobileNumber(Phone(mobileNumber));
      
      if (cleanMobile == null || cleanMobile.isEmpty) {
        ToastService.error('Invalid phone number');
        return;
      }
      
      Logger.d('Checking if customer exists for mobile: $cleanMobile');
      
      // Call checkCustomerExists API
      final response = await _shareDeviceService.checkCustomerExists(
        mobileNo: cleanMobile,
      );
      
      if (response.success) {
        if (response.exists) {
          // Customer exists - show AlreadyAccessBottomSheet
          Logger.d('Customer exists: ${response.customerName}');
          AlreadyAccessBottomSheet.show(Get.context!, contact, response.customerId);
        } else {
          // Customer doesn't exist - show InviteUserBottomSheet
          Logger.d('Customer does not exist, showing invite sheet');
          InviteUserBottomSheet.show(Get.context!, contact);
        }
      } else {
        Logger.e('Check customer exists failed: ${response.error}');
        ToastService.error(response.error.isNotEmpty ? response.error : 'Failed to check customer');
      }
    } catch (e) {
      Logger.e('Error checking customer existence', error: e);
      ToastService.error('Error checking customer. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> shareDeviceWithCustomer(String customerId) async {
    try {
      isLoading.value = true;
      
      // Get the selected unitId from SharedPreferences
      final selectedUnitId = PreferenceUtils.getString('selected_unit_id');
      if (selectedUnitId == null || selectedUnitId.isEmpty) {
        ToastService.error('No device selected for sharing');
        return;
      }
      
      Logger.d('Sharing device $selectedUnitId with customer $customerId');
      
      // Call shareUnit API
      final response = await _shareDeviceService.shareUnit(
        customerId: customerId,
        unitId: selectedUnitId,
      );
      
      if (response.success) {
        Logger.d('Device shared successfully');
        ToastService.success('Device shared successfully');

        Get.toNamed(AppPages.filterSettings);

        AnalyticsService.to.logEvent('device_shared_successfully');
        ClarityService.to.trackEvent('device_shared_successfully');
      } else {
        Logger.e('Share device failed: ${response.error}');
        ToastService.error(response.error.isNotEmpty ? response.error : 'Failed to share device');
      }
    } catch (e) {
      Logger.e('Error sharing device', error: e);
      final errorMessage = e.toString().replaceAll('Exception: ', '');
      ToastService.error(errorMessage.isNotEmpty ? errorMessage : 'Error sharing device. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }
}
