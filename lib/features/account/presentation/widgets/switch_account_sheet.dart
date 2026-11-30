import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../data/models/account_profile_model.dart';

class SwitchAccountSheet extends StatelessWidget {
  final AccountProfileModel activeProfile;
  final List<AccountProfileModel> profiles;
  final ValueChanged<AccountProfileModel> onSelectProfile;
  final VoidCallback onAddAccountTap;
  final VoidCallback onManageProfilesTap;
  final VoidCallback onSignOutAllTap;

  const SwitchAccountSheet({
    super.key,
    required this.activeProfile,
    required this.profiles,
    required this.onSelectProfile,
    required this.onAddAccountTap,
    required this.onManageProfilesTap,
    required this.onSignOutAllTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.p20,
          AppSizes.p12,
          AppSizes.p20,
          AppSizes.p16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag Handle Pill
            Center(
              child: Container(
                width: AppSizes.p48,
                height: AppSizes.p4,
                decoration: BoxDecoration(
                  color: colors.border,
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                ),
              ),
            ),
            const SizedBox(height: AppSizes.p14),

            // Modal Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.switchAccountTitle,
                      style: TextStyle(
                        fontSize: AppSizes.fontSubtitle,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSizes.p2),
                    Text(
                      AppStrings.switchAccountSubtitle,
                      style: TextStyle(
                        fontSize: AppSizes.fontCaption,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(
                    Icons.close_rounded,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.p12),

            // Profile Rows
            ...profiles.map((profile) {
              final isCurrent = profile.id == activeProfile.id;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSizes.p8),
                child: Material(
                  color: isCurrent
                      ? colors.primarySoftBg
                      : AppColors.transparent,
                  borderRadius: BorderRadius.circular(AppSizes.radius12),
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                      if (!isCurrent) {
                        onSelectProfile(profile);
                      }
                    },
                    borderRadius: BorderRadius.circular(AppSizes.radius12),
                    child: Container(
                      padding: const EdgeInsets.all(AppSizes.p12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppSizes.radius12),
                        border: Border.all(
                          color: isCurrent
                              ? colors.primary.withValues(alpha: 0.35)
                              : colors.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: AppSizes.backButtonSize,
                            height: AppSizes.backButtonSize,
                            decoration: BoxDecoration(
                              color: isCurrent
                                  ? AppColors.primaryDark
                                  : colors.primarySoftBorder,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              profile.initials,
                              style: TextStyle(
                                fontSize: AppSizes.fontSmall,
                                fontWeight: FontWeight.w800,
                                color: isCurrent
                                    ? AppColors.white
                                    : colors.primaryText,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSizes.p12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile.fullName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: AppSizes.fontSmall,
                                    fontWeight: FontWeight.w700,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                Text(
                                  profile.email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: AppSizes.fontCaption,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isCurrent)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: AppSizes.iconXS,
                                  color: colors.primary,
                                ),
                                const SizedBox(width: AppSizes.p4),
                                Text(
                                  AppStrings.activeBadgeLabel,
                                  style: TextStyle(
                                    fontSize: AppSizes.fontCaption,
                                    fontWeight: FontWeight.w700,
                                    color: colors.primary,
                                  ),
                                ),
                              ],
                            )
                          else
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  AppStrings.switchActionLabel,
                                  style: TextStyle(
                                    fontSize: AppSizes.fontCaption,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textSecondary,
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: AppSizes.iconSmall,
                                  color: colors.textSecondary,
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: AppSizes.p4),

            // Add another account button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  onAddAccountTap();
                },
                icon: const Icon(Icons.add_rounded, size: AppSizes.iconXS),
                label: Text(
                  AppStrings.addAnotherAccountButton,
                  style: const TextStyle(
                    fontSize: AppSizes.fontSmall,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.textBody,
                  side: BorderSide(color: colors.border),
                  padding: const EdgeInsets.symmetric(vertical: AppSizes.p10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radius12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSizes.p8),

            // Footer Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    onManageProfilesTap();
                  },
                  child: Text(
                    AppStrings.manageProfilesAction,
                    style: TextStyle(
                      fontSize: AppSizes.fontCaption,
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    onSignOutAllTap();
                  },
                  child: Text(
                    AppStrings.signOutAllAction,
                    style: const TextStyle(
                      fontSize: AppSizes.fontCaption,
                      fontWeight: FontWeight.w700,
                      color: AppColors.rose600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
