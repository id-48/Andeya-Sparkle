import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';

class WifiListShimmer extends StatelessWidget {
  const WifiListShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.greyLight,
      highlightColor: AppColors.white,
      child: ListView.separated(
        itemCount: 6, // Show 6 shimmer items
        separatorBuilder: (context, index) => const Divider(
          height: 1,
          color: AppColors.border,
        ),
        itemBuilder: (context, index) => _buildWifiItemShimmer(),
      ),
    );
  }

  Widget _buildWifiItemShimmer() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          // WiFi icon shimmer
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: AppColors.greyLight,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 16),
          // WiFi name shimmer
          Expanded(
            child: _buildShimmerBox(
              width: double.infinity,
              height: 14,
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

