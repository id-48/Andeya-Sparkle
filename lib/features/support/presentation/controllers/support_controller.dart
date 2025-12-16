import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/models/complaint_model.dart';
import '../../../../core/utils/translation_helper.dart';

class SupportController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxList<ComplaintModel> complaints = <ComplaintModel>[].obs;

  // Raise Ticket Form Fields
  final RxString selectedDevice = ''.obs;
  final RxString selectedProblem = ''.obs;
  final TextEditingController commentController = TextEditingController();

  // Dropdown Data
  final List<String> deviceList = [
    'Hydra plus 7 Plate water Ionizer - Subtle Silver',
    'Sparkale Water Filter Model A',
    'Sparkale Water Filter Model B',
    'Mi Smart Water Purifier',
  ];

  final List<String> problemList = [
    'Filter Replacement Needed',
    'Water Quality Issue',
    'Installation Problem',
    'Maintenance Required',
    'Technical Support',
    'Other',
  ];

  @override
  void onInit() {
    super.onInit();
    _loadComplaints();
    Logger.i('SupportController initialized');
  }

  @override
  void onClose() {
    commentController.dispose();
    super.onClose();
  }

  void _loadComplaints() {
    // TODO: Load complaints from API
    // For now, adding dummy data to test complaint cards
    complaints.value = [
      ComplaintModel(
        id: '12455',
        productName: 'Mi Smart Water Purifier',
        status: 'Active',
        problem: 'Customer reported long waiting times.',
        serviceType: 'Customer reported long waiting times on the support hotline and did not receive timely assistance.',
        date: '12 Sep\' 2025',
        isActive: true,
      ),
      ComplaintModel(
        id: '12456',
        productName: 'Sparkale Water Filter Model A',
        status: 'Resolved',
        problem: 'Filter replacement needed.',
        serviceType: 'Customer requested filter replacement service for better water quality.',
        date: '10 Sep\' 2025',
        isActive: false,
      ),
      ComplaintModel(
        id: '12457',
        productName: 'Sparkale Water Filter Model B',
        status: 'Active',
        problem: 'Installation problem reported.',
        serviceType: 'Customer facing issues with water filter installation and setup.',
        date: '08 Sep\' 2025',
        isActive: true,
      ),
    ];
  }

  void raiseTicket() {
    // TODO: Navigate to raise ticket screen
    Logger.d('Raise ticket clicked');
    // Get.toNamed('/raise-ticket');
  }

  void navigateToSupportSecond() {
    Logger.d('Navigating to support second screen');
    Get.toNamed('/support-second');
  }

  void submitTicket() {
    if (selectedDevice.value.isEmpty) {
      Get.snackbar(
        Tr.error,
        Tr.pleaseSelectDevice,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (selectedProblem.value.isEmpty) {
      Get.snackbar(
        Tr.error,
        Tr.pleaseSelectProblem,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (commentController.text.trim().isEmpty) {
      Get.snackbar(
        Tr.error,
        Tr.pleaseEnterComment,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // TODO: Submit ticket to API
    Logger.d('Submitting ticket: ${selectedDevice.value}, ${selectedProblem.value}, ${commentController.text}');
    
    Get.snackbar(
      Tr.success,
      Tr.ticketSubmittedSuccessfully,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );

    // Reset form
    selectedDevice.value = '';
    selectedProblem.value = '';
    commentController.clear();
    
    // Close bottom sheet
    Get.back();
  }

  void refreshComplaints() {
    _loadComplaints();
  }
}
