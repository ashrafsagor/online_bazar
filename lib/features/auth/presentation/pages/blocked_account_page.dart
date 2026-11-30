import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../data/repositories/auth_repository.dart';
import '../widgets/auth_card_container.dart';

class BlockedAccountPage extends StatelessWidget {
  final String? reason;

  const BlockedAccountPage({super.key, this.reason});

  @override
  Widget build(BuildContext context) {
    final effectiveReason = (reason != null && reason!.trim().isNotEmpty)
        ? reason!.trim()
        : (AuthRepository.lastBlockReason.isNotEmpty
              ? AuthRepository.lastBlockReason
              : 'Violation of Online Bazar Marketplace Terms & Policies.');

    return AuthCardContainer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.gpp_bad_rounded,
              size: 38,
              color: Colors.red.shade700,
            ),
          ),
          const SizedBox(height: AppSizes.p20),
          const Text(
            'Account Restricted',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: AppSizes.p8),
          const Text(
            'Your account has been suspended by Online Bazar Admin due to a marketplace policy violation.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppSizes.fontBody,
              color: AppColors.textSecondaryLight,
              height: 1.45,
            ),
          ),
          const SizedBox(height: AppSizes.p20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSizes.p16),
            decoration: BoxDecoration(
              color: Colors.red.shade50.withAlpha(140),
              borderRadius: BorderRadius.circular(AppSizes.radius12),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'REASON FOR BLOCK',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: Colors.red.shade800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  effectiveReason,
                  style: const TextStyle(
                    fontSize: AppSizes.fontBody,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.p16),
          const Text(
            'If you believe this was a mistake, please contact support@onlinebazar.bd for account review.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppSizes.fontCaption,
              color: AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: AppSizes.p24),
          CustomButton(
            text: 'Back to Login',
            onPressed: () {
              AuthRepository.lastBlockReason = '';
              context.go(AppRoutes.login);
            },
          ),
        ],
      ),
    );
  }
}
