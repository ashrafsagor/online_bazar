import 'package:flutter/material.dart';

import '../constants/app_sizes.dart';
import '../theme/app_colors.dart';

/// Reusable loading indicator widget used across the app.
class AppLoadingIndicator extends StatelessWidget {
  final Color color;
  final double size;
  final double strokeWidth;

  const AppLoadingIndicator({
    super.key,
    this.color = AppColors.white,
    this.size = AppSizes.loaderSize,
    this.strokeWidth = AppSizes.loaderStrokeWidth,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(color),
        strokeWidth: strokeWidth,
      ),
    );
  }
}
