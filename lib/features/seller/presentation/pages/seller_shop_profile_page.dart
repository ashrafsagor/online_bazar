import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../account/presentation/cubit/account_state.dart';
import '../../data/models/seller_models.dart';
import '../../data/repositories/seller_repository.dart';
import '../cubit/seller_portal_cubit.dart';
import '../cubit/seller_portal_state.dart';
import '../widgets/seller_bottom_nav_bar.dart';
import '../widgets/seller_image_picker_sheet.dart';
import '../widgets/seller_nav_helper.dart';
import '../widgets/seller_shop_dialogs.dart';

class SellerShopProfilePage extends StatelessWidget {
  const SellerShopProfilePage({super.key});

  Future<void> _pickShopMedia(
    BuildContext context,
    SellerPortalCubit cubit,
    SellerShopModel shop, {
    required bool isBanner,
  }) async {
    final picked = await showSellerImagePickerSheet(
      context,
      title: isBanner
          ? AppStrings.storeCoverBannerLabel
          : AppStrings.shopLogoAvatarLabel,
      maxBytes: isBanner ? 5 * 1024 * 1024 : 3 * 1024 * 1024,
      currentUrl: isBanner ? shop.bannerUrl : shop.logoUrl,
      hasCurrentImage: isBanner
          ? (SellerRepository.sessionBannerBytes != null ||
                shop.bannerUrl.isNotEmpty)
          : (SellerRepository.sessionLogoBytes != null ||
                shop.logoUrl.isNotEmpty),
      maxWidth: isBanner ? 1600 : 800,
    );
    if (picked == null || !context.mounted) return;

    if (picked.removed) {
      if (isBanner) {
        SellerRepository.sessionBannerBytes = null;
        await cubit.updateShopInfo(shop.copyWith(bannerUrl: ''));
      } else {
        SellerRepository.sessionLogoBytes = null;
        await cubit.updateShopInfo(shop.copyWith(logoUrl: ''));
      }
      return;
    }

    if (picked.externalUrl != null) {
      if (isBanner) {
        SellerRepository.sessionBannerBytes = null;
        await cubit.updateShopInfo(
          shop.copyWith(bannerUrl: picked.externalUrl!),
        );
      } else {
        SellerRepository.sessionLogoBytes = null;
        await cubit.updateShopInfo(shop.copyWith(logoUrl: picked.externalUrl!));
      }
      return;
    }

    final bytes = picked.bytes;
    if (bytes == null) return;

    final result = await cubit.uploadShopMedia(
      bytes: bytes,
      fileName: picked.fileName ?? (isBanner ? 'banner.jpg' : 'logo.jpg'),
      isBanner: isBanner,
    );
    if (!context.mounted) return;

    if (result.hasError) {
      AppSnackBar.showError(context, result.errorMessage!);
    }

    await cubit.updateShopInfo(
      isBanner
          ? shop.copyWith(
              bannerUrl: result.hasUrl ? result.publicUrl! : shop.bannerUrl,
            )
          : shop.copyWith(
              logoUrl: result.hasUrl ? result.publicUrl! : shop.logoUrl,
            ),
    );
  }

  Future<void> _showEditShopDialog(
    BuildContext context,
    SellerPortalCubit cubit,
    SellerShopModel shop,
  ) {
    return showDialog<void>(
      context: context,
      builder: (_) => EditSellerShopInfoDialog(
        initialName: shop.name,
        initialTagline: shop.tagline,
        initialPhone: shop.phone,
        onSave: (name, tagline, phone) => cubit.updateShopInfo(
          shop.copyWith(
            name: name,
            tagline: tagline,
            phone: phone,
          ),
        ),
      ),
    );
  }

  Future<void> _showPickupAddressDialog(
    BuildContext context,
    SellerPortalCubit cubit,
    SellerShopModel shop,
  ) {
    return showDialog<void>(
      context: context,
      builder: (_) => EditSellerPickupAddressDialog(
        initialAddress: shop.address,
        onSave: (val) => cubit.updateShopInfo(shop.copyWith(address: val)),
      ),
    );
  }

  Future<void> _showBusinessHoursDialog(
    BuildContext context,
    SellerPortalCubit cubit,
    SellerShopModel shop,
  ) {
    return showDialog<void>(
      context: context,
      builder: (_) => EditBusinessHoursDialog(
        initialHours: shop.businessHours,
        onSave: (val) =>
            cubit.updateShopInfo(shop.copyWith(businessHours: val)),
      ),
    );
  }

