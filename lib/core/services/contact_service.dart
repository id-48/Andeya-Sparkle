import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import '../utils/logger.dart';

class ContactService {
  static final ContactService _instance = ContactService._internal();
  factory ContactService() => _instance;
  ContactService._internal();

  /// Check if contact permission is granted
  Future<bool> hasContactPermission() async {
    try {
      final status = await Permission.contacts.status;
      return status.isGranted;
    } catch (e) {
      Logger.e('Error checking contact permission', error: e);
      return false;
    }
  }

  /// Request contact permission
  Future<bool> requestContactPermission() async {
    try {
      final status = await Permission.contacts.request();
      Logger.d('Contact permission status: $status');
      return status.isGranted;
    } catch (e) {
      Logger.e('Error requesting contact permission', error: e);
      return false;
    }
  }

  /// Get contacts from device
  Future<List<Contact>> getContacts() async {
    try {
      if (!await hasContactPermission()) {
        Logger.w('Contact permission not granted');
        return [];
      }

      final contacts = await FlutterContacts.getContacts(
        withProperties: true,
        withPhoto: false,
      );
      
      Logger.d('Retrieved ${contacts.length} contacts');
      return contacts;
    } catch (e) {
      Logger.e('Error getting contacts', error: e);
      return [];
    }
  }

  /// Get contacts with phone numbers only
  Future<List<Contact>> getContactsWithPhoneNumbers() async {
    try {
      final allContacts = await getContacts();
      final contactsWithPhone = allContacts.where((contact) {
        return contact.phones.isNotEmpty;
      }).toList();
      
      Logger.d('Filtered ${contactsWithPhone.length} contacts with phone numbers');
      return contactsWithPhone;
    } catch (e) {
      Logger.e('Error getting contacts with phone numbers', error: e);
      return [];
    }
  }

  /// Clean phone number (remove spaces, dashes, etc.)
  String cleanPhoneNumber(String phoneNumber) {
    return phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
  }

  /// Extract mobile number from contact phone
  String? extractMobileNumber(Phone phone) {
    final cleaned = cleanPhoneNumber(phone.number);
    
    // Remove country code if present
    if (cleaned.startsWith('+91')) {
      return cleaned.substring(3);
    } else if (cleaned.startsWith('91') && cleaned.length > 10) {
      return cleaned.substring(2);
    } else if (cleaned.startsWith('0') && cleaned.length > 10) {
      return cleaned.substring(1);
    } else if (cleaned.length == 10) {
      return cleaned;
    }
    
    return null;
  }
}
