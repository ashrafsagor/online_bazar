import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';

enum UserRole { customer, seller }

/// Segmented role selector (Customer / Seller) matching the Stitch Sign Up design.
class RoleToggle extends StatelessWidget {
  final UserRole selectedRole;
  final ValueChanged<UserRole> onRoleChanged;

  const RoleToggle({
    super.key,
    required this.selectedRole,
    required this.onRoleChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(AppSizes.p4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.slate100,
        borderRadius: BorderRadius.circular(AppSizes.radius12),
      ),
      child: Row(
        children: [
          _RoleTab(
            label: AppStrings.customerRole,
            isSelected: selectedRole == UserRole.customer,
            onTap: () => onRoleChanged(UserRole.customer),
          ),
          _RoleTab(
            label: AppStrings.sellerRole,
            isSelected: selectedRole == UserRole.seller,
            onTap: () => onRoleChanged(UserRole.seller),
          ),
        ],
      ),
    );
  }
}

class _RoleTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: AppSizes.p8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryDark : AppColors.transparent,
            borderRadius: BorderRadius.circular(AppSizes.radius8),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.black.withAlpha(15),
                      blurRadius: AppSizes.p4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: AppSizes.fontCaption,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected
                  ? AppColors.white
                  : (isDark ? AppColors.textSecondaryDark : AppColors.slate600),
            ),
          ),
        ),
      ),
    );
  }
}
