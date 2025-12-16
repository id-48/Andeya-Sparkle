import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:sparkle/core/constants/app_images.dart';
import '../../../../core/utils/translation_helper.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/status_bar_util.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/clarity_service.dart';
import '../controllers/profile_controller.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  /// Helper method to validate image URL
  bool _isValidImageUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    StatusBarUtil.setStatusBarStyle();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: screenHeight * 0.02),
              _buildHeader(),
              SizedBox(height: screenHeight * 0.02),
              _buildProfileCard(),
              SizedBox(height: screenHeight * 0.04),
              _buildAccountSettingsSection(),
              SizedBox(height: screenHeight * 0.04),
              _buildSignOutSection(),
              SizedBox(height: screenHeight * 0.04),
              appVersion(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Text(
      Tr.profile,
      style: const TextStyle(
        fontSize: AppConstants.titleHomeSize,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }



  Widget _buildProfileImage() {
    return Obx(() {
      final customer = controller.customer.value;

      if (customer?.image != null &&
          customer!.image!.isNotEmpty &&
          _isValidImageUrl(customer.image!)) {
        return ClipOval(
          child: CachedNetworkImage(
            imageUrl: customer.image!,
            width: 95,
            height: 95,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              width: 95,
              height: 95,
              color: const Color(0xFFF8F9FA),
              child: const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                  strokeWidth: 2,
                ),
              ),
            ),
            errorWidget: (context, url, error) => Container(
              width: 95,
              height: 95,
              color: const Color(0xFFF8F9FA),
              child: const Center(
                child: Icon(
                  Icons.person,
                  size: 50,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        );
      } else {
        // No image available, show default icon
        return ClipOval(
          child: Container(
            width: 95,
            height: 95,
            color: const Color(0xFFF8F9FA),
            child: const Center(
              child: Icon(Icons.person, size: 50, color: AppColors.textSecondary),
            ),
          ),
        );
      }
    });
  }

  Widget _buildProfileCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 2),
            blurRadius: 8,
            spreadRadius: 0,
            color: Colors.black.withValues(alpha: 0.1),
          ),
        ],
      ),
      child: Obx(() {
        if (controller.isProfileLoading.value) {
          return _buildProfileCardShimmer();
        }

        return Column(
          children: [
            // Centered profile picture with edit icon
            Center(
              child: SizedBox(
                width: 95,
                height: 115,
                // Increased height to accommodate the larger edit icon
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        width: 95,
                        height: 95,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.white,
                          border: Border.fromBorderSide(
                            BorderSide(color: Color(0xFFE5E5E5), width: 1),
                          ),
                        ),
                        child: _buildProfileImage(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Column(
              children: [
                Text(
                  controller.customer.value?.fullName ?? 'Loading...',
                  style: const TextStyle(
                    fontSize: AppConstants.mediumFontSize,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  controller.customer.value?.formattedMobileNo ?? 'Loading...',
                  style: const TextStyle(
                    fontSize: AppConstants.mediumFontSize,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }

  Widget _buildProfileCardShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Column(
        children: [
          // Avatar shimmer
          Container(
            width: 95,
            height: 95,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          // Name shimmer
          Container(
            width: 150,
            height: 20,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 8),
          // Phone shimmer
          Container(
            width: 120,
            height: 18,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountSettingsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          Tr.accountSetting,
          style: const TextStyle(
            fontSize: AppConstants.mediumFontSize,
            fontWeight: FontWeight.w400,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppConstants.smallLargePadding),
        _buildSettingsItem(
          iconPath: AppImages.profileIcon,
          title: Tr.personalInformation,
          onTap: () {
            AnalyticsService.to.logEvent('personal_info_clicked');
            ClarityService.to.trackEvent('personal_info_clicked');
            controller.navigateToPersonalInfo();
          },
        ),
        // const SizedBox(height: AppConstants.smallLargePadding),
        // _buildSettingsItem(
        //   iconPath: AppImages.card,
        //   title: Tr.billingInformation,
        //   onTap: () => controller.navigateToBillingInfo(),
        // ),
        const SizedBox(height: AppConstants.smallLargePadding),
        _buildSettingsItem(
          iconPath: AppImages.language,
          title: Tr.language,
          onTap: () {
            AnalyticsService.to.logEvent('language_settings_clicked');
            ClarityService.to.trackEvent('language_settings_clicked');
            controller.showLanguageDialog();
          },
        ),
      ],
    );
  }

  Widget _buildSignOutSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          Tr.signOut,
          style: const TextStyle(
            fontSize: AppConstants.mediumFontSize,
            fontWeight: FontWeight.w400,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppConstants.defaultPadding),
        _buildSettingsItem(
          iconPath: AppImages.logout,
          title: Tr.signOut,
          onTap: () {
            AnalyticsService.to.logEvent('signout_clicked');
            ClarityService.to.trackEvent('signout_clicked');
            controller.signOut();
          },
          iconColor: AppColors.error,
        ),
      ],
    );
  }

  Widget appVersion() {
    print("controller.appVersion.value ::: ${controller.appVersion.value}");
    return Center(
      child: Obx(() => Text(
        controller.appVersion.value.isNotEmpty
            ? '${Tr.appVersion} ${controller.appVersion.value}'
            :'',
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
      )),
    );
  }

  Widget _buildSettingsItem({
    required String iconPath,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppConstants.smallLargePadding),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              offset: const Offset(0, 2),
              blurRadius: 8,
              spreadRadius: 0,
              color: Colors.black.withValues(alpha: 0.1),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: (iconColor ?? AppColors.primary).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Image.asset(
                  iconPath,
                  scale: 4,
                  width: 20,
                  height: 20,
                  color: iconColor ?? AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: AppConstants.defaultPadding),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: AppConstants.defaultFontSize,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: AppColors.textSecondary,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
