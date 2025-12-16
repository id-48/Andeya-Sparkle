import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:soft_edge_blur/soft_edge_blur.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../core/models/filter_model.dart';
import '../../../../core/models/tds_data_model.dart';
import '../../../../core/utils/translation_helper.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/clarity_service.dart';
import '../../../../core/widgets/wave.dart';
import '../controllers/home_controller.dart';
import '../widgets/device_list_bottom_sheet.dart';
import '../widgets/home_shimmer.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await controller.refreshData();
            final current = controller.selectedDevice.value;
            if (current != null) {
              await controller.loadUnitDetails(current);
            }
          },
          child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Image.asset(
                  AppImages.splashLogo,
                  width: AppConstants.homeIconPadding,
                  height: AppConstants.smallImageSize,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 8),
              Obx(() {
                if (controller.isLoading.value && controller.devices.isEmpty) {
                  return const HomeShimmer();
                }

                if (!controller.isLoading.value && controller.devices.isEmpty) {
                  return _buildNoDeviceState(context);
                }

                final unitDetails = controller.selectedUnitDetails.value;
                if (unitDetails == null) {
                  return const HomeShimmer();
                }

                return Stack(
                  children: [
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
                            Builder(
                              builder: (context) {
                                final imageUrl = unitDetails.productImage;
                                if (imageUrl.isNotEmpty) {
                                  return CachedNetworkImage(
                                    width:
                                        MediaQuery.sizeOf(context).width * 0.8,
                                    imageUrl: imageUrl,
                                    fit: BoxFit.contain,
                                    placeholder: (context, url) => Image.asset(
                                      AppImages.filter,
                                      width:
                                          MediaQuery.sizeOf(context).width *
                                          0.8,
                                      fit: BoxFit.contain,
                                      scale: 4,
                                    ),
                                    errorWidget: (context, url, error) =>
                                        Image.asset(
                                          AppImages.filter,
                                          width:
                                              MediaQuery.sizeOf(context).width *
                                              0.8,
                                          fit: BoxFit.contain,
                                          scale: 4,
                                        ),
                                  );
                                } else {
                                  return Image.asset(
                                    width:
                                        MediaQuery.sizeOf(context).width * 0.8,
                                    AppImages.filter,
                                    fit: BoxFit.contain,
                                    scale: 4,
                                  );
                                }
                              },
                            ),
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
                                      Colors.white.withOpacity(0.0),
                                      Colors.white.withOpacity(0.3),
                                      Colors.white.withOpacity(0.8),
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

                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        height: MediaQuery.sizeOf(context).height * 0.15,
                        decoration: BoxDecoration(
                          gradient: AppColors.homeGradient,
                        ),
                      ),
                    ),

                    Positioned(
                      top: 60,
                      right: 0,
                      child: _buildStatusIndicator(unitDetails.status),
                    ),

                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 16,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            InkWell(
                              onTap: () {
                                AnalyticsService.to.logEvent(
                                  'device_list_opened',
                                );
                                ClarityService.to.trackEvent(
                                  'device_list_opened',
                                );
                                _showDeviceListBottomSheet(context);
                              },
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Builder(
                                        builder: (context) {
                                          final productModelName =
                                              unitDetails.unitName ??
                                              Tr.smartWaterPurifier;

                                          return Text(
                                            productModelName,
                                            style: const TextStyle(
                                              fontSize:
                                                  AppConstants.titleHomeSize,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textPrimary,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          );
                                        },
                                      ),
                                      const SizedBox(width: 6),
                                      const Icon(
                                        Icons.expand_more,
                                        color: AppColors.textSecondary,
                                      ),
                                    ],
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Row(
                                      children: [
                                        SvgPicture.asset(
                                          fit: BoxFit.cover,
                                          height: 20,
                                          width: 20,
                                          AppImages.wifi,
                                        ),
                                        const SizedBox(width: 12),
                                        InkWell(
                                          onTap: () {
                                            AnalyticsService.to.logEvent(
                                              'filter_info_opened',
                                            );
                                            ClarityService.to.trackEvent(
                                              'filter_info_opened',
                                            );
                                            Get.toNamed('/filter-info');
                                          },
                                          child: SvgPicture.asset(
                                            fit: BoxFit.cover,
                                            height: 30,
                                            width: 30,
                                            AppImages.information,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        InkWell(
                                          onTap: () {
                                            AnalyticsService.to.logEvent(
                                              'device_settings_opened',
                                            );
                                            ClarityService.to.trackEvent(
                                              'device_settings_opened',
                                            );
                                            Get.toNamed('/filter-settings');
                                          },
                                          child: SvgPicture.asset(
                                            height: 30,
                                            width: 30,
                                            fit: BoxFit.cover,
                                            AppImages.setting,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  Tr.lastUpdatedOn,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Builder(
                                  builder: (context) {
                                    final updatedAt = unitDetails.updatedAt;

                                    if (updatedAt.isNotEmpty) {
                                      try {
                                        final dateTime = DateTime.parse(
                                          updatedAt,
                                        );
                                        final formattedDate = DateFormat(
                                          'dd MMM yyyy, hh:mm a',
                                        ).format(dateTime);
                                        return Text(
                                          formattedDate,
                                          style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        );
                                      } catch (e) {
                                        return Text(
                                          updatedAt,
                                          style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        );
                                      }
                                    }
                                    return const SizedBox.shrink();
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }),
              const SizedBox(height: 12),
              Obx(() {
                final unitDetails = controller.selectedUnitDetails.value;
                final readableParams =
                    unitDetails?.dataDefinitions.readableparams;

                // Field presence checks
                final hasTdsField = readableParams?.tds != null;
                final hasWaterConsField =
                    readableParams?.waterConsumption != null;

                // Data availability checks
                final hasTdsData =
                    hasTdsField && controller.tdsDataPoints.isNotEmpty;
                final hasWaterConsData =
                    hasWaterConsField &&
                    (controller.waterConsumptionValue.value.isNotEmpty &&
                        controller.waterConsumptionValue.value != '-');

                if (!hasTdsData && !hasWaterConsData) {
                  return const SizedBox.shrink();
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Left slot: show TDS if available, otherwise Water if only Water exists
                      Expanded(
                        child: hasTdsData
                            ? _buildTdsCard(context, readableParams!.tds!)
                            : (hasWaterConsData
                                ? _buildWaterConsumptionCard(
                                    context,
                                    readableParams!.waterConsumption!,
                                  )
                                : const SizedBox.shrink()),
                      ),

                      if (hasTdsData && hasWaterConsData)
                        const SizedBox(width: 15),

                      // Right slot: show Water only when both exist; else keep empty
                      Expanded(
                        child: (hasTdsData && hasWaterConsData)
                            ? _buildWaterConsumptionCard(
                                context,
                                readableParams!.waterConsumption!,
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 24),
              // Filters Title & List - show empty state when no data
              Obx(() {
                final unitDetails = controller.selectedUnitDetails.value;
                final filters = _getFilterDataFromApi(unitDetails);

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Tr.filters,
                        style: const TextStyle(
                          fontSize: AppConstants.mediumFontSize,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Show empty state if no filters, otherwise show filter list
                      if (filters.isEmpty)
                        _buildEmptyFiltersState(context)
                      else
                        Column(
                          children: filters
                              .map((filter) => _buildFilterCard(filter))
                              .toList(),
                        ),
                    ],
                  ),
                );
              }),

              const SizedBox(height: 60),
            ],
          ),
          ),
        ),
      ),
    );
  }

  List<FilterModel> _getFilterDataFromApi(unitDetails) {
    try {
      if (unitDetails
              ?.dataDefinitions
              .filterAttributes
              .filterGroup1
              ?.groupDefinition
              .filters !=
          null) {
        final filters = unitDetails
            .dataDefinitions
            .filterAttributes
            .filterGroup1!
            .groupDefinition
            .filters;
        if (filters.isNotEmpty) {
          return filters.entries.map<FilterModel>((entry) {
            final filter = entry.value;
            final filterId = entry.key;
            
            // Get indicator level from controller
            final indicatorLevel = controller.filterIndicatorLevels[filterId];
            
            // Convert indicator level to progress (0.0 to 1.0)
            double progress = 0.85; // Default progress
            if (indicatorLevel != null && indicatorLevel.isNotEmpty) {
              try {
                // Parse the indicator level as a percentage (0-100) and convert to 0.0-1.0
                final levelValue = double.parse(indicatorLevel);
                progress = (levelValue / 100.0).clamp(0.0, 1.0);
              } catch (e) {
                Logger.w('Error parsing indicator level for filter $filterId: $indicatorLevel');
                progress = 0.85; // Use default if parsing fails
              }
            }
            
            return FilterModel(
              id: filterId,
              title: filter.displayName.isNotEmpty
                  ? filter.displayName
                  : 'Filter',
              description: filter.description.isNotEmpty
                  ? filter.description
                  : 'Filter description',
              imagePath: filter.displayimage.isNotEmpty
                  ? filter.displayimage
                  : AppImages.filter1,
              progress: progress,
              hasWarning: false,
              indicatorLevel: indicatorLevel,
            );
          }).toList();
        }
      }
    } catch (e) {
      Logger.e('Error parsing filter data', error: e);
    }
    return [];
  }

  Widget _buildStatusIndicator(String status) {
    final isActive = status.toLowerCase() == 'active';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFE8F5E8) : const Color(0xFFFFE8E8),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          bottomLeft: Radius.circular(30),
        ),
        border: Border.all(
          color: isActive
              ? AppColors.success.withOpacity(0.2)
              : AppColors.error.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Center(
              child: Container(
                width: 15,
                height: 15,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.2),
                ),
                child: Center(
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isActive ? AppColors.success : AppColors.error,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            isActive ? 'Active' : status,
            style: TextStyle(
              color: isActive ? AppColors.success : AppColors.error,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoDeviceState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 30, bottom: 8.0),
      child: Column(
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
                    ControlPoint(position: 0.6, type: ControlPointType.visible),
                    ControlPoint(position: 0, type: ControlPointType.visible),
                  ],
                ),
              ],
              child: Stack(
                children: [
                  SvgPicture.asset(
                    AppImages.emptyFilter,
                    fit: BoxFit.contain,
                    height: MediaQuery.sizeOf(context).height * 0.4,
                    width: MediaQuery.sizeOf(context).width,
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      height: MediaQuery.sizeOf(context).height * 0.15,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withOpacity(0.0),
                            Colors.white.withOpacity(0.3),
                            Colors.white.withOpacity(0.8),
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
          const SizedBox(height: 24),
          Center(
            child: Text(
              Tr.noDeviceConnected,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              Tr.pleaseConnectDevice,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: SizedBox(
              width: MediaQuery.sizeOf(context).width * 0.9,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                onPressed: () {
                  AnalyticsService.to.logEvent('connect_device_tapped');
                  ClarityService.to.trackEvent('connect_device_tapped');
                  _showDeviceListBottomSheet(context);
                },
                child: Text(
                  Tr.connectDevice,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyFiltersState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.extraLargePadding),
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
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Empty Filters Icon
            Center(
              child: SvgPicture.asset(
                AppImages.emptyFiltersIcon,
                width: 60,
                height: 60,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 24),

            Text(
              Tr.notConnectFilter,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterCard(FilterModel filter) {
    // Check if imagePath is a network URL or local asset
    final isNetworkImage =
        filter.imagePath.startsWith('http://') ||
        filter.imagePath.startsWith('https://');

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              height: 108,
              width: 108,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: isNetworkImage
                    ? CachedNetworkImage(
                        imageUrl: filter.imagePath,
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            Image.asset(AppImages.filter1, fit: BoxFit.cover),
                        errorWidget: (context, url, error) =>
                            Image.asset(AppImages.filter1, fit: BoxFit.cover),
                      )
                    : Image.asset(filter.imagePath, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    filter.title,
                    style: const TextStyle(
                      fontSize: AppConstants.defaultFontSize,
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    filter.description,
                    style: const TextStyle(
                      fontSize: AppConstants.smallFontSize,
                      fontWeight: FontWeight.w500,
                      color: AppColors.black,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Obx(() {
                    // Hide indicator bar entirely if controller.showFilterIndicators is false
                    if (!controller.showFilterIndicators.value) {
                      return const SizedBox.shrink();
                    }
                    return Container(
                      height: 6,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        color: const Color(0xFFF0F0F0),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: filter.progress,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3),
                            gradient: _getProgressGradient(filter.progress),
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeviceListBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Obx(
        () => DeviceListBottomSheet(
          devices: controller.devices,
          isLoading: controller.isLoading.value && controller.devices.isEmpty,
        ),
      ),
    );

    // Load data if not cached, or refresh in background if cached
    if (controller.devices.isEmpty) {
      controller.getDevicesData();
    } else {
      // Refresh data in background for next time
      controller.refreshDevices();
    }
  }

  /// Get progress gradient based on progress value
  LinearGradient _getProgressGradient(double progress) {
    // Create a gradient that transitions from green to red based on progress
    // Similar to the UI shown in the image
    if (progress <= 0.2) {
      // Green for low progress (good condition)
      return const LinearGradient(
        colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      );
    } else if (progress <= 0.4) {
      // Yellow-green for medium-low progress
      return const LinearGradient(
        colors: [Color(0xFF8BC34A), Color(0xFFCDDC39)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      );
    } else if (progress <= 0.6) {
      // Yellow for medium progress
      return const LinearGradient(
        colors: [Color(0xFFFFEB3B), Color(0xFFFFC107)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      );
    } else if (progress <= 0.8) {
      // Orange for medium-high progress
      return const LinearGradient(
        colors: [Color(0xFFFF9800), Color(0xFFFF5722)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      );
    } else {
      // Red for high progress (needs attention)
      return const LinearGradient(
        colors: [Color(0xFFF44336), Color(0xFFE91E63)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      );
    }
  }

  Widget _buildTdsCard(BuildContext context, tdsParam) {
    return Container(
      height: MediaQuery.sizeOf(context).height * 0.2,
      width: double.infinity,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                tdsParam?.display?.name ?? '',
                style: const TextStyle(
                  fontSize: AppConstants.mediumFontSize,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          // TDS Graph with value overlay
          Expanded(
            flex: 7,
            child: Stack(
              children: [
                Obx(() {
                  final dataPoints = controller.tdsDataPoints;

                  if (dataPoints.isEmpty) {
                    return SizedBox(
                      height: MediaQuery.of(context).size.height * 0.3,
                    );
                  }

                  return SizedBox(
                    height: MediaQuery.of(context).size.height * 0.15,
                    child: Stack(
                      children: [
                        Align(
                          alignment: Alignment.topCenter,
                          child: SfCartesianChart(
                            plotAreaBorderWidth: 0,
                            margin: const EdgeInsets.all(0),
                            primaryXAxis: const DateTimeAxis(isVisible: false),
                            primaryYAxis: const NumericAxis(isVisible: false),
                            series: <CartesianSeries>[
                              SplineAreaSeries<TdsDataPoint, DateTime>(
                                dataSource: dataPoints,
                                xValueMapper: (TdsDataPoint data, _) =>
                                    DateTime.fromMillisecondsSinceEpoch(
                                      data.timestamp * 1000,
                                    ),
                                yValueMapper: (TdsDataPoint data, _) =>
                                    double.tryParse(data.value.toString()) ??
                                    0.0,
                                color: AppColors.success.withValues(alpha: 0.3),
                                borderColor: AppColors.success,
                                borderWidth: 2,
                                gradient: AppColors.tdsGradient,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                // Value display overlay
                Positioned(
                  bottom: 0,
                  left: 0,
                  child: Obx(() {
                    final dataPoints = controller.tdsDataPoints;
                    final latestValue = dataPoints.isNotEmpty
                        ? dataPoints.first.value.toString()
                        : '-';

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.defaultRadius,
                        vertical: AppConstants.smallPadding,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Stack(
                            children: [
                              // Stroke text
                              RichText(
                                text: TextSpan(
                                  style: DefaultTextStyle.of(context).style,
                                  children: [
                                    TextSpan(
                                      text: latestValue,
                                      style: TextStyle(
                                        fontSize: AppConstants.extraLargePadding,
                                        fontWeight: FontWeight.w600,
                                        foreground: Paint()
                                          ..style = PaintingStyle.stroke
                                          ..strokeWidth = 4
                                          ..color = Colors.white,
                                      ),
                                    ),
                                    TextSpan(
                                      text: " " + tdsParam?.unit ?? '',
                                      style: const TextStyle(
                                        fontSize: AppConstants.smallFontSize,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Fill text
                              RichText(
                                text: TextSpan(
                                  style: DefaultTextStyle.of(context).style,
                                  children: [
                                    TextSpan(
                                      text: latestValue,
                                      style: const TextStyle(
                                        fontSize: AppConstants.extraLargePadding,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.green,
                                      ),
                                    ),
                                    TextSpan(
                                      text: " " + tdsParam?.unit ?? '',
                                      style: const TextStyle(
                                        fontSize: AppConstants.smallFontSize,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaterConsumptionCard(
    BuildContext context,
    waterConsumptionParam,
  ) {
    return Container(
      height: MediaQuery.sizeOf(context).height * 0.2,
      width: double.infinity,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.titleHomeSize,
              vertical: AppConstants.smallLargePadding,
            ),
            child: Text(
              waterConsumptionParam?.display?.name ?? '',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: AppConstants.mediumFontSize,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.titleHomeSize,
            ),
            child: Obx(
              () => Row(
                children: [
                  Flexible(
                    child: Text(
                      controller.waterConsumptionValue.value,
                      style: const TextStyle(
                        fontSize: AppConstants.defaultFontSize,
                        fontWeight: FontWeight.w400,
                        color: AppColors.primary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Flexible(
                    child: Text(
                      " ${waterConsumptionParam?.unit ?? ''}",
                      style: const TextStyle(
                        fontSize: AppConstants.smallFontSize,
                        fontWeight: FontWeight.w400,
                        color: AppColors.primary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(AppConstants.extraLargeRadius),
                  bottomRight: Radius.circular(AppConstants.extraLargeRadius),
                ),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.0968,
                  width: double.infinity,
                  child: const WaveAnimation(),
                ),
              ),
              Positioned(
                bottom: 20,
                right: 10,
                child: Image.asset(
                  AppImages.glass,
                  fit: BoxFit.contain,
                  scale: 4,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
