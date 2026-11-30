import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../cubit/account_state.dart';

class AccountPreferencesCard extends StatelessWidget {
  final String selectedLanguage;
  final AppAppearanceMode appearanceMode;
  final String deliveryAddress;
  final ValueChanged<String> onLanguageChanged;
  final ValueChanged<AppAppearanceMode> onAppearanceChanged;
  final VoidCallback onEditAddressTap;

  const AccountPreferencesCard({
    super.key,
    required this.selectedLanguage,
    required this.appearanceMode,
    required this.deliveryAddress,
    required this.onLanguageChanged,
    required this.onAppearanceChanged,
    required this.onEditAddressTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppSizes.radius16),
        border: Border.all(color: colors.border),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: AppSizes.p8,
            offset: const Offset(0, AppSizes.p2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: AppSizes.p6,
                height: AppSizes.p16,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                ),
              ),
              const SizedBox(width: AppSizes.p8),
              Text(
                AppStrings.appPreferencesTitle,
                style: TextStyle(
                  fontSize: AppSizes.fontSmall,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.p12),

          // Language Selector
          Container(
            padding: const EdgeInsets.all(AppSizes.p12),
            decoration: BoxDecoration(
              color: colors.surfaceSubtle,
              borderRadius: BorderRadius.circular(AppSizes.radius12),
            ),
            child: Row(
              children: [
                Container(
                  width: AppSizes.qtyControlButtonSize,
                  height: AppSizes.qtyControlButtonSize,
                  decoration: BoxDecoration(
                    color: colors.primarySoftBorder,
                    borderRadius: BorderRadius.circular(AppSizes.radius8),
                  ),
                  child: Icon(
                    Icons.translate_rounded,
                    size: AppSizes.iconXS,
                    color: colors.primaryText,
                  ),
                ),
                const SizedBox(width: AppSizes.p10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.languageTitle,
                        style: TextStyle(
                          fontSize: AppSizes.fontCaption,
                          fontWeight: FontWeight.w700,
                          color: colors.textHeading,
                        ),
                      ),
                      Text(
                        selectedLanguage == AppConstants.langCodeBn
                            ? AppStrings.languageBangla
                            : AppStrings.languageEnglish,
                        style: TextStyle(
                          fontSize: AppSizes.fontXXS,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(AppSizes.p4),
                  decoration: BoxDecoration(
                    color: colors.border,
                    borderRadius: BorderRadius.circular(AppSizes.radius12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _LangPill(
                        label: AppStrings.languageEnglish,
                        isSelected:
                            selectedLanguage != AppConstants.langCodeBn,
                        onTap: () =>
                            onLanguageChanged(AppConstants.langCodeEn),
                      ),
                      _LangPill(
                        label: AppStrings.languageBangla,
                        isSelected:
                            selectedLanguage == AppConstants.langCodeBn,
                        onTap: () =>
                            onLanguageChanged(AppConstants.langCodeBn),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.p10),

          // Appearance Selector
          Container(
            padding: const EdgeInsets.all(AppSizes.p12),
            decoration: BoxDecoration(
              color: colors.surfaceSubtle,
              borderRadius: BorderRadius.circular(AppSizes.radius12),
            ),
            child: Row(
              children: [
                Container(
                  width: AppSizes.qtyControlButtonSize,
                  height: AppSizes.qtyControlButtonSize,
                  decoration: BoxDecoration(
                    color: colors.amberPillBg,
                    borderRadius: BorderRadius.circular(AppSizes.radius8),
                  ),
                  child: Icon(
                    appearanceMode == AppAppearanceMode.dark
                        ? Icons.dark_mode_outlined
                        : appearanceMode == AppAppearanceMode.system
                        ? Icons.devices_outlined
                        : Icons.light_mode_outlined,
                    size: AppSizes.iconXS,
                    color: colors.amberText,
                  ),
                ),
                const SizedBox(width: AppSizes.p10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.appearanceTitle,
                        style: TextStyle(
                          fontSize: AppSizes.fontCaption,
                          fontWeight: FontWeight.w700,
                          color: colors.textHeading,
                        ),
                      ),
                      Text(
                        appearanceMode.label,
                        style: TextStyle(
                          fontSize: AppSizes.fontXXS,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(AppSizes.p4),
                  decoration: BoxDecoration(
                    color: colors.border,
                    borderRadius: BorderRadius.circular(AppSizes.radius12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ThemeIconButton(
                        icon: Icons.wb_sunny_outlined,
                        isSelected: appearanceMode == AppAppearanceMode.light,
                        activeColor: AppColors.secondaryDark,
                        onTap: () =>
                            onAppearanceChanged(AppAppearanceMode.light),
                      ),
                      _ThemeIconButton(
                        icon: Icons.dark_mode_outlined,
                        isSelected: appearanceMode == AppAppearanceMode.dark,
                        activeColor: colors.visaText,
                        onTap: () =>
                            onAppearanceChanged(AppAppearanceMode.dark),
                      ),
                      _ThemeIconButton(
                        icon: Icons.devices_outlined,
                        isSelected: appearanceMode == AppAppearanceMode.system,
                        activeColor: colors.primary,
                        onTap: () =>
                            onAppearanceChanged(AppAppearanceMode.system),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.p10),

          // Delivery Address Tile
          Material(
            color: colors.surfaceSubtle,
            borderRadius: BorderRadius.circular(AppSizes.radius12),
            child: InkWell(
              onTap: onEditAddressTap,
              borderRadius: BorderRadius.circular(AppSizes.radius12),
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.p12),
                child: Row(
                  children: [
                    Container(
                      width: AppSizes.qtyControlButtonSize,
                      height: AppSizes.qtyControlButtonSize,
                      decoration: BoxDecoration(
                        color: colors.skyPillBg,
                        borderRadius: BorderRadius.circular(AppSizes.radius8),
                      ),
                      child: Icon(
                        Icons.location_on_outlined,
                        size: AppSizes.iconXS,
                        color: colors.skyText,
                      ),
                    ),
                    const SizedBox(width: AppSizes.p10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                AppStrings.deliveryAddressTitle,
                                style: TextStyle(
                                  fontSize: AppSizes.fontCaption,
                                  fontWeight: FontWeight.w700,
                                  color: colors.textHeading,
                                ),
                              ),
                              const SizedBox(width: AppSizes.p6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSizes.p6,
                                  vertical: AppSizes.p2,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.primarySoftBorder,
                                  borderRadius: BorderRadius.circular(
                                    AppSizes.radius4,
                                  ),
                                ),
                                child: Text(
                                  AppStrings.homeAddressTag,
                                  style: TextStyle(
                                    fontSize: AppSizes.fontMicro,
                                    fontWeight: FontWeight.w800,
                                    color: context.isDarkMode
                                        ? colors.primaryText
                                        : AppColors.emerald800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSizes.p2),
                          Text(
                            deliveryAddress,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppSizes.fontXXS,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: AppSizes.iconSmall,
                      color: colors.textHint,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LangPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LangPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.p10,
          vertical: AppSizes.p4,
        ),
        decoration: BoxDecoration(
          color: isSelected ? colors.card : AppColors.transparent,
          borderRadius: BorderRadius.circular(AppSizes.radius8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: AppSizes.fontXXS,
            fontWeight: FontWeight.w700,
            color: isSelected ? colors.primaryText : colors.textBody,
          ),
        ),
      ),
    );
  }
}

class _ThemeIconButton extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final Color activeColor;
  final VoidCallback onTap;

  const _ThemeIconButton({
    required this.icon,
    required this.isSelected,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.p8,
          vertical: AppSizes.p4,
        ),
        decoration: BoxDecoration(
          color: isSelected ? colors.card : AppColors.transparent,
          borderRadius: BorderRadius.circular(AppSizes.radius8),
        ),
        child: Icon(
          icon,
          size: AppSizes.iconXXS + AppSizes.p2,
          color: isSelected ? activeColor : colors.textSecondary,
        ),
      ),
    );
  }
}
