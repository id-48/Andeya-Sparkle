import 'package:flutter/material.dart';
import 'package:wave/wave.dart';
import 'package:wave/config.dart';
import 'package:sparkle/core/constants/app_colors.dart';

class WaveAnimation extends StatelessWidget {
  const WaveAnimation({super.key});

  @override
  Widget build(BuildContext context) {
    return WaveWidget(
      config: CustomConfig(
        gradients: [
          [
            AppColors.primary.withValues(alpha: 0.3),
            AppColors.primary.withValues(alpha: 0.4),
          ],
          [
            AppColors.primary.withValues(alpha: 0.5),
            AppColors.primary.withValues(alpha: 0.6),
          ],
          [
            AppColors.primary.withValues(alpha: 0.7),
            AppColors.primary.withValues(alpha: 0.8),
          ],
        ],
        durations: [
          6000,
          4000,
          5000,
        ],
        heightPercentages: [
          0.35,
          0.40,
          0.45,
        ],
        gradientBegin: Alignment.bottomLeft,
        gradientEnd: Alignment.topRight,
      ),
      size: const Size(double.infinity, double.infinity),
      waveAmplitude: 0,
      backgroundColor: Colors.transparent,
    );
  }
}