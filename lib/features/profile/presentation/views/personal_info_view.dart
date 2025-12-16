import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../core/utils/translation_helper.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/delete_account_bottom_sheet.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/clarity_service.dart';
import '../controllers/personal_info_controller.dart';
import '../controllers/profile_controller.dart';

class PersonalInfoView extends GetView<PersonalInfoController> {
  const PersonalInfoView({super.key});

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
    final screenHeight = MediaQuery
        .of(context)
        .size
        .height;
    final screenWidth = MediaQuery
        .of(context)
        .size
        .width;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: screenHeight * 0.02),
                    _buildTopBar(),
                    SizedBox(height: screenHeight * 0.03),
                    _buildContentWithShimmer(context, screenHeight),
                  ],
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.04,
                vertical: screenHeight * 0.02,
              ),
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    offset: const Offset(0, -2),
                    blurRadius: 8,
                    spreadRadius: 0,
                    color: Colors.black.withValues(alpha: 0.05),
                  ),
                ],
              ),
              child: _buildActions(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContentWithShimmer(BuildContext context, double screenHeight) {
    return Obx(() {
      // Check if ProfileController is available and loading
      if (Get.isRegistered<ProfileController>()) {
        try {
          final ProfileController profileController = Get.find<ProfileController>();
          if (profileController.isProfileLoading.value) {
            return _buildShimmerContent(context, screenHeight);
          }
        } catch (e) {
          // ProfileController not found, show normal content
        }
      }
      
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildAvatar(),
          SizedBox(height: screenHeight * 0.05),
          _buildForm(context),
          SizedBox(height: screenHeight * 0.05),
          _deleteAccount(context),
          SizedBox(height: screenHeight * 0.02),
        ],
      );
    });
  }

  Widget _buildShimmerContent(BuildContext context, double screenHeight) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar shimmer
          Center(
            child: Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(height: screenHeight * 0.05),
          
          // First Name field shimmer
          _buildShimmerField(),
          SizedBox(height: screenHeight * 0.03),
          
          // Last Name field shimmer
          _buildShimmerField(),
          SizedBox(height: screenHeight * 0.03),
          
          // Phone field shimmer with label
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 100,
                height: 14,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Container(
                width: 100,
                height: 14,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildShimmerField(),
          SizedBox(height: screenHeight * 0.03),
          
          // Email field shimmer with label
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 80,
                height: 14,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Container(
                width: 90,
                height: 14,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildShimmerField(),
          SizedBox(height: screenHeight * 0.05),
          
          // Delete account button shimmer
          Center(
            child: Container(
              width: 150,
              height: 16,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          SizedBox(height: screenHeight * 0.02),
        ],
      ),
    );
  }

  Widget _buildShimmerField() {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        GestureDetector(
          onTap: () {
            AnalyticsService.to.logEvent('personal_info_back_clicked');
            ClarityService.to.trackEvent('personal_info_back_clicked');
            Get.back();
          },
          child: const Padding(
            padding: EdgeInsets.all(8.0),
            child: Icon(
              Icons.arrow_back_ios,
              color: AppColors.textPrimary,
              size: 20,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          Tr.personalInformationTitle,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarImage() {
    return Obx(() {
      if (controller.avatarFile.value != null) {
        return Image.file(
          controller.avatarFile.value!,
          fit: BoxFit.cover,
          width: 96,
          height: 96,
        );
      }

      if (Get.isRegistered<ProfileController>()) {
        try {
          final ProfileController profileController = Get.find<
              ProfileController>();
          final customer = profileController.customer.value;

          if (customer?.image != null && customer!.image!.isNotEmpty &&
              _isValidImageUrl(customer.image!)) {
            return CachedNetworkImage(
              imageUrl: customer.image!,
              width: 96,
              height: 96,
              fit: BoxFit.cover,
              placeholder: (context, url) =>
                  Container(
                    width: 96,
                    height: 96,
                    color: const Color(0xFFF8F9FA),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                        strokeWidth: 2,
                      ),
                    ),
                  ),
              errorWidget: (context, url, error) =>
                  Container(
                    width: 96,
                    height: 96,
                    color: const Color(0xFFF8F9FA),
                    child: _buildDefaultAvatar(),
                  ),
            );
          }
        } catch (e) {
          // Error getting profile data, continue to default
        }
      }

      // Default: Person icon
      return Container(
        width: 96,
        height: 96,
        color: const Color(0xFFF8F9FA),
        child: _buildDefaultAvatar(),
      );
    });
  }

  Widget _buildDefaultAvatar() {
    return const Center(
      child: Icon(
        Icons.person,
        size: 52,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _buildAvatar() {
    return Center(
      child: GestureDetector(
        onTap: () {
          AnalyticsService.to.logEvent('avatar_edit_clicked');
          ClarityService.to.trackEvent('avatar_edit_clicked');
          controller.onAvatarTap();
        },
        child: SizedBox(
          width: 96,
          height: 115,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.white,
                    border: Border.fromBorderSide(
                      BorderSide(color: Color(0xFFE5E5E5), width: 1),
                    ),
                  ),
                  child: ClipOval(
                    child: _buildAvatarImage(),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Center(
                  child: InkWell(
                    onTap: () {
                      AnalyticsService.to.logEvent('avatar_edit_clicked');
                      ClarityService.to.trackEvent('avatar_edit_clicked');
                      controller.onAvatarTap();
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.white,
                          width: 4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            offset: const Offset(0, 2),
                            blurRadius: 4,
                            spreadRadius: 0,
                            color: Colors.black.withValues(alpha: 0.1),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.edit,
                        color: AppColors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFirstNameInputSection(),
        SizedBox(height: MediaQuery
            .of(context)
            .size
            .height * 0.03),
        _buildLastNameInputSection(),
        SizedBox(height: MediaQuery
            .of(context)
            .size
            .height * 0.03),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              Tr.phoneNumber,
              style: const TextStyle(
                fontSize: AppConstants.defaultFontSize,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w400,
              ),
            ),
            GestureDetector(
              onTap: () {
                AnalyticsService.to.logEvent('change_number_clicked');
                ClarityService.to.trackEvent('change_number_clicked');
                controller.onChangeNumber();
              },
              child: Text(
                Tr.changeNumber,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: AppConstants.defaultFontSize,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.smallPadding),
        _buildPhoneNumberInputSection(),
        SizedBox(height: MediaQuery
            .of(context)
            .size
            .height * 0.03),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              Tr.email,
              style: const TextStyle(
                fontSize: AppConstants.defaultFontSize,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w400,
              ),
            ),
            GestureDetector(
              onTap: () {
                AnalyticsService.to.logEvent('change_email_clicked');
                ClarityService.to.trackEvent('change_email_clicked');
                controller.onChangeEmail();
              },
              child: Text(
                Tr.changeEmail,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: AppConstants.defaultFontSize,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildEmailInputSection(),
      ],
    );
  }

  Widget _buildFirstNameInputSection() {
    return CustomTextField(
      controller: controller.firstNameController,
      labelText: Tr.firstName,
      hintText: Tr.enterFirstName,
      textCapitalization: TextCapitalization.words,
      validator: controller.validateFirstName,
    );
  }

  Widget _buildLastNameInputSection() {
    return CustomTextField(
      controller: controller.lastNameController,
      labelText: Tr.lastName,
      hintText: Tr.enterLastName,
      textCapitalization: TextCapitalization.words,
      validator: controller.validateLastName,
    );
  }

  Widget _buildPhoneNumberInputSection() {
    return CustomTextField(
      key: ValueKey('phone_${controller.selectedCountryCode.value}'),
      controller: controller.phoneController,
      hintText: Tr.enterPhoneNumber,
      keyboardType: TextInputType.phone,
      maxLength: 10,
      readOnly: true,
      prefixIcon: CountryCodePicker(
        onChanged: controller.onCountryChanged,
        initialSelection: controller.selectedCountryCode.value,
        favorite: const ['+91', 'IN'],
        showCountryOnly: false,
        showOnlyCountryWhenClosed: false,
        alignLeft: false,
        showDropDownButton: true,
        showFlag: true,
        hideMainText: true,
        flagWidth: 30,
        textStyle: const TextStyle(
          fontSize: AppConstants.defaultFontSize,
          color: AppColors.textSecondary,
        ),
        dialogTextStyle: const TextStyle(
          fontSize: AppConstants.defaultFontSize,
          color: AppColors.textSecondary,
        ),
        padding: EdgeInsets.zero,
      ),
    );
  }

  Widget _buildEmailInputSection() {
    return CustomTextField(
      readOnly: true,
      controller: controller.emailController,
      hintText: Tr.enterEmail,
      keyboardType: TextInputType.emailAddress,
    );
  }

  Widget _deleteAccount(BuildContext context) {
     return InkWell(
       onTap: () {
         AnalyticsService.to.logEvent('delete_account_clicked');
         ClarityService.to.trackEvent('delete_account_clicked');
         DeleteAccountBottomSheet.show(context);
       },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            Tr.deleteAccount,
            style: const TextStyle(
              color: AppColors.error,
              fontSize: 16,
              fontWeight: FontWeight.w400,
              decorationColor: AppColors.error,
              decoration: TextDecoration.underline,
            ),
          ),
          SizedBox(width: MediaQuery
              .of(context)
              .size
              .width * 0.01),
          SvgPicture.asset(
            height: 20,
            width: 20,
            AppImages.icInfo,
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () {
              AnalyticsService.to.logEvent('personal_info_cancel_clicked');
              ClarityService.to.trackEvent('personal_info_cancel_clicked');
              Get.back();
            },
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.border),
              backgroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              Tr.cancel,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Obx(
                () =>
                ElevatedButton(
                  onPressed: controller.isSaving.value ? null : () {
                    AnalyticsService.to.logEvent('personal_info_save_clicked');
                    ClarityService.to.trackEvent('personal_info_save_clicked');
                    controller.onSave();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0
                  ),
                  child: controller.isSaving.value
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.white),
                    ),
                  )
                      : Text(
                    Tr.saveDetails,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
          ),
        ),
      ],
    );
  }

}
