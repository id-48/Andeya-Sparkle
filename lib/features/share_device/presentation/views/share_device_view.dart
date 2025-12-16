import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/utils/translation_helper.dart';
import '../../../../core/utils/status_bar_util.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/clarity_service.dart';
import '../controllers/share_device_controller.dart';

class ShareDeviceView extends GetView<ShareDeviceController> {
  const ShareDeviceView({super.key});

  @override
  Widget build(BuildContext context) {
    StatusBarUtil.setStatusBarStyle();
    
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.defaultPadding,
            vertical: AppConstants.defaultPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 24),
              _buildSearchBar(context),
              const SizedBox(height: 16),
              _buildContactListHeader(),
              const SizedBox(height: 12),
              _buildContactList(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: () {
            AnalyticsService.to.logEvent('share_device_back_clicked');
            ClarityService.to.trackEvent('share_device_back_clicked');
            controller.onBackPressed();
          },
          child: const Icon(
            Icons.arrow_back_ios,
            color: AppColors.textPrimary,
            size: 24,
          ),
        ),
        const SizedBox(width: AppConstants.defaultPadding),
        Text(
          Tr.shareDevice,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return CustomTextField(
      hintText: 'Search by name or phone number',
      prefixIcon: Icon(
        Icons.search,
        color: AppColors.textSecondary.withOpacity(0.6),
        size: 24,
      ),
      maxLength: 10,
      keyboardType: TextInputType.text,
      onChanged: (value) {
        controller.onSearchChanged(value);
      },
      onSubmitted: (value) {
        controller.performManualSearch();
      },
      fillColor: AppColors.white,
      borderColor: AppColors.border.withOpacity(0.5),
      focusedBorderColor: AppColors.primary,
      borderRadius: AppConstants.extraLargeRadius,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppConstants.defaultPadding,
        vertical: AppConstants.smallPadding,
      ),
    );
  }

  Widget _buildContactListHeader() {
    return Text(
      Tr.contactList,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: AppColors.textSecondary.withOpacity(0.8),
      ),
    );
  }

  Widget _buildContactList(BuildContext context) {
    return Expanded(
      child: Obx(() {
        if (controller.isLoading.value) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppConstants.largePadding),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppConstants.extraLargeRadius),
              border: Border.all(color: AppColors.border.withOpacity(0.5)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.border.withOpacity(0.1),
                  spreadRadius: 0,
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            ),
          );
        }
        
        if (controller.filteredContacts.isEmpty) {
          return Align(
            alignment: Alignment.topCenter,
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppConstants.largeRadius),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // No Contact Image
                  SvgPicture.asset(
                    AppImages.noContact,
                    width: 200,
                    height: 120,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 16),
                  
                  // Title
                  Text(
                    Tr.noUserAvailable,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  
                  // Subtitle
                  Text(
                    Tr.pleaseSearchUserAndShareDevice,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppConstants.extraLargeRadius),
            border: Border.all(color: AppColors.border.withOpacity(0.5)),
            boxShadow: [
              BoxShadow(
                color: AppColors.border.withOpacity(0.1),
                spreadRadius: 0,
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: AppConstants.smallPadding),
            itemCount: controller.filteredContacts.length,
            separatorBuilder: (context, index) => Divider(
              height: 1,
              color: AppColors.border.withOpacity(0.3),
              indent: AppConstants.defaultPadding,
              endIndent: AppConstants.defaultPadding,
            ),
            itemBuilder: (context, index) {
              final contact = controller.filteredContacts[index];
              return _buildContactItem(contact);
            },
          ),
        );
      }),
    );
  }

  Widget _buildContactItem(ContactModel contact) {
    return InkWell(
      onTap: () {
        AnalyticsService.to.logEvent('share_device_contact_tapped');
        ClarityService.to.trackEvent('share_device_contact_tapped');
        controller.onContactSelected(contact);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppConstants.defaultPadding,
          horizontal: AppConstants.defaultPadding,
        ),
        child: Row(
          children: [
            // Profile Picture
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withOpacity(0.1),
                border: Border.all(
                  color: AppColors.border.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: ClipOval(
                child: contact.profileImageUrl.isNotEmpty
                    ? Image.network(
                        contact.profileImageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => _buildDefaultAvatar(contact.name),
                      )
                    : _buildDefaultAvatar(contact.name),
              ),
            ),
            const SizedBox(width: 16),
            
            // Contact Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contact.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    contact.phoneNumber,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            
            // Arrow Icon
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppColors.textSecondary.withOpacity(0.6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultAvatar(String name) {
    // Always show first letter in CAPS
    final displayInitial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary.withOpacity(0.1),
      ),
      child: Center(
        child: Text(
          displayInitial,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}
