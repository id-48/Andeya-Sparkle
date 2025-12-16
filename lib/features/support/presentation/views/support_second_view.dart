import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:sparkle/core/constants/app_images.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/translation_helper.dart';
import '../../../../core/utils/status_bar_util.dart';
import '../controllers/support_second_controller.dart';

class SupportSecondView extends GetView<SupportSecondController> {
  const SupportSecondView({super.key});

  @override
  Widget build(BuildContext context) {
    StatusBarUtil.setStatusBarStyle();
    
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          Tr.support,
          style: const TextStyle(
            fontSize: AppConstants.titleHomeSize,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.defaultPadding,
            vertical: AppConstants.defaultPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildMainAssistanceCard(),
              const SizedBox(height: AppConstants.largePadding),
              _buildContactUsSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainAssistanceCard() {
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
      child: Column(
        children: [
          _buildSupportImage(),
          const SizedBox(height: AppConstants.largePadding),
          _buildWelcomeText(),
          const SizedBox(height: AppConstants.smallPadding),
          _buildDescriptionText(),
        ],
      ),
    );
  }

  Widget _buildSupportImage() {
    return SvgPicture.asset(
      AppImages.supportSecond,
      fit: BoxFit.contain,
    );
  }

  Widget _buildWelcomeText() {
    return Text(
      Tr.helloHowCanWeHelpYou,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildDescriptionText() {
    return Text(
      Tr.shareYourConcernAndWeWillProvideHelp,
      style: const TextStyle(
        fontSize: 14,
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w400,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildContactUsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          Tr.contactUs,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppConstants.defaultPadding),
        _buildPhoneContact(),
        const SizedBox(height: AppConstants.smallPadding),
        _buildEmailContact(),
      ],
    );
  }

  Widget _buildPhoneContact() {
    return GestureDetector(
      onTap: controller.makePhoneCall,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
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
        child: Row(
          children: [
          SvgPicture.asset(
          AppImages.phone,
          fit: BoxFit.contain,
        ),
            const SizedBox(width: AppConstants.defaultPadding),
            const Text(
              '+91 98929 34556',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailContact() {
    return GestureDetector(
      onTap: controller.sendEmail,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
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
        child: Row(
          children: [
          SvgPicture.asset(
          AppImages.email,
          fit: BoxFit.contain,
                  ),
            const SizedBox(width: AppConstants.defaultPadding),
            const Expanded(
              child: Text(
                'rohanshukla32@email.com',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
