import 'package:flutter/material.dart';

import '../constants/app_sizes.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';

/// Reusable horizontal divider with centered text (e.g. "OR").
class OrDivider extends StatelessWidget {
  final String? text;

  const OrDivider({
    super.key,
    this.text,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor = isDark ? AppColors.borderDark : AppColors.borderLight;

    return Row(
      children: [
        Expanded(child: Divider(color: dividerColor, thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.p12),
          child: Text(
            text ?? l10n.orDivider,
            style: const TextStyle(
              fontSize: AppSizes.fontCaption,
              fontWeight: FontWeight.w500,
              letterSpacing: 1.0,
              color: AppColors.textHintLight,
            ),
          ),
        ),
        Expanded(child: Divider(color: dividerColor, thickness: 1)),
      ],
    );
  }
}
