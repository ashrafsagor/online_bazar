import 'package:flutter/material.dart';

import '../constants/app_sizes.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';

/// Reusable "Continue with Google" outlined button matching the Stitch design.
class GoogleSocialButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String? text;

  const GoogleSocialButton({
    super.key,
    this.onPressed,
    this.text,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: double.infinity,
      height: AppSizes.buttonHeight,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: isDark ? AppColors.surfaceDark : AppColors.white,
          foregroundColor: isDark
              ? AppColors.textPrimaryDark
              : AppColors.textLabelLight,
          side: BorderSide(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radius12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const _GoogleBrandIcon(),
            const SizedBox(width: AppSizes.p12),
            Text(
              text ?? l10n.continueWithGoogle,
              style: TextStyle(
                fontSize: AppSizes.fontSmall,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textLabelLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Multi-color Google "G" icon matching the SVG in the Stitch design.
class _GoogleBrandIcon extends StatelessWidget {
  const _GoogleBrandIcon();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(AppSizes.iconXS, AppSizes.iconXS),
      painter: _GoogleLogoPainter(),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = size.width * 0.22;
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    // Red top arc
    paint.color = AppColors.googleRed;
    canvas.drawArc(rect, -2.35, 1.65, false, paint);

    // Yellow left arc
    paint.color = AppColors.googleYellow;
    canvas.drawArc(rect, 2.35, 1.55, false, paint);

    // Green bottom arc
    paint.color = AppColors.googleGreen;
    canvas.drawArc(rect, 0.75, 1.60, false, paint);

    // Blue right arc + horizontal bar
    paint.color = AppColors.googleBlue;
    canvas.drawArc(rect, -0.15, 0.90, false, paint);

    final barPaint = Paint()
      ..color = AppColors.googleBlue
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.5,
        size.height * 0.41,
        size.width * 0.45,
        strokeWidth * 0.85,
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
