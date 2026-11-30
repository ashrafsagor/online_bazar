import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/account_profile_model.dart';

class AccountHeroCard extends StatelessWidget {
  final AccountProfileModel profile;
  final VoidCallback onSwitchAccountTap;
  final VoidCallback onEditProfileTap;

  const AccountHeroCard({
    super.key,
    required this.profile,
    required this.onSwitchAccountTap,
    required this.onEditProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.p20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.emerald800,
            AppColors.primaryDark,
            AppColors.successDark,
          ],
        ),
        borderRadius: BorderRadius.circular(AppSizes.radius16),
        boxShadow: [
          BoxShadow(
            color: AppColors.successDark.withValues(alpha: 0.22),
            blurRadius: AppSizes.p16,
            offset: const Offset(0, AppSizes.p6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar + Camera badge
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: AppSizes.authLogoBoxSize,
                height: AppSizes.authLogoBoxSize,
                decoration: BoxDecoration(
                  color: AppColors.primarySoftBorder,
                  borderRadius: BorderRadius.circular(AppSizes.radius16),
                  border: Border.all(
                    color: AppColors.white.withValues(alpha: 0.25),
                    width: 2.5,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  profile.initials,
                  style: const TextStyle(
                    fontSize: AppSizes.fontSubtitle,
                    fontWeight: FontWeight.w800,
                    color: AppColors.emerald800,
                  ),
                ),
              ),
              Positioned(
                bottom: -AppSizes.p4,
                right: -AppSizes.p4,
                child: Container(
                  width: AppSizes.p24,
                  height: AppSizes.p24,
                  decoration: const BoxDecoration(
                    color: AppColors.secondary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.camera_alt_rounded,
                    size: AppSizes.fontCaption,
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: AppSizes.p14),

          // Name + Verified Badge + Phone & Email
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: onSwitchAccountTap,
                  borderRadius: BorderRadius.circular(AppSizes.radius8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSizes.p2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            profile.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: AppSizes.fontSubtitle,
                              fontWeight: FontWeight.w800,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSizes.p4),
                        const Icon(
                          Icons.unfold_more_rounded,
                          size: AppSizes.iconXS,
                          color: AppColors.white70,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.p4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.p8,
                    vertical: AppSizes.p2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryAccent.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.verified_rounded,
                        size: AppSizes.fontCaption,
                        color: AppColors.amber400,
                      ),
                      const SizedBox(width: AppSizes.p4),
                      Text(
                        AppStrings.verifiedCustomerBadge,
                        style: const TextStyle(
                          fontSize: AppSizes.fontMicro,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primarySoftBorder,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.p6),
                Text(
                  profile.phone,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: AppSizes.fontCaption,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primarySoftBorder,
                  ),
                ),
                Text(
                  profile.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: AppSizes.fontXXS,
                    color: AppColors.white70,
                  ),
                ),
              ],
            ),
          ),

          // Edit Profile Icon Button
          Material(
            color: AppColors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(AppSizes.radius12),
            child: InkWell(
              onTap: onEditProfileTap,
              borderRadius: BorderRadius.circular(AppSizes.radius12),
              child: const SizedBox(
                width: AppSizes.qtyControlButtonSize,
                height: AppSizes.qtyControlButtonSize,
                child: Icon(
                  Icons.edit_outlined,
                  size: AppSizes.iconXS,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
