import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/translation_helper.dart';
import '../../../../core/utils/status_bar_util.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/clarity_service.dart';
import '../controllers/main_controller.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';

class MainView extends GetView<MainController> {
  const MainView({super.key});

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
    StatusBarUtil.setStatusBarStyle();
    
    return Container(
      color: AppColors.background,
      child: SafeArea(
        child: Scaffold(
          backgroundColor: AppColors.transprent,
          body: Stack(
            children: [
              // Main content area
              Obx(() => controller.pages[controller.currentIndex.value]),
              // Custom bottom navigation bar
              Align(
                alignment: Alignment.bottomCenter,
                child: SizedBox(
                  height: MediaQuery.sizeOf(context).height * 0.11,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(40),
                    child: _buildBottomNavigation(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    final ProfileController profileController = Get.find<ProfileController>();
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.textPrimary,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Obx(
        () => Row(
          children: [
            bottomBarItem(() {
              final eventNames = ['tab_home_clicked', 'tab_support_clicked', 'tab_profile_clicked'];
              AnalyticsService.to.logEvent(eventNames[0]);
              ClarityService.to.trackEvent(eventNames[0]);
            }, AppImages.home, Tr.homeTitle, controller, 0),
            bottomBarItem(() {
              final eventNames = ['tab_home_clicked', 'tab_support_clicked', 'tab_profile_clicked'];
              AnalyticsService.to.logEvent(eventNames[1]);
              ClarityService.to.trackEvent(eventNames[1]);
            }, AppImages.call, Tr.support, controller, 1),
            bottomBarItem(() {
              final eventNames = ['tab_home_clicked', 'tab_support_clicked', 'tab_profile_clicked'];
              AnalyticsService.to.logEvent(eventNames[2]);
              ClarityService.to.trackEvent(eventNames[2]);
            }, AppImages.profile, Tr.profile, controller, 2, profileController: profileController),
          ],
        ),
      ),
    );
  }

  Widget bottomBarItem(
    VoidCallback onTap,
    String iconPath,
    String label,
    MainController controller,
    int index, {
    ProfileController? profileController,
  }) {
    return Expanded(
      child: Obx(() {
        final isSelected = controller.currentIndex.value == index;
        
        return GestureDetector(
          onTap: () {
            controller.changeIndex(index);
            onTap();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            height: 60,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(40),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(
                  scale: isSelected ? 0.9 : 1.0,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  child: index == 2 && profileController != null
                      ? _buildProfileImage(profileController, isSelected: isSelected)
                      : Image.asset(
                          iconPath,
                          width: isSelected ? 26 : 26,
                          height: isSelected ? 26 : 26,
                          color: AppColors.white,
                        ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  child: isSelected
                      ? Row(
                          children: [
                            const SizedBox(width: 8),
                            AnimatedOpacity(
                              opacity: isSelected ? 1.0 : 0.0,
                              duration: const Duration(milliseconds: 200),
                              child: Text(
                                label,
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildProfileImage(ProfileController profileController, {required bool isSelected}) {
    final size = isSelected ? 26.0 : 28.0;
    
    return Obx(() {
      final customer = profileController.customer.value;
      final hasProfileImage = customer?.image != null && 
          customer!.image!.isNotEmpty && 
          _isValidImageUrl(customer.image!);

      if (hasProfileImage) {
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.white,
              width: 1.5,
            ),
          ),
          child: ClipOval(
            child: CachedNetworkImage(
              imageUrl: customer.image!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                width: size,
                height: size,
                color: AppColors.primary.withValues(alpha: 0.1),
                child: Center(
                  child: SizedBox(
                    width: size * 0.5,
                    height: size * 0.5,
                    child: const CircularProgressIndicator(
                      strokeWidth: 1,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              errorWidget: (context, url, error) => Image.asset(
                AppImages.profile,
                width: size,
                height: size,
              ),
            ),
          ),
        );
      } else {
        return SvgPicture.asset(
          fit: BoxFit.contain,
          AppImages.user,
        );
      }
    });
  }
}
