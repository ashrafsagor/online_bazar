import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../home/presentation/widgets/customer_bottom_nav_bar.dart';
import '../../data/models/account_profile_model.dart';
import '../cubit/account_cubit.dart';
import '../cubit/account_state.dart';
import '../widgets/account_edit_dialogs.dart';
import '../widgets/account_features_card.dart';
import '../widgets/account_hero_card.dart';
import '../widgets/account_orders_hub_card.dart';
import '../widgets/account_preferences_card.dart';
import '../widgets/switch_account_sheet.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    AppStrings.of(context);
    return BlocProvider(
      create: (_) => AccountCubit(),
      child: BlocConsumer<AccountCubit, AccountState>(
        listener: (context, state) {
          if (state.status == AccountStatus.signedOut) {
            context.go(AppRoutes.login);
            return;
          }
          if (state.feedbackMessage != null) {
            AppSnackBar.showSuccess(context, state.feedbackMessage!);
          }
        },
        builder: (context, state) {
          final cubit = context.read<AccountCubit>();
          final colors = context.colors;

          return Scaffold(
            backgroundColor: colors.background,
            body: SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.mobileShellMaxWidth,
                  ),
                  child: Column(
                    children: [
                      // Stitch Top Brand Header
                      _AccountAppBar(
                        cartCount: state.cartBadgeCount,
                        onNotificationsTap: () => cubit.showComingSoon(
                          AppStrings.notificationSettingsTitle,
                        ),
                        onCartTap: () async {
                          await context.push(AppRoutes.cart);
                          if (context.mounted) {
                            cubit.syncActivity();
                          }
                        },
                      ),

                      // Main Scrollable Profile & Settings Canvas
                      Expanded(
                        child: state.isLoading
                            ? const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primary,
                                ),
                              )
                            : RefreshIndicator(
                                color: AppColors.primary,
                                onRefresh: cubit.loadAccountData,
                                child: ListView(
                                  padding: const EdgeInsets.fromLTRB(
                                    AppSizes.p16,
                                    AppSizes.p12,
                                    AppSizes.p16,
                                    AppSizes.p24,
                                  ),
                                  children: [
                                    // 1. Emerald Hero Profile Card (+ Switch Account trigger)
                                    AccountHeroCard(
                                      profile: state.activeProfile,
                                      onSwitchAccountTap: () =>
                                          _openSwitchAccountSheet(
                                            context,
                                            cubit,
                                            state,
                                          ),
                                      onEditProfileTap: () =>
                                          _showEditProfileDialog(
                                            context,
                                            cubit,
                                            state.activeProfile,
                                          ),
                                    ),
                                    const SizedBox(height: AppSizes.p16),

                                    // 2. Quick Order & Activity Hub Card
                                    AccountOrdersHubCard(
                                      toPayCount: state.toPayCount,
                                      toShipCount: state.toShipCount,
                                      toReceiveCount: state.toReceiveCount,
                                      toReviewCount: state.toReviewCount,
                                      activeOrder: state.activeTrackableOrder,
                                      onHistoryTap: () async {
                                        await context.push(AppRoutes.orders);
                                        if (context.mounted) {
                                          cubit.syncActivity();
                                        }
                                      },
                                      onTrackActiveTap: () {
                                        final order =
                                            state.activeTrackableOrder;
                                        if (order != null) {
                                          context.push(
                                            AppRoutes.trackDelivery,
                                            extra: order,
                                          );
                                        }
                                      },
                                    ),
                                    const SizedBox(height: AppSizes.p16),

                                    // 3. App Preferences & Delivery Address Card
                                    AccountPreferencesCard(
                                      selectedLanguage: state.selectedLanguage,
                                      appearanceMode: state.appearanceMode,
                                      deliveryAddress:
                                          state.activeProfile.address,
                                      onLanguageChanged: cubit.selectLanguage,
                                      onAppearanceChanged:
                                          cubit.selectAppearance,
                                      onEditAddressTap: () =>
                                          _showEditAddressDialog(
                                            context,
                                            cubit,
                                            state.activeProfile,
                                          ),
                                    ),
                                    const SizedBox(height: AppSizes.p16),

                                    // 4. Account Features List
                                    AccountFeaturesCard(
                                      wishlistCount: state.wishlistCount,
                                      onWishlistTap: () async {
                                        await context.push(AppRoutes.favorites);
                                        if (context.mounted) {
                                          cubit.syncActivity();
                                        }
                                      },
                                      onNotificationSettingsTap: () =>
                                          cubit.showComingSoon(
                                            AppStrings
                                                .notificationSettingsTitle,
                                          ),
                                      onHelpSupportTap: () =>
                                          cubit.showComingSoon(
                                            AppStrings.helpSupportTitle,
                                          ),
                                    ),
                                    const SizedBox(height: AppSizes.p16),

                                    // 5. Log Out & Delete Account Buttons
                                      SizedBox(
                                        width: double.infinity,
                                        child: OutlinedButton.icon(
                                          onPressed: cubit.signOut,
                                          icon: Icon(
                                            Icons.logout_rounded,
                                            size: AppSizes.iconXS,
                                            color: colors.textSecondary,
                                          ),
                                          label: Text(
                                            AppStrings.logOutButton,
                                            style: TextStyle(
                                              fontSize: AppSizes.fontSmall,
                                              fontWeight: FontWeight.w700,
                                              color: colors.textLabel,
                                            ),
                                          ),
                                          style: OutlinedButton.styleFrom(
                                            backgroundColor: colors.surface,
                                            side: BorderSide(
                                              color: colors.border,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              vertical: AppSizes.p12,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(
                                                AppSizes.radius12,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    const SizedBox(height: AppSizes.p10),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        onPressed: () => cubit.showComingSoon(
                                          AppStrings.deleteAccountButton,
                                        ),
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          size: AppSizes.iconXS,
                                        ),
                                        label: Text(
                                          AppStrings.deleteAccountButton,
                                          style: const TextStyle(
                                            fontSize: AppSizes.fontSmall,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.rose600,
                                          foregroundColor: AppColors.white,
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: AppSizes.p12,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              AppSizes.radius12,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: AppSizes.p16),
                                    Text(
                                      AppStrings.accountCopyright,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: AppSizes.fontXXS,
                                        color: colors.textHint,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            bottomNavigationBar: CustomerBottomNavBar(
              currentIndex: 4,
              cartBadgeCount: state.cartBadgeCount,
              onTap: (index) async {
                if (index == 0) {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(AppRoutes.home);
                  }
                  return;
                }
                if (index == 1 || index == 2) {
                  await context.push(AppRoutes.cart);
                  if (context.mounted) cubit.syncActivity();
                  return;
                }
                if (index == 3) {
                  await context.push(AppRoutes.orders);
                  if (context.mounted) cubit.syncActivity();
                }
              },
            ),
          );
        },
      ),
    );
  }

  void _openSwitchAccountSheet(
    BuildContext context,
    AccountCubit cubit,
    AccountState state,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.colors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radius24),
        ),
      ),
      builder: (_) => SwitchAccountSheet(
        activeProfile: state.activeProfile,
        profiles: state.switchableProfiles,
        onSelectProfile: cubit.switchProfile,
        onAddAccountTap: cubit.signOut,
        onManageProfilesTap: () =>
            cubit.showComingSoon(AppStrings.manageProfilesAction),
        onSignOutAllTap: cubit.signOut,
      ),
    );
  }

  Future<void> _showEditProfileDialog(
    BuildContext context,
    AccountCubit cubit,
    AccountProfileModel current,
  ) {
    return showDialog<void>(
      context: context,
      builder: (_) => EditProfileDialog(
        initialFullName: current.fullName,
        initialPhone: current.phone,
        onSave: (fullName, phone) => cubit.updatePersonalInfo(
          fullName: fullName,
          phone: phone,
        ),
      ),
    );
  }

  Future<void> _showEditAddressDialog(
    BuildContext context,
    AccountCubit cubit,
    AccountProfileModel current,
  ) {
    return showDialog<void>(
      context: context,
      builder: (_) => EditDeliveryAddressDialog(
        initialAddress: current.address,
        onSave: cubit.updateDeliveryAddress,
      ),
    );
  }
}

class _AccountAppBar extends StatelessWidget {
  final int cartCount;
  final VoidCallback onNotificationsTap;
  final VoidCallback onCartTap;

  const _AccountAppBar({
    required this.cartCount,
    required this.onNotificationsTap,
    required this.onCartTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.p16,
        vertical: AppSizes.p10,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          bottom: BorderSide(color: colors.border),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: AppSizes.appBarLogoSize,
                height: AppSizes.appBarLogoSize,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppSizes.radius12),
                ),
                child: const Icon(
                  Icons.local_mall_rounded,
                  size: AppSizes.iconSmall,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(width: AppSizes.p10),
              Text(
                AppStrings.appName,
                style: TextStyle(
                  fontSize: AppSizes.fontSubtitle,
                  fontWeight: FontWeight.w800,
                  color: colors.brandTitle,
                ),
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                onPressed: onNotificationsTap,
                icon: Icon(
                  Icons.notifications_none_rounded,
                  color: colors.textBody,
                ),
              ),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    onPressed: onCartTap,
                    icon: Icon(
                      Icons.shopping_cart_outlined,
                      color: colors.textBody,
                    ),
                  ),
                  if (cartCount > 0)
                    Positioned(
                      top: AppSizes.p6,
                      right: AppSizes.p6,
                      child: IgnorePointer(
                        child: Container(
                          constraints: const BoxConstraints(
                            minWidth: AppSizes.notificationBadgeSize,
                            minHeight: AppSizes.notificationBadgeSize,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.p2,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colors.surface,
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            cartCount > 99 ? '99+' : cartCount.toString(),
                            style: const TextStyle(
                              fontSize: AppSizes.fontMicro,
                              fontWeight: FontWeight.w800,
                              color: AppColors.white,
                              height: 1.0,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
