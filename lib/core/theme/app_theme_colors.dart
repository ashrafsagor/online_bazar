import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Semantic color tokens for Light and Dark themes across all screens.
@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  final Color background;
  final Color surface;
  final Color card;
  final Color surfaceSubtle;
  final Color surfaceMuted;
  final Color border;

  final Color textPrimary;
  final Color textHeading;
  final Color textLabel;
  final Color textBody;
  final Color textSecondary;
  final Color textHint;

  final Color primary;
  final Color primaryText;
  final Color brandTitle;
  final Color primarySoftBg;
  final Color primarySoftBorder;

  final Color skySoftBg;
  final Color skyPillBg;
  final Color skyText;

  final Color amberSoftBg;
  final Color amberPillBg;
  final Color amberText;

  final Color roseSoftBg;
  final Color purpleSoftBg;
  final Color purpleText;
  final Color visaSoftBg;
  final Color visaText;

  final Color shadow;

  const AppThemeColors({
    required this.background,
    required this.surface,
    required this.card,
    required this.surfaceSubtle,
    required this.surfaceMuted,
    required this.border,
    required this.textPrimary,
    required this.textHeading,
    required this.textLabel,
    required this.textBody,
    required this.textSecondary,
    required this.textHint,
    required this.primary,
    required this.primaryText,
    required this.brandTitle,
    required this.primarySoftBg,
    required this.primarySoftBorder,
    required this.skySoftBg,
    required this.skyPillBg,
    required this.skyText,
    required this.amberSoftBg,
    required this.amberPillBg,
    required this.amberText,
    required this.roseSoftBg,
    required this.purpleSoftBg,
    required this.purpleText,
    required this.visaSoftBg,
    required this.visaText,
    required this.shadow,
  });

  static const AppThemeColors light = AppThemeColors(
    background: AppColors.backgroundLight,
    surface: AppColors.surfaceLight,
    card: AppColors.cardLight,
    surfaceSubtle: AppColors.slate50,
    surfaceMuted: AppColors.slate100,
    border: AppColors.borderLight,
    textPrimary: AppColors.textPrimaryLight,
    textHeading: AppColors.slate800,
    textLabel: AppColors.textLabelLight,
    textBody: AppColors.slate600,
    textSecondary: AppColors.textSecondaryLight,
    textHint: AppColors.textHintLight,
    primary: AppColors.primary,
    primaryText: AppColors.primaryDark,
    brandTitle: AppColors.emerald800,
    primarySoftBg: AppColors.primarySoftBg,
    primarySoftBorder: AppColors.primarySoftBorder,
    skySoftBg: AppColors.vendorSky50,
    skyPillBg: AppColors.vendorSky100,
    skyText: AppColors.vendorSky700,
    amberSoftBg: AppColors.amber50,
    amberPillBg: AppColors.nagadBg,
    amberText: AppColors.amber700,
    roseSoftBg: AppColors.rose50,
    purpleSoftBg: AppColors.purple50,
    purpleText: AppColors.purple600,
    visaSoftBg: AppColors.visaBg,
    visaText: AppColors.visaText,
    shadow: Color(0x0A000000),
  );

  static const AppThemeColors dark = AppThemeColors(
    background: AppColors.backgroundDark,
    surface: AppColors.surfaceDark,
    card: AppColors.cardDark,
    surfaceSubtle: Color(0xFF141D2F),
    surfaceMuted: Color(0xFF27354D),
    border: AppColors.borderDark,
    textPrimary: AppColors.textPrimaryDark,
    textHeading: Color(0xFFF1F5F9),
    textLabel: Color(0xFFCBD5E1),
    textBody: Color(0xFFCBD5E1),
    textSecondary: AppColors.textSecondaryDark,
    textHint: Color(0xFF64748B),
    primary: AppColors.primaryAccent,
    primaryText: Color(0xFF34D399),
    brandTitle: Color(0xFF34D399),
    primarySoftBg: Color(0xFF0D332B),
    primarySoftBorder: Color(0xFF115E59),
    skySoftBg: Color(0xFF0C2A42),
    skyPillBg: Color(0xFF123B5C),
    skyText: Color(0xFF38BDF8),
    amberSoftBg: Color(0xFF332207),
    amberPillBg: Color(0xFF42280B),
    amberText: Color(0xFFFBBF24),
    roseSoftBg: Color(0xFF3B121D),
    purpleSoftBg: Color(0xFF2A154B),
    purpleText: Color(0xFFC084FC),
    visaSoftBg: Color(0xFF172554),
    visaText: Color(0xFF60A5FA),
    shadow: Color(0x4D000000),
  );

  static AppThemeColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<AppThemeColors>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  AppThemeColors copyWith({
    Color? background,
    Color? surface,
    Color? card,
    Color? surfaceSubtle,
    Color? surfaceMuted,
    Color? border,
    Color? textPrimary,
    Color? textHeading,
    Color? textLabel,
    Color? textBody,
    Color? textSecondary,
    Color? textHint,
    Color? primary,
    Color? primaryText,
    Color? brandTitle,
    Color? primarySoftBg,
    Color? primarySoftBorder,
    Color? skySoftBg,
    Color? skyPillBg,
    Color? skyText,
    Color? amberSoftBg,
    Color? amberPillBg,
    Color? amberText,
    Color? roseSoftBg,
    Color? purpleSoftBg,
    Color? purpleText,
    Color? visaSoftBg,
    Color? visaText,
    Color? shadow,
  }) {
    return AppThemeColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      card: card ?? this.card,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textHeading: textHeading ?? this.textHeading,
      textLabel: textLabel ?? this.textLabel,
      textBody: textBody ?? this.textBody,
      textSecondary: textSecondary ?? this.textSecondary,
      textHint: textHint ?? this.textHint,
      primary: primary ?? this.primary,
      primaryText: primaryText ?? this.primaryText,
      brandTitle: brandTitle ?? this.brandTitle,
      primarySoftBg: primarySoftBg ?? this.primarySoftBg,
      primarySoftBorder: primarySoftBorder ?? this.primarySoftBorder,
      skySoftBg: skySoftBg ?? this.skySoftBg,
      skyPillBg: skyPillBg ?? this.skyPillBg,
      skyText: skyText ?? this.skyText,
      amberSoftBg: amberSoftBg ?? this.amberSoftBg,
      amberPillBg: amberPillBg ?? this.amberPillBg,
      amberText: amberText ?? this.amberText,
      roseSoftBg: roseSoftBg ?? this.roseSoftBg,
      purpleSoftBg: purpleSoftBg ?? this.purpleSoftBg,
      purpleText: purpleText ?? this.purpleText,
      visaSoftBg: visaSoftBg ?? this.visaSoftBg,
      visaText: visaText ?? this.visaText,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppThemeColors lerp(covariant ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) return this;
    return AppThemeColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      card: Color.lerp(card, other.card, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textHeading: Color.lerp(textHeading, other.textHeading, t)!,
      textLabel: Color.lerp(textLabel, other.textLabel, t)!,
      textBody: Color.lerp(textBody, other.textBody, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textHint: Color.lerp(textHint, other.textHint, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryText: Color.lerp(primaryText, other.primaryText, t)!,
      brandTitle: Color.lerp(brandTitle, other.brandTitle, t)!,
      primarySoftBg: Color.lerp(primarySoftBg, other.primarySoftBg, t)!,
      primarySoftBorder: Color.lerp(primarySoftBorder, other.primarySoftBorder, t)!,
      skySoftBg: Color.lerp(skySoftBg, other.skySoftBg, t)!,
      skyPillBg: Color.lerp(skyPillBg, other.skyPillBg, t)!,
      skyText: Color.lerp(skyText, other.skyText, t)!,
      amberSoftBg: Color.lerp(amberSoftBg, other.amberSoftBg, t)!,
      amberPillBg: Color.lerp(amberPillBg, other.amberPillBg, t)!,
      amberText: Color.lerp(amberText, other.amberText, t)!,
      roseSoftBg: Color.lerp(roseSoftBg, other.roseSoftBg, t)!,
      purpleSoftBg: Color.lerp(purpleSoftBg, other.purpleSoftBg, t)!,
      purpleText: Color.lerp(purpleText, other.purpleText, t)!,
      visaSoftBg: Color.lerp(visaSoftBg, other.visaSoftBg, t)!,
      visaText: Color.lerp(visaText, other.visaText, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

extension AppThemeColorsContext on BuildContext {
  AppThemeColors get colors => AppThemeColors.of(this);
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}
