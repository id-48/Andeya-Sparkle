import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:soft_edge_blur/soft_edge_blur.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../core/utils/translation_helper.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/clarity_service.dart';
import '../controllers/filter_info_controller.dart';

class FilterInfoView extends GetView<FilterInfoController> {
  const FilterInfoView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Obx(() {
          final loading = controller.isLoading.value;
          final info = controller.filterInfo.value;
          if (loading || info == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final formattedRegisteredOn = (() {
            try {
              final dt = DateTime.parse(info.registeredOn);
              return DateFormat('dd MMM yyyy').format(dt);
            } catch (_) {
              return info.registeredOn;
            }
          })();
          final displayStatus = info.status.isNotEmpty
              ? '${info.status[0].toUpperCase()}${info.status.substring(1).toLowerCase()}'
              : info.status;
          return Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppConstants.defaultPadding,
            horizontal: AppConstants.defaultPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  InkWell(
                    onTap: () {
                      AnalyticsService.to.logEvent('filter_info_back_clicked');
                      ClarityService.to.trackEvent('filter_info_back_clicked');
                      controller.onBackPressed();
                    },
                    child: const Icon(
                      Icons.arrow_back_ios,
                      color: AppColors.textPrimary,
                      size: AppConstants.defaultIconSize,
                    ),
                  ),
                  const SizedBox(width: AppConstants.defaultPadding),
                  Text(
                    Tr.filterInformation,
                    style: const TextStyle(
                      fontSize: AppConstants.titleHomeSize,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 16),
                  Center(
                    child: SoftEdgeBlur(
                      edges: [
                        EdgeBlur(
                          type: EdgeType.bottomEdge,
                          size: MediaQuery.sizeOf(context).height * 0.15,
                          sigma: 16,
                          controlPoints: [
                            ControlPoint(
                              position: 1,
                              type: ControlPointType.transparent,
                            ),
                            ControlPoint(
                              position: 0.6,
                              type: ControlPointType.visible,
                            ),
                            ControlPoint(
                              position: 0,
                              type: ControlPointType.visible,
                            ),
                          ],
                        ),
                      ],
                      child: Stack(
                        children: [
                          // Show product image from API if available with graceful fallback
                          info.imagePath.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: info.imagePath,
                                  fit: BoxFit.contain,
                                  placeholder: (context, url) => Image.asset(
                                    AppImages.filter,
                                    scale: 4,
                                  ),
                                  errorWidget: (context, url, error) => Image.asset(
                                    AppImages.filter,
                                    scale: 4,
                                  ),
                                )
                              : Image.asset(AppImages.filter, scale: 4),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              height:
                                  MediaQuery.sizeOf(context).height * 0.15,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    AppColors.white.withOpacity(0.0),
                                    AppColors.white.withOpacity(0.3),
                                    AppColors.white.withOpacity(0.8),
                                  ],
                                  stops: const [0.0, 0.6, 1.0],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              Transform.translate(
                offset: Offset(0, -MediaQuery.of(context).size.height * 0.08),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(
                          AppConstants.extraLargeRadius,
                        ),
                        border: Border.all(
                          color: AppColors.border.withOpacity(0.5),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.border.withOpacity(0.1),
                            spreadRadius: 0,
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(
                          AppConstants.defaultPadding,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    info.title,
                                    style: const TextStyle(
                                      fontSize: AppConstants.mediumFontSize,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    AnalyticsService.to.logEvent(
                                      'filter_info_edit_clicked',
                                    );
                                    ClarityService.to.trackEvent(
                                      'filter_info_edit_clicked',
                                    );
                                    controller.onEditPressed();
                                  },
                                  child: Image.asset(
                                    AppImages.editFilterInfo,
                                    scale: 4,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppConstants.smallPadding),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  Tr.makeBy,
                                  style: TextStyle(
                                    fontSize: AppConstants.smallFontSize,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.textPrimary.withOpacity(0.6),
                                  ),
                                ),
                                Text(
                                  " ${info.manufacturer}",
                                  style: const TextStyle(
                                    fontSize: AppConstants.smallFontSize,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(
                                  width: AppConstants.defaultPadding,
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppConstants.defaultPadding,
                                    vertical: AppConstants.smallPadding,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: info.status.toLowerCase() == 'active'
                                          ? AppColors.success
                                          : AppColors.error,
                                      width: 1,
                                    ),
                                    color: (info.status.toLowerCase() == 'active'
                                            ? AppColors.success
                                            : AppColors.error)
                                        .withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(
                                      AppConstants.defaultRadius,
                                    ),
                                  ),
                                  child: Text(
                                    displayStatus,
                                    style: TextStyle(
                                      fontSize: AppConstants.smallFontSize,
                                      fontWeight: FontWeight.w500,
                                      color: info.status.toLowerCase() == 'active'
                                          ? AppColors.success
                                          : AppColors.error,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),


              Transform.translate(
                offset: Offset(0, -MediaQuery.of(context).size.height * 0.06),

                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(
                      AppConstants.extraLargeRadius,
                    ),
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
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    Tr.serialNumber,
                                    style: const TextStyle(
                                      fontSize: AppConstants.smallFontSize,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: AppConstants.smallPadding,
                                  ),
                                  Text(
                                    info.serialNumber,
                                    style: TextStyle(
                                      fontSize: AppConstants.defaultFontSize,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.textPrimary.withOpacity(
                                        0.6,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    Tr.model,
                                    style: const TextStyle(
                                      fontSize: AppConstants.smallFontSize,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: AppConstants.smallPadding,
                                  ),
                                  Text(
                                    info.model,
                                    style: TextStyle(
                                      fontSize: AppConstants.defaultFontSize,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary.withOpacity(
                                        0.6,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppConstants.defaultPadding),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    Tr.registeredOn,
                                    style: const TextStyle(
                                      fontSize: AppConstants.smallFontSize,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: AppConstants.smallPadding,
                                  ),
                                  Text(
                                    formattedRegisteredOn,
                                    style: TextStyle(
                                      fontSize: AppConstants.smallFontSize,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.textPrimary.withOpacity(
                                        0.6,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    Tr.warranty,
                                    style: const TextStyle(
                                      fontSize: AppConstants.smallFontSize,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: AppConstants.smallPadding,
                                  ),
                                  Text(
                                    info.warranty,
                                    style: const TextStyle(
                                      fontSize: AppConstants.smallFontSize,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.error,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
        }),
      ),
    );
  }
}
