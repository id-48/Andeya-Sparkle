import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class HomeShimmer extends StatelessWidget {
  const HomeShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Logo shimmer
        Padding(
          padding: const EdgeInsets.all(16),
          child: _buildShimmerBox(
            width: 120,
            height: 40,
          ),
        ),
        const SizedBox(height: 8),
        
        // Device image shimmer
        Center(
          child: _buildShimmerBox(
            width: MediaQuery.of(context).size.width * 0.8,
            height: MediaQuery.of(context).size.height * 0.3,
            borderRadius: 20,
          ),
        ),
        
        const SizedBox(height: 12),
        
        // TDS and Water Consumption cards shimmer
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            children: [
              Expanded(
                child: _buildShimmerBox(
                  height: 120,
                  borderRadius: 12,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildShimmerBox(
                  height: 120,
                  borderRadius: 12,
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 24),
        
        // Filters title shimmer
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _buildShimmerBox(
            width: 100,
            height: 20,
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Filter cards shimmer
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              _buildFilterCardShimmer(),
              const SizedBox(height: 16),
              _buildFilterCardShimmer(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterCardShimmer() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          _buildShimmerBox(
            width: 108,
            height: 108,
            borderRadius: 12,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildShimmerBox(
                  width: double.infinity,
                  height: 16,
                ),
                const SizedBox(height: 8),
                _buildShimmerBox(
                  width: double.infinity,
                  height: 14,
                ),
                const SizedBox(height: 8),
                _buildShimmerBox(
                  width: double.infinity,
                  height: 6,
                  borderRadius: 3,
                ),
              ],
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
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