  Future<void> _showPayoutAccountDialog(
    BuildContext context,
    SellerPortalCubit cubit,
    SellerShopModel shop,
  ) {
    return showDialog<void>(
      context: context,
      builder: (_) => EditPayoutAccountDialog(
        initialPayoutAccount: shop.payoutAccount,
        onSave: (val) =>
            cubit.updateShopInfo(shop.copyWith(payoutAccount: val)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    AppStrings.of(context);
    final colors = context.colors;

    return BlocProvider(
      create: (_) => SellerPortalCubit(),
      child: BlocConsumer<SellerPortalCubit, SellerPortalState>(
        listenWhen: (previous, current) =>
            previous.feedbackMessage != current.feedbackMessage &&
            current.feedbackMessage != null,
        listener: (context, state) {
          if (state.feedbackMessage != null) {
            AppSnackBar.showSuccess(context, state.feedbackMessage!);
          }
        },
        builder: (context, state) {
          final cubit = context.read<SellerPortalCubit>();
          final shop = state.shop;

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
                      // Sticky Top Bar
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.p16,
                          vertical: AppSizes.p12,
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
                            Expanded(
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.storefront_outlined,
                                    size: AppSizes.iconSmall,
                                    color: colors.primary,
                                  ),
                                  const SizedBox(width: AppSizes.p8),
                                  Flexible(
                                    child: Text(
                                      AppStrings.shopProfileSettingsTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: AppSizes.fontBody,
                                        fontWeight: FontWeight.w800,
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSizes.p10,
                                vertical: AppSizes.p4,
                              ),
                              decoration: BoxDecoration(
                                color: colors.primarySoftBg,
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radiusFull,
                                ),
                                border: Border.all(
                                  color: colors.primarySoftBorder,
                                ),
                              ),
                              child: Text(
                                AppStrings.verifiedStoreBadge,
                                style: TextStyle(
                                  fontSize: AppSizes.fontMicro,
                                  fontWeight: FontWeight.w700,
                                  color: colors.primaryText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Main Scrollable Profile Content
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.all(AppSizes.p16),
                          children: [
                            // Emerald Shop Identity Hero Card (+ Cover Banner & Logo Upload)
                            Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppColors.primary,
                                    AppColors.primaryDark,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radius16,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Store Cover Banner Strip (Tap to Upload from Camera/Gallery)
                                  InkWell(
                                    key: const Key('settings_banner_picker'),
                                    onTap: () => _pickShopMedia(
                                      context,
                                      cubit,
                                      shop,
                                      isBanner: true,
                                    ),
                                    child: SizedBox(
                                      height: 104,
                                      width: double.infinity,
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          if (SellerRepository
                                                  .sessionBannerBytes !=
                                              null)
                                            Image.memory(
                                              SellerRepository
                                                  .sessionBannerBytes!,
                                              fit: BoxFit.cover,
                                            )
                                          else if (shop.bannerUrl.isNotEmpty)
                                            Image.network(
                                              shop.bannerUrl,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, _, _) =>
                                                  Container(
                                                    color: Colors.black
                                                        .withValues(
                                                          alpha: 0.14,
                                                        ),
                                                  ),
                                            )
                                          else
                                            Container(
                                              color: Colors.black.withValues(
                                                alpha: 0.14,
                                              ),
                                            ),
                                          Positioned(
                                            top: AppSizes.p10,
                                            right: AppSizes.p10,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: AppSizes.p10,
                                                    vertical: AppSizes.p6,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Colors.black.withValues(
                                                  alpha: 0.55,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      AppSizes.radiusFull,
                                                    ),
                                              ),
                                              child: const Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    Icons.camera_alt_outlined,
                                                    size: 13,
                                                    color: AppColors.white,
                                                  ),
                                                  SizedBox(width: 4),
                                                  Text(
                                                    'Cover Banner',
                                                    style: TextStyle(
                                                      fontSize:
                                                          AppSizes.fontMicro,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: AppColors.white,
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
                                  Padding(
                                    padding: const EdgeInsets.all(AppSizes.p16),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        InkWell(
                                          key: const Key('settings_logo_picker'),
                                          onTap: () => _pickShopMedia(
                                            context,
                                            cubit,
                                            shop,
                                            isBanner: false,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            AppSizes.radiusFull,
                                          ),
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Container(
                                          width: AppSizes.authLogoBoxSize,
                                          height: AppSizes.authLogoBoxSize,
                                          decoration: BoxDecoration(
                                            color: AppColors.white,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: AppColors.white.withValues(
                                                alpha: 0.4,
                                              ),
                                              width: 2,
                                            ),
                                          ),
                                          clipBehavior: Clip.antiAlias,
                                          alignment: Alignment.center,
                                          child:
                                              SellerRepository
                                                      .sessionLogoBytes !=
                                                  null
                                              ? Image.memory(
                                                  SellerRepository
                                                      .sessionLogoBytes!,
                                                  width:
                                                      AppSizes.authLogoBoxSize,
                                                  height:
                                                      AppSizes.authLogoBoxSize,
                                                  fit: BoxFit.cover,
                                                )
                                              : (shop.logoUrl.isNotEmpty
                                                    ? Image.network(
                                                        shop.logoUrl,
                                                        width: AppSizes
                                                            .authLogoBoxSize,
                                                        height: AppSizes
                                                            .authLogoBoxSize,
                                                        fit: BoxFit.cover,
                                                        errorBuilder:
                                                            (_, _, _) => Text(
                                                              shop.initials,
                                                              style: const TextStyle(
                                                                fontSize:
                                                                    AppSizes
                                                                        .fontTitle -
                                                                    2,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w800,
                                                                color: AppColors
                                                                    .primaryDark,
                                                              ),
                                                            ),
                                                      )
                                                    : Text(
                                                        shop.initials,
                                                        style: const TextStyle(
                                                          fontSize:
                                                              AppSizes
                                                                  .fontTitle -
                                                              2,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                          color: AppColors
                                                              .primaryDark,
                                                        ),
                                                      )),
                                        ),
                                        Positioned(
                                          right: -2,
                                          bottom: -2,
                                          child: Container(
                                            width: 22,
                                            height: 22,
                                            decoration: BoxDecoration(
                                              color: AppColors.primaryDark,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: AppColors.white,
                                                width: 1.5,
                                              ),
                                            ),
                                            child: const Icon(
                                              Icons.camera_alt_rounded,
                                              size: 12,
                                              color: AppColors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppSizes.p12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                shop.name,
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
                                              Icons.verified_rounded,
                                              size: AppSizes.p16,
                                              color: AppColors.white,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: AppSizes.p4),
                                        Text(
                                          shop.tagline,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: AppSizes.fontCaption,
                                            color: AppColors.white.withValues(
                                              alpha: 0.88,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: AppSizes.p8),
                                        Text(
                                          shop.reviewCount > 0
                                              ? '★ ${shop.rating.toStringAsFixed(1)} (${shop.reviewCount}) • ${shop.vendorCode}'
                                              : 'No ratings yet • ${shop.vendorCode}',
                                          style: TextStyle(
                                            fontSize: AppSizes.fontXXS,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.white.withValues(
                                              alpha: 0.92,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Material(
                                    color: AppColors.white.withValues(
                                      alpha: 0.2,
                                    ),
                                    shape: const CircleBorder(),
                                    child: InkWell(
                                      onTap: () => _showEditShopDialog(
                                        context,
                                        cubit,
                                        shop,
                                      ),
                                      customBorder: const CircleBorder(),
                                      child: const SizedBox(
                                        width: AppSizes.iconActionButtonSize,
                                        height: AppSizes.iconActionButtonSize,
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
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSizes.p16),

                            // Store Operations & Payouts Card
                            Container(
                              padding: const EdgeInsets.all(AppSizes.p16),
                              decoration: BoxDecoration(
                                color: colors.card,
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radius16,
                                ),
                                border: Border.all(color: colors.border),
                              ),
                              child: Material(
                                type: MaterialType.transparency,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                  Text(
                                    AppStrings.storeOperationsTitle,
                                    style: TextStyle(
                                      fontSize: AppSizes.fontXXS,
                                      fontWeight: FontWeight.w800,
                                      color: colors.textSecondary,
                                      letterSpacing: 0.7,
                                    ),
                                  ),
                                  const SizedBox(height: AppSizes.p8),
                                  SwitchListTile.adaptive(
                                    contentPadding: EdgeInsets.zero,
                                    value: shop.isOpen,
                                    onChanged: cubit.toggleStoreOpen,
                                    activeThumbColor: AppColors.white,
                                    activeTrackColor: AppColors.primary,
                                    secondary: _SoftIconBox(
                                      icon: Icons.storefront_outlined,
                                      bg: colors.primarySoftBg,
                                      fg: colors.primary,
                                    ),
                                    title: Text(
                                      AppStrings.storeAvailabilityTitle,
                                      style: TextStyle(
                                        fontSize: AppSizes.fontCaption,
                                        fontWeight: FontWeight.w700,
                                        color: colors.textHeading,
                                      ),
                                    ),
                                    subtitle: Text(
                                      shop.isOpen
                                          ? AppStrings.acceptingOrdersSubtitle
                                          : AppStrings.vacationModeSubtitle,
                                      style: TextStyle(
                                        fontSize: AppSizes.fontXXS,
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  Divider(color: colors.surfaceMuted),
                                  _OperationTile(
                                    icon: Icons.location_on_outlined,
                                    iconBg: colors.skySoftBg,
                                    iconFg: colors.skyText,
                                    title: AppStrings.pickupAddressLabel,
                                    subtitle: shop.address,
                                    onTap: () => _showPickupAddressDialog(
                                      context,
                                      cubit,
                                      shop,
                                    ),
                                  ),
                                  Divider(color: colors.surfaceMuted),
                                  _OperationTile(
                                    icon: Icons.schedule_rounded,
                                    iconBg: colors.amberSoftBg,
                                    iconFg: colors.amberText,
                                    title: AppStrings.businessHoursTitle,
                                    subtitle: shop.businessHours,
                                    onTap: () => _showBusinessHoursDialog(
                                      context,
                                      cubit,
                                      shop,
                                    ),
                                  ),
                                  Divider(color: colors.surfaceMuted),
                                  _OperationTile(
                                    icon: Icons.account_balance_wallet_outlined,
                                    iconBg: colors.primarySoftBg,
                                    iconFg: colors.primaryText,
                                    title: AppStrings.payoutAccountTitle,
                                    subtitle: shop.payoutAccount,
                                    trailingLabel: AppStrings.manageLabel,
                                    onTap: () => _showPayoutAccountDialog(
                                      context,
                                      cubit,
                                      shop,
                                    ),
                                  ),
                                ],
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSizes.p16),

                            // App Preferences Card (Language & Light/Dark/System Theme)
                            Container(
                              padding: const EdgeInsets.all(AppSizes.p16),
                              decoration: BoxDecoration(
                                color: colors.card,
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radius16,
                                ),
                                border: Border.all(color: colors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppStrings.appPreferencesTitle,
                                    style: TextStyle(
                                      fontSize: AppSizes.fontSmall,
                                      fontWeight: FontWeight.w800,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: AppSizes.p12),
                                  // Language Toggle
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSizes.p12,
                                      vertical: AppSizes.p10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.surfaceSubtle,
                                      borderRadius: BorderRadius.circular(
                                        AppSizes.radius12,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Row(
                                            children: [
                                              _SoftIconBox(
                                                icon: Icons.language_rounded,
                                                bg: colors.primarySoftBg,
                                                fg: colors.primaryText,
                                              ),
                                              const SizedBox(width: AppSizes.p10),
                                              Flexible(
                                                child: Text(
                                                  AppStrings.languageTitle,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize:
                                                        AppSizes.fontCaption,
                                                    fontWeight: FontWeight.w700,
                                                    color: colors.textHeading,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.all(
                                            AppSizes.p2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: colors.card,
                                            borderRadius: BorderRadius.circular(
                                              AppSizes.radiusFull,
                                            ),
                                            border: Border.all(
                                              color: colors.border,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              _LangButton(
                                                label: AppStrings.languageEnglish,
                                                selected:
                                                    state.selectedLanguage ==
                                                    AppConstants.langCodeEn,
                                                onTap: () =>
                                                    cubit.selectLanguage(
                                                      AppConstants.langCodeEn,
                                                    ),
                                              ),
                                              _LangButton(
                                                label: AppStrings.languageBangla,
                                                selected:
                                                    state.selectedLanguage ==
                                                    AppConstants.langCodeBn,
                                                onTap: () =>
                                                    cubit.selectLanguage(
                                                      AppConstants.langCodeBn,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: AppSizes.p10),
                                  // Appearance Toggle (Light / Dark / System)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSizes.p12,
                                      vertical: AppSizes.p10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.surfaceSubtle,
                                      borderRadius: BorderRadius.circular(
                                        AppSizes.radius12,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Row(
                                            children: [
                                              _SoftIconBox(
                                                icon: Icons.palette_outlined,
                                                bg: colors.amberSoftBg,
                                                fg: colors.amberText,
                                              ),
                                              const SizedBox(width: AppSizes.p10),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      AppStrings.appearanceTitle,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize: AppSizes
                                                            .fontCaption,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color:
                                                            colors.textHeading,
                                                      ),
                                                    ),
                                                    Text(
                                                      state.appearanceSubtitle,
                                                      style: TextStyle(
                                                        fontSize:
                                                            AppSizes.fontXXS,
                                                        color: colors
                                                            .textSecondary,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.all(
                                            AppSizes.p2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: colors.card,
                                            borderRadius: BorderRadius.circular(
                                              AppSizes.radiusFull,
                                            ),
                                            border: Border.all(
                                              color: colors.border,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              _ThemeChip(
                                                icon: Icons.wb_sunny_outlined,
                                                selected:
                                                    state.appearanceMode ==
                                                    AppAppearanceMode.light,
                                                activeColor:
                                                    AppColors.secondaryDark,
                                                onTap: () =>
                                                    cubit.selectAppearance(
                                                      AppAppearanceMode.light,
                                                    ),
                                              ),
                                              _ThemeChip(
                                                icon: Icons.dark_mode_outlined,
                                                selected:
                                                    state.appearanceMode ==
                                                    AppAppearanceMode.dark,
                                                activeColor: colors.visaText,
                                                onTap: () =>
                                                    cubit.selectAppearance(
                                                      AppAppearanceMode.dark,
                                                    ),
                                              ),
                                              _ThemeChip(
                                                icon: Icons.devices_outlined,
                                                selected:
                                                    state.appearanceMode ==
                                                    AppAppearanceMode.system,
                                                activeColor: colors.primary,
                                                onTap: () =>
                                                    cubit.selectAppearance(
                                                      AppAppearanceMode.system,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: AppSizes.p8),
                                  Material(
                                    type: MaterialType.transparency,
                                    child: SwitchListTile.adaptive(
                                      contentPadding: EdgeInsets.zero,
                                      value: shop.instantOrderSound,
                                      onChanged: cubit.toggleInstantOrderSound,
                                      activeThumbColor: AppColors.white,
                                      activeTrackColor: AppColors.primary,
                                      secondary: _SoftIconBox(
                                        icon:
                                            Icons.notifications_active_outlined,
                                        bg: colors.amberSoftBg,
                                        fg: colors.amberText,
                                      ),
                                      title: Text(
                                        AppStrings.instantOrderAlertsTitle,
                                        style: TextStyle(
                                          fontSize: AppSizes.fontCaption,
                                          fontWeight: FontWeight.w700,
                                          color: colors.textHeading,
                                        ),
                                      ),
                                      subtitle: Text(
                                        AppStrings.instantOrderAlertsSubtitle,
                                        style: TextStyle(
                                          fontSize: AppSizes.fontXXS,
                                          color: colors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSizes.p16),

                            // Support & Account Danger Card
                            Material(
                              color: colors.card,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radius16,
                                ),
                                side: BorderSide(color: colors.border),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                children: [
                                  ListTile(
                                    leading: _SoftIconBox(
                                      icon: Icons.help_outline_rounded,
                                      bg: colors.surfaceSubtle,
                                      fg: colors.textBody,
                                    ),
                                    title: Text(
                                      AppStrings.sellerHelpTitle,
                                      style: TextStyle(
                                        fontSize: AppSizes.fontCaption,
                                        fontWeight: FontWeight.w700,
                                        color: colors.textHeading,
                                      ),
                                    ),
                                    trailing: Icon(
                                      Icons.chevron_right_rounded,
                                      color: colors.textHint,
                                    ),
                                    onTap: () => AppSnackBar.showSuccess(
                                      context,
                                      '${AppStrings.sellerHelpTitle} ${AppStrings.featureComingSoonSuffix}',
                                    ),
                                  ),
                                  Divider(
                                    height: 1,
                                    color: colors.surfaceMuted,
                                  ),
                                  ListTile(
                                    leading: _SoftIconBox(
                                      icon: Icons.block_rounded,
                                      bg: colors.roseSoftBg,
                                      fg: AppColors.error,
                                    ),
                                    title: Text(
                                      AppStrings.deleteStoreTitle,
                                      style: const TextStyle(
                                        fontSize: AppSizes.fontCaption,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.error,
                                      ),
                                    ),
                                    trailing: Icon(
                                      Icons.chevron_right_rounded,
                                      color: colors.textHint,
                                    ),
                                    onTap: () => AppSnackBar.showError(
                                      context,
                                      '${AppStrings.deleteStoreTitle} ${AppStrings.featureComingSoonSuffix}',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSizes.p16),

                            // Log Out Button
                            SizedBox(
                              width: double.infinity,
                              height: AppSizes.buttonHeight,
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  await cubit.signOut();
                                  if (context.mounted) {
                                    context.go(AppRoutes.login);
                                  }
                                },
                                icon: const Icon(Icons.logout_rounded),
                                label: Text(
                                  AppStrings.signOutSellerButton,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.error,
                                  backgroundColor: colors.card,
                                  side: BorderSide(
                                    color: AppColors.error.withValues(
                                      alpha: 0.35,
                                    ),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.radius12,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSizes.p12),
                            Center(
                              child: Text(
                                AppStrings.accountCopyright,
                                style: TextStyle(
                                  fontSize: AppSizes.fontMicro,
                                  color: colors.textHint,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            bottomNavigationBar: SellerBottomNavBar(
              currentIndex: 3,
              pendingOrdersCount: state.metrics.pendingOrdersCount,
              onTap: (index) => navigateSellerTab(
                context,
                index,
                currentIndex: 3,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SoftIconBox extends StatelessWidget {
  final IconData icon;
  final Color bg;
  final Color fg;

  const _SoftIconBox({
    required this.icon,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.qtyControlButtonSize,
      height: AppSizes.qtyControlButtonSize,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSizes.radius8),
      ),
      child: Icon(icon, size: AppSizes.iconXS, color: fg),
    );
  }
}

class _OperationTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String title;
  final String subtitle;
  final String? trailingLabel;
  final VoidCallback onTap;

  const _OperationTile({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.title,
    required this.subtitle,
    this.trailingLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radius12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.p8),
        child: Row(
          children: [
            _SoftIconBox(icon: icon, bg: iconBg, fg: iconFg),
            const SizedBox(width: AppSizes.p10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: AppSizes.fontCaption,
                      fontWeight: FontWeight.w700,
                      color: colors.textHeading,
                    ),
                  ),
                  Text(
                    subtitle,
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
            if (trailingLabel != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.p10,
                  vertical: AppSizes.p4,
                ),
                decoration: BoxDecoration(
                  color: colors.primarySoftBg,
                  borderRadius: BorderRadius.circular(AppSizes.radius8),
                ),
                child: Text(
                  trailingLabel!,
                  style: TextStyle(
                    fontSize: AppSizes.fontXXS,
                    fontWeight: FontWeight.w700,
                    color: colors.primaryText,
                  ),
                ),
              )
            else
              Icon(Icons.chevron_right_rounded, color: colors.textHint),
          ],
        ),
      ),
    );
  }
}

class _LangButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LangButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.p10,
          vertical: AppSizes.p4,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.transparent,
          borderRadius: BorderRadius.circular(AppSizes.radiusFull),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: AppSizes.fontXXS,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.white : context.colors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _ThemeChip extends StatelessWidget {
  final IconData icon;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  const _ThemeChip({
    required this.icon,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.p8,
          vertical: AppSizes.p4,
        ),
        decoration: BoxDecoration(
          color: selected
              ? activeColor.withValues(alpha: 0.14)
              : AppColors.transparent,
          borderRadius: BorderRadius.circular(AppSizes.radiusFull),
        ),
        child: Icon(
          icon,
          size: AppSizes.p16,
          color: selected ? activeColor : colors.textHint,
        ),
      ),
    );
  }
}
