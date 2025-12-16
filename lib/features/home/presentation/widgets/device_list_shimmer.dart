import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';

class DeviceListShimmer extends StatelessWidget {
  const DeviceListShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.greyLight,
      highlightColor: AppColors.white,
      child: Column(
        children: [
          // Drag handle shimmer
          Container(
            margin: const EdgeInsets.only(top: AppConstants.smallPadding),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.greyLight,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header shimmer
          Padding(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Column(
              children: [
                // Segmented control shimmer
                Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.greyLight,
                    borderRadius: BorderRadius.circular(AppConstants.largeRadius),
                  ),
                ),

                const SizedBox(height: AppConstants.defaultPadding),

                // Device count and Add Device button shimmer
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildShimmerBox(width: 80, height: 16),
                    _buildShimmerBox(width: 60, height: 16),
                  ],
                ),
              ],
            ),
          ),

          // Device list shimmer
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.defaultPadding,
              ),
              itemCount: 5, // Show 5 shimmer items
              itemBuilder: (context, index) => _buildDeviceCardShimmer(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceCardShimmer() {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.extraLargeRadius),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          // Device image shimmer
          Expanded(
            flex: 1,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Container(
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.greyLight,
                  borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
                ),
              ),
            ),
          ),

          const SizedBox(width: AppConstants.defaultPadding),

          // Device info shimmer
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Device name shimmer
                  _buildShimmerBox(width: double.infinity, height: 16),
                  const SizedBox(height: 4),
                  _buildShimmerBox(width: 120, height: 16),

                  const SizedBox(height: AppConstants.smallPadding),

                  // Status shimmer
                  Row(
                    children: [
                      _buildShimmerBox(width: 60, height: 24, borderRadius: 12),
                      const SizedBox(width: AppConstants.smallPadding),
                      _buildShimmerBox(width: 24, height: 24, borderRadius: 12),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerBox({
    double? width,
    required double height,
    double borderRadius = 8,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.greyLight,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}
