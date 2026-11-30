import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/theme/app_colors.dart';

/// Reusable card scaffold shared by Login, Sign Up and Forgot Password screens.
///
/// The card is vertically centered by default. Pass [alignTop] to anchor it
/// to the top of the screen (used by the Forgot Password design).
class AuthCardContainer extends StatelessWidget {
  final Widget child;
  final bool alignTop;

  const AuthCardContainer({
    super.key,
    required this.child,
    this.alignTop = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.backgroundDark
          : AppColors.backgroundLight,
      body: SafeArea(
        child: Align(
          alignment: alignTop ? Alignment.topCenter : Alignment.center,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              AppSizes.p16,
              alignTop ? AppSizes.p24 : AppSizes.p16,
              AppSizes.p16,
              AppSizes.p16,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.authCardMaxWidth,
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.p24,
                  vertical: AppSizes.p32,
                ),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.cardDark : AppColors.white,
                  borderRadius: BorderRadius.circular(AppSizes.radius24),
                  border: Border.all(
                    color: isDark ? AppColors.borderDark : AppColors.slate100,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.black.withAlpha(8),
                      blurRadius: AppSizes.p16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
