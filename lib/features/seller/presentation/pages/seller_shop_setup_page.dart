import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/bd_locations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../data/repositories/seller_repository.dart';
import '../cubit/seller_portal_cubit.dart';
import '../cubit/seller_portal_state.dart';
import '../widgets/seller_image_picker_sheet.dart';

class SellerShopSetupPage extends StatefulWidget {
  const SellerShopSetupPage({super.key});

  @override
  State<SellerShopSetupPage> createState() => _SellerShopSetupPageState();
}

class _SellerShopSetupPageState extends State<SellerShopSetupPage> {
  final _step1FormKey = GlobalKey<FormState>();
  final _step2FormKey = GlobalKey<FormState>();

  final _shopNameCtrl = TextEditingController();
  final _taglineCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  int _currentStep = 0; // 0: Name & Info, 1: Pickup Address, 2: Photos (Skippable)

  String _selectedCategory = AppConstants.catGroceriesKey;
  String _division = BdLocations.defaultDivision;
  String _district = BdLocations.defaultDistrict;
  String _upazila = BdLocations.defaultUpazila;

  Uint8List? _bannerBytes = SellerRepository.sessionBannerBytes;
  Uint8List? _logoBytes = SellerRepository.sessionLogoBytes;
  String _bannerUrl = '';
  String _logoUrl = '';
  bool _isUploadingBanner = false;
  bool _isUploadingLogo = false;

  static const int _maxBannerBytes = 5 * 1024 * 1024;
  static const int _maxLogoBytes = 3 * 1024 * 1024;

  static const _categories = [
    AppConstants.catGroceriesKey,
    AppConstants.catElectronicsKey,
    AppConstants.catFashionKey,
    AppConstants.catFreshProduceKey,
    AppConstants.catHomeKitchenKey,
  ];

  @override
  void dispose() {
    _shopNameCtrl.dispose();
    _taglineCtrl.dispose();
    _phoneCtrl.dispose();
    _bioCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  bool get _hasBanner => _bannerBytes != null || _bannerUrl.isNotEmpty;
  bool get _hasLogo => _logoBytes != null || _logoUrl.isNotEmpty;

  String get _assembledAddress => BdLocations.formatAddress(
    division: _division,
    district: _district,
    upazila: _upazila,
    exactLocation: _addressCtrl.text,
  );

  String _formatBdPhone(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('+880')) return trimmed;
    final clean = trimmed.startsWith('0') ? trimmed.substring(1) : trimmed;
    return '+880 $clean';
  }

  void _handleNextStep() {
    FocusScope.of(context).unfocus();
    if (_currentStep == 0) {
      if (_step1FormKey.currentState?.validate() != true) return;
      setState(() => _currentStep = 1);
      return;
    }
    if (_currentStep == 1) {
      if (_step2FormKey.currentState?.validate() != true) return;
      setState(() => _currentStep = 2);
    }
  }

  void _handleBackStep() {
    FocusScope.of(context).unfocus();
    if (_currentStep > 0) {
      setState(() => _currentStep -= 1);
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.login);
    }
  }

  Future<void> _showMediaPickerSheet(
    BuildContext context,
    SellerPortalCubit cubit, {
    required bool isBanner,
  }) async {
    final picked = await showSellerImagePickerSheet(
      context,
      title: isBanner
          ? AppStrings.storeCoverBannerLabel
          : AppStrings.shopLogoAvatarLabel,
      maxBytes: isBanner ? _maxBannerBytes : _maxLogoBytes,
      currentUrl: isBanner ? _bannerUrl : _logoUrl,
      hasCurrentImage: isBanner ? _hasBanner : _hasLogo,
      maxWidth: isBanner ? 1600 : 800,
    );
    if (picked == null || !mounted) return;

    if (picked.removed) {
      setState(() {
        if (isBanner) {
          _bannerBytes = null;
          _bannerUrl = '';
          SellerRepository.sessionBannerBytes = null;
        } else {
          _logoBytes = null;
          _logoUrl = '';
          SellerRepository.sessionLogoBytes = null;
        }
      });
      return;
    }

    if (picked.externalUrl != null) {
      setState(() {
        if (isBanner) {
          _bannerUrl = picked.externalUrl!;
          _bannerBytes = null;
          SellerRepository.sessionBannerBytes = null;
        } else {
          _logoUrl = picked.externalUrl!;
          _logoBytes = null;
          SellerRepository.sessionLogoBytes = null;
        }
      });
      return;
    }

    final bytes = picked.bytes;
    if (bytes == null) return;

    setState(() {
      if (isBanner) {
        _bannerBytes = bytes;
        _isUploadingBanner = true;
      } else {
        _logoBytes = bytes;
        _isUploadingLogo = true;
      }
    });

    final result = await cubit.uploadShopMedia(
      bytes: bytes,
      fileName: picked.fileName ?? 'image.jpg',
      isBanner: isBanner,
    );

    if (!mounted) return;
    setState(() {
      if (isBanner) {
        _isUploadingBanner = false;
        if (result.hasUrl) _bannerUrl = result.publicUrl!;
      } else {
        _isUploadingLogo = false;
        if (result.hasUrl) _logoUrl = result.publicUrl!;
      }
    });

    if (result.hasError && context.mounted) {
      AppSnackBar.showError(context, result.errorMessage!);
    } else if (context.mounted) {
      AppSnackBar.showSuccess(
        context,
        isBanner
            ? 'Store banner selected!'
            : 'Store logo selected!',
      );
    }
  }

  Future<void> _submitShop(
    BuildContext context,
    SellerPortalCubit cubit, {
    bool skipPhotos = false,
  }) async {
    FocusScope.of(context).unfocus();

    if (skipPhotos) {
      SellerRepository.sessionBannerBytes = null;
      SellerRepository.sessionLogoBytes = null;
    }

    await cubit.saveShopSetup(
      name: _shopNameCtrl.text,
      tagline: _taglineCtrl.text,
      category: _selectedCategory,
      phone: _formatBdPhone(_phoneCtrl.text),
      address: _assembledAddress,
      description: _bioCtrl.text.trim().isNotEmpty
          ? _bioCtrl.text.trim()
          : (_taglineCtrl.text.trim().isNotEmpty
                ? _taglineCtrl.text.trim()
                : 'Verified Online Bazar Seller Store'),
      logoUrl: (!skipPhotos && _logoUrl.isNotEmpty) ? _logoUrl : '',
      bannerUrl: (!skipPhotos && _bannerUrl.isNotEmpty) ? _bannerUrl : '',
    );
    if (!context.mounted) return;
    AppSnackBar.showSuccess(context, AppStrings.shopCreatedSuccess);
    context.go(AppRoutes.sellerDashboard);
  }

  @override
  Widget build(BuildContext context) {
    AppStrings.of(context);
    final colors = context.colors;

    return BlocProvider(
      create: (_) => SellerPortalCubit(),
      child: BlocBuilder<SellerPortalCubit, SellerPortalState>(
        builder: (context, state) {
          final cubit = context.read<SellerPortalCubit>();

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
                      // Sticky Top App Bar + Step Badge
                      Container(
                        padding: const EdgeInsets.fromLTRB(
                          AppSizes.p12,
                          AppSizes.p10,
                          AppSizes.p16,
                          AppSizes.p12,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          border: Border(
                            bottom: BorderSide(color: colors.border),
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  onPressed: _handleBackStep,
                                  icon: Icon(
                                    Icons.arrow_back_rounded,
                                    color: colors.textLabel,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    AppStrings.openSellerShopTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: AppSizes.fontBody,
                                      fontWeight: FontWeight.w800,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSizes.p10,
                                    vertical: AppSizes.p4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.skyPillBg,
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.radiusFull,
                                    ),
                                  ),
                                  child: Text(
                                    'Step ${_currentStep + 1} of 3',
                                    style: TextStyle(
                                      fontSize: AppSizes.fontMicro,
                                      fontWeight: FontWeight.w700,
                                      color: colors.skyText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSizes.p8),
                            _StepProgressHeader(currentStep: _currentStep),
                          ],
                        ),
                      ),

                      // Animated Step Body
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(AppSizes.p16),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            child: _currentStep == 0
                                ? _buildStep1StoreInfo(colors)
                                : (_currentStep == 1
                                      ? _buildStep2Address(colors)
                                      : _buildStep3Branding(
                                          context,
                                          colors,
                                          cubit,
                                        )),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            bottomNavigationBar: _buildBottomActionBar(context, colors, state, cubit),
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 1: Shop Name, Category, Phone & Bio
  // ---------------------------------------------------------------------------
  Widget _buildStep1StoreInfo(AppThemeColors colors) {
    return Form(
      key: _step1FormKey,
      child: Column(
        key: const ValueKey('seller_setup_step_1'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _WelcomeHeroCard(
            headline: AppStrings.launchStoreHeadline,
            subtitle: AppStrings.launchStoreSubtitle,
          ),
          const SizedBox(height: AppSizes.p16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSizes.p16),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(AppSizes.radius16),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.badge_outlined,
                      size: AppSizes.iconSmall,
                      color: colors.primary,
                    ),
                    const SizedBox(width: AppSizes.p8),
                    Text(
                      AppStrings.shopDetailsSectionTitle,
                      style: TextStyle(
                        fontSize: AppSizes.fontSmall,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.p14),
                _SetupInputField(
                  fieldKey: const Key('setup_shop_name'),
                  label: AppStrings.shopNameLabel,
                  hint: AppStrings.shopNameHint,
                  controller: _shopNameCtrl,
                  icon: Icons.storefront_outlined,
                  validator: (val) => val == null || val.trim().isEmpty
                      ? AppStrings.nameRequiredError
                      : null,
                ),
                const SizedBox(height: AppSizes.p12),
                _SetupInputField(
                  label: AppStrings.shopTaglineLabel,
                  hint: AppStrings.shopTaglineHint,
                  controller: _taglineCtrl,
                  icon: Icons.edit_note_rounded,
                ),
                const SizedBox(height: AppSizes.p14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _FieldLabel(label: AppStrings.primaryCategoryLabel),
                    Text(
                      AppStrings.selectOneHint,
                      style: TextStyle(
                        fontSize: AppSizes.fontMicro,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.p8),
                Wrap(
                  spacing: AppSizes.p8,
                  runSpacing: AppSizes.p8,
                  children: _categories.map((cat) {
                    final selected = _selectedCategory == cat;
                    return ChoiceChip(
                      selected: selected,
                      showCheckmark: true,
                      checkmarkColor: AppColors.white,
                      label: Text(AppStrings.localizedCategory(cat)),
                      onSelected: (_) =>
                          setState(() => _selectedCategory = cat),
                      selectedColor: AppColors.primaryDark,
                      backgroundColor: colors.surface,
                      side: BorderSide(
                        color: selected ? AppColors.primaryDark : colors.border,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radius8),
                      ),
                      labelStyle: TextStyle(
                        fontSize: AppSizes.fontXXS,
                        fontWeight: FontWeight.w700,
                        color: selected ? AppColors.white : colors.textBody,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSizes.p14),
                _SetupInputField(
                  fieldKey: const Key('setup_shop_phone'),
                  label: AppStrings.businessPhoneLabel,
                  hint: '1712-345678',
                  controller: _phoneCtrl,
                  prefixWidget: const _BdPhonePrefix(),
                  keyboardType: TextInputType.phone,
                  validator: (val) => val == null || val.trim().isEmpty
                      ? AppStrings.nameRequiredError
                      : null,
                ),
                const SizedBox(height: AppSizes.p12),
                _SetupInputField(
                  label: AppStrings.aboutShopLabel,
                  hint: AppStrings.aboutShopHint,
                  controller: _bioCtrl,
                  maxLines: 3,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 2: Store Pickup Location (Division -> District -> Upazila + Street)
  // ---------------------------------------------------------------------------
  Widget _buildStep2Address(AppThemeColors colors) {
    final divisions = BdLocations.divisions;
    final districts = BdLocations.districtsFor(_division);
    final upazilas = BdLocations.upazilasFor(_division, _district);

    InputDecoration dropdownDeco({IconData? icon}) => InputDecoration(
      prefixIcon: icon != null
          ? Icon(icon, size: AppSizes.iconXS, color: colors.primary)
          : null,
      filled: true,
      fillColor: colors.surfaceSubtle,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSizes.p12,
        vertical: AppSizes.p12,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radius12),
        borderSide: BorderSide(color: colors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radius12),
        borderSide: BorderSide(color: colors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radius12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );

    return Form(
      key: _step2FormKey,
      child: Column(
        key: const ValueKey('seller_setup_step_2'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSizes.p16),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(AppSizes.radius16),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: AppSizes.iconSmall,
                      color: colors.primary,
                    ),
                    const SizedBox(width: AppSizes.p8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.pickupAddressLabel,
                            style: TextStyle(
                              fontSize: AppSizes.fontSmall,
                              fontWeight: FontWeight.w800,
                              color: colors.textPrimary,
                            ),
                          ),
                          Text(
                            AppStrings.pickupAddressNote,
                            style: TextStyle(
                              fontSize: AppSizes.fontXXS,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.p16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel(label: AppStrings.divisionLabel),
                          const SizedBox(height: AppSizes.p6),
                          DropdownButtonFormField<String>(
                            key: ValueKey('setup-div-$_division'),
                            initialValue: _division,
                            isExpanded: true,
                            dropdownColor: colors.surface,
                            style: TextStyle(
                              fontSize: AppSizes.fontCaption,
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                            decoration: dropdownDeco(),
                            items: divisions
                                .map(
                                  (d) => DropdownMenuItem(
                                    value: d,
                                    child: Text(
                                      d,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (nextDiv) {
                              if (nextDiv == null) return;
                              final nextDist =
                                  BdLocations.districtsFor(nextDiv).first;
                              final nextUpa = BdLocations.upazilasFor(
                                nextDiv,
                                nextDist,
                              ).first;
                              setState(() {
                                _division = nextDiv;
                                _district = nextDist;
                                _upazila = nextUpa;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSizes.p10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel(label: AppStrings.districtLabel),
                          const SizedBox(height: AppSizes.p6),
                          DropdownButtonFormField<String>(
                            key: ValueKey('setup-dist-$_division-$_district'),
                            initialValue: _district,
                            isExpanded: true,
                            dropdownColor: colors.surface,
                            style: TextStyle(
                              fontSize: AppSizes.fontCaption,
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                            decoration: dropdownDeco(),
                            items: districts
                                .map(
                                  (d) => DropdownMenuItem(
                                    value: d,
                                    child: Text(
                                      d,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (nextDist) {
                              if (nextDist == null) return;
                              final nextUpa = BdLocations.upazilasFor(
                                _division,
                                nextDist,
                              ).first;
                              setState(() {
                                _district = nextDist;
                                _upazila = nextUpa;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.p12),
                _FieldLabel(label: AppStrings.upazilaLabel),
                const SizedBox(height: AppSizes.p6),
                DropdownButtonFormField<String>(
                  key: ValueKey('setup-upa-$_division-$_district-$_upazila'),
                  initialValue: _upazila,
                  isExpanded: true,
                  dropdownColor: colors.surface,
                  style: TextStyle(
                    fontSize: AppSizes.fontSmall,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                  decoration: dropdownDeco(icon: Icons.location_city_outlined),
                  items: upazilas
                      .map(
                        (u) => DropdownMenuItem(
                          value: u,
                          child: Text(
                            u,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (nextUpa) {
                    if (nextUpa == null) return;
                    setState(() => _upazila = nextUpa);
                  },
                ),
                const SizedBox(height: AppSizes.p12),
                _SetupInputField(
                  fieldKey: const Key('setup_pickup_address'),
                  label: AppStrings.exactLocationLabel,
                  hint: AppConstants.defaultShopLocation,
                  controller: _addressCtrl,
                  icon: Icons.store_mall_directory_outlined,
                  maxLines: 2,
                  onChanged: (_) => setState(() {}),
                  validator: (val) => val == null || val.trim().isEmpty
                      ? AppStrings.exactLocationRequiredError
                      : null,
                ),
                const SizedBox(height: AppSizes.p12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSizes.p10),
                  decoration: BoxDecoration(
                    color: colors.primarySoftBg,
                    borderRadius: BorderRadius.circular(AppSizes.radius12),
                    border: Border.all(color: colors.primarySoftBorder),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.my_location_rounded,
                        size: 15,
                        color: colors.primary,
                      ),
                      const SizedBox(width: AppSizes.p8),
                      Expanded(
                        child: Text(
                          _assembledAddress,
                          style: TextStyle(
                            fontSize: AppSizes.fontXXS,
                            fontWeight: FontWeight.w600,
                            color: colors.primaryText,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 3: Optional Logo & Cover Banner Upload (Gallery / Camera / Skip)
  // ---------------------------------------------------------------------------
  Widget _buildStep3Branding(
    BuildContext context,
    AppThemeColors colors,
    SellerPortalCubit cubit,
  ) {
    return Column(
      key: const ValueKey('seller_setup_step_3'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Optional Info Notice
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSizes.p12),
          decoration: BoxDecoration(
            color: colors.primarySoftBg,
            borderRadius: BorderRadius.circular(AppSizes.radius12),
            border: Border.all(color: colors.primarySoftBorder),
          ),
          child: Row(
            children: [
              Icon(
                Icons.tips_and_updates_outlined,
                size: AppSizes.iconSmall,
                color: colors.primary,
              ),
              const SizedBox(width: AppSizes.p10),
              Expanded(
                child: Text(
                  'Optional Step: Upload your Shop Logo & Cover Banner from Camera or Gallery now, or tap "Skip for Now" to add them later from Shop Settings.',
                  style: TextStyle(
                    fontSize: AppSizes.fontXXS,
                    fontWeight: FontWeight.w600,
                    color: colors.primaryText,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.p14),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSizes.p16),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(AppSizes.radius16),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.palette_outlined,
                    size: AppSizes.iconSmall,
                    color: colors.primary,
                  ),
                  const SizedBox(width: AppSizes.p8),
                  Text(
                    AppStrings.storeIdentityTitle,
                    style: TextStyle(
                      fontSize: AppSizes.fontSmall,
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.p14),

              Text(
                AppStrings.shopLogoAvatarLabel,
                style: TextStyle(
                  fontSize: AppSizes.fontCaption,
                  fontWeight: FontWeight.w700,
                  color: colors.textLabel,
                ),
              ),
              const SizedBox(height: AppSizes.p8),

              // Circular Dashed Logo Picker (Camera / Gallery / URL)
              InkWell(
                key: const Key('shop_logo_picker'),
                onTap: _isUploadingLogo
                    ? null
                    : () => _showMediaPickerSheet(
                        context,
                        cubit,
                        isBanner: false,
                      ),
                borderRadius: BorderRadius.circular(AppSizes.radius12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSizes.p12),
                  decoration: BoxDecoration(
                    color: colors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(AppSizes.radius12),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 68,
                        height: 68,
                        child: CustomPaint(
                          painter: _DashedCirclePainter(
                            color: _hasLogo
                                ? AppColors.primary
                                : colors.primary.withValues(alpha: 0.45),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              color: colors.primarySoftBg,
                              shape: BoxShape.circle,
                            ),
                            child: ClipOval(
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  if (_logoBytes != null)
                                    Image.memory(
                                      _logoBytes!,
                                      fit: BoxFit.cover,
                                    )
                                  else if (_logoUrl.isNotEmpty)
                                    Image.network(
                                      _logoUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) =>
                                          _LogoEmptyContent(colors: colors),
                                    )
                                  else
                                    _LogoEmptyContent(colors: colors),
                                  if (_isUploadingLogo)
                                    const Center(
                                      child: SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.p12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.uploadLogoTitle,
                              style: TextStyle(
                                fontSize: AppSizes.fontSmall,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: AppSizes.p2),
                            Text(
                              AppStrings.uploadLogoSubtitle,
                              style: TextStyle(
                                fontSize: AppSizes.fontXXS,
                                color: colors.textSecondary,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: AppSizes.p6),
                            Row(
                              children: [
                                Icon(
                                  Icons.camera_alt_outlined,
                                  size: 13,
                                  color: colors.primary,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    'Camera or Gallery • ${AppStrings.logoFileSpecHint}',
                                    style: TextStyle(
                                      fontSize: AppSizes.fontMicro,
                                      fontWeight: FontWeight.w600,
                                      color: colors.primaryText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.p14),

              Text(
                AppStrings.storeCoverBannerLabel,
                style: TextStyle(
                  fontSize: AppSizes.fontCaption,
                  fontWeight: FontWeight.w700,
                  color: colors.textLabel,
                ),
              ),
              const SizedBox(height: AppSizes.p8),

              // Dashed 16:9 Store Cover Banner Picker
              InkWell(
                key: const Key('shop_banner_picker'),
                onTap: _isUploadingBanner
                    ? null
                    : () => _showMediaPickerSheet(
                        context,
                        cubit,
                        isBanner: true,
                      ),
                borderRadius: BorderRadius.circular(AppSizes.radius12),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: CustomPaint(
                    painter: _DashedRRectPainter(
                      color: _hasBanner
                          ? AppColors.primary
                          : colors.primary.withValues(alpha: 0.45),
                      radius: AppSizes.radius12,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: colors.primarySoftBg,
                        borderRadius: BorderRadius.circular(AppSizes.radius12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppSizes.radius12),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (_bannerBytes != null)
                              Image.memory(_bannerBytes!, fit: BoxFit.cover)
                            else if (_bannerUrl.isNotEmpty)
                              Image.network(
                                _bannerUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) =>
                                    _BannerEmptyContent(colors: colors),
                              )
                            else
                              _BannerEmptyContent(colors: colors),
                            if (_hasBanner && !_isUploadingBanner)
                              Positioned(
                                right: AppSizes.p10,
                                bottom: AppSizes.p10,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSizes.p10,
                                    vertical: AppSizes.p6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.65),
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.radiusFull,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.edit_outlined,
                                        color: AppColors.white,
                                        size: 13,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        AppStrings.changeImageBadge,
                                        style: const TextStyle(
                                          fontSize: AppSizes.fontMicro,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            if (_isUploadingBanner)
                              _UploadingOverlay(
                                label: AppStrings.uploadingImageLabel,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.p14),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSizes.p12),
          decoration: BoxDecoration(
            color: colors.amberSoftBg,
            borderRadius: BorderRadius.circular(AppSizes.radius12),
            border: Border.all(
              color: AppColors.secondary.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.verified_outlined,
                size: AppSizes.iconXS,
                color: colors.amberText,
              ),
              const SizedBox(width: AppSizes.p10),
              Expanded(
                child: Text(
                  AppStrings.shopVerificationNotice,
                  style: TextStyle(
                    fontSize: AppSizes.fontXXS,
                    fontWeight: FontWeight.w600,
                    color: colors.amberText,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActionBar(
    BuildContext context,
    AppThemeColors colors,
    SellerPortalState state,
    SellerPortalCubit cubit,
  ) {
    final isBusy =
        state.isSubmitting || _isUploadingBanner || _isUploadingLogo;

    return Container(
      padding: const EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.mobileShellMaxWidth,
            ),
            child: _currentStep < 2
                ? Row(
                    children: [
                      if (_currentStep > 0) ...[
                        Expanded(
                          child: SizedBox(
                            height: AppSizes.buttonHeight,
                            child: OutlinedButton(
                              onPressed: _handleBackStep,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: colors.textLabel,
                                side: BorderSide(color: colors.border),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppSizes.radius12,
                                  ),
                                ),
                              ),
                              child: const Text(
                                'Back',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSizes.p10),
                      ],
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: AppSizes.buttonHeight,
                          child: ElevatedButton(
                            key: const Key('setup_next_step_button'),
                            onPressed: _handleNextStep,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radius12,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: Text(
                                    _currentStep == 0
                                        ? 'Next: Pickup Address'
                                        : 'Next: Store Photos',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: AppSizes.fontSmall,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSizes.p8),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 18,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: AppSizes.buttonHeight,
                        child: ElevatedButton(
                          onPressed: isBusy
                              ? null
                              : () => _submitShop(context, cubit),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppSizes.radius12,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  AppStrings.createShopCta,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: AppSizes.fontSmall,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSizes.p8),
                              if (state.isSubmitting)
                                const SizedBox(
                                  width: AppSizes.p16,
                                  height: AppSizes.p16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.white,
                                  ),
                                )
                              else
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 18,
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSizes.p8),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          key: const Key('setup_skip_photos_button'),
                          onPressed: isBusy
                              ? null
                              : () => _submitShop(
                                  context,
                                  cubit,
                                  skipPhotos: true,
                                ),
                          child: Text(
                            'Skip for Now & Launch Store (Add Photos Later in Settings)',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: AppSizes.fontCaption,
                              fontWeight: FontWeight.w700,
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _StepProgressHeader extends StatelessWidget {
  final int currentStep;

  const _StepProgressHeader({required this.currentStep});

  static const _labels = ['1. Shop Info', '2. Address', '3. Photos'];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: List.generate(3, (idx) {
        final isCompletedOrActive = idx <= currentStep;
        final isCurrent = idx == currentStep;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(left: idx == 0 ? 0 : AppSizes.p8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  height: 5,
                  decoration: BoxDecoration(
                    color: isCompletedOrActive
                        ? AppColors.primary
                        : colors.surfaceMuted,
                    borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _labels[idx],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppSizes.fontMicro,
                    fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
                    color: isCompletedOrActive
                        ? colors.primaryText
                        : colors.textHint,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _WelcomeHeroCard extends StatelessWidget {
  final String headline;
  final String subtitle;

  const _WelcomeHeroCard({
    required this.headline,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.radius16),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.primaryDark],
          ),
          borderRadius: BorderRadius.circular(AppSizes.radius16),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.2),
              blurRadius: AppSizes.p16,
              offset: const Offset(0, AppSizes.p6),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              top: -34,
              right: -24,
              child: Container(
                width: 118,
                height: 118,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.white.withValues(alpha: 0.14),
                    width: 1.5,
                  ),
                  color: AppColors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSizes.p20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: AppSizes.p40,
                    height: AppSizes.p40,
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(AppSizes.radius12),
                    ),
                    child: const Icon(
                      Icons.storefront_outlined,
                      color: AppColors.white,
                      size: AppSizes.iconSmall,
                    ),
                  ),
                  const SizedBox(height: AppSizes.p12),
                  Text(
                    headline,
                    style: const TextStyle(
                      fontSize: AppSizes.fontSubtitle,
                      fontWeight: FontWeight.w800,
                      color: AppColors.white,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: AppSizes.p6),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: AppSizes.fontCaption,
                      color: AppColors.white.withValues(alpha: 0.9),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerEmptyContent extends StatelessWidget {
  final AppThemeColors colors;

  const _BannerEmptyContent({required this.colors});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: colors.surface,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            Icons.add_photo_alternate_outlined,
            size: AppSizes.iconSmall,
            color: colors.primary,
          ),
        ),
        const SizedBox(height: AppSizes.p10),
        Text(
          AppStrings.uploadBannerTitle,
          style: TextStyle(
            fontSize: AppSizes.fontSmall,
            fontWeight: FontWeight.w700,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSizes.p2),
        Text(
          AppStrings.uploadBannerSubtitle,
          style: TextStyle(
            fontSize: AppSizes.fontMicro,
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _LogoEmptyContent extends StatelessWidget {
  final AppThemeColors colors;

  const _LogoEmptyContent({required this.colors});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_a_photo_outlined,
          size: AppSizes.iconSmall,
          color: colors.primary,
        ),
        const SizedBox(height: 2),
        Text(
          AppStrings.logoShortLabel,
          style: TextStyle(
            fontSize: AppSizes.fontMicro,
            fontWeight: FontWeight.w700,
            color: colors.primaryText,
          ),
        ),
      ],
    );
  }
}

class _UploadingOverlay extends StatelessWidget {
  final String label;

  const _UploadingOverlay({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.45),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.white,
              ),
            ),
            const SizedBox(height: AppSizes.p6),
            Text(
              label,
              style: const TextStyle(
                fontSize: AppSizes.fontMicro,
                fontWeight: FontWeight.w700,
                color: AppColors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;

  const _FieldLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasStar = label.endsWith('*');
    if (!hasStar) {
      return Text(
        label,
        style: TextStyle(
          fontSize: AppSizes.fontCaption,
          fontWeight: FontWeight.w700,
          color: colors.textLabel,
        ),
      );
    }

    final baseText = label.substring(0, label.length - 1);
    return Text.rich(
      TextSpan(
        text: baseText,
        style: TextStyle(
          fontSize: AppSizes.fontCaption,
          fontWeight: FontWeight.w700,
          color: colors.textLabel,
        ),
        children: const [
          TextSpan(
            text: '*',
            style: TextStyle(
              color: AppColors.error,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _BdPhonePrefix extends StatelessWidget {
  const _BdPhonePrefix();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.p12),
      margin: const EdgeInsets.only(right: AppSizes.p10),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(right: BorderSide(color: colors.border)),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppSizes.radius12),
          bottomLeft: Radius.circular(AppSizes.radius12),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 18,
            height: 12,
            decoration: BoxDecoration(
              color: const Color(0xFF006A4E),
              borderRadius: BorderRadius.circular(2),
            ),
            alignment: Alignment.center,
            child: Container(
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                color: Color(0xFFF42A41),
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: AppSizes.p6),
          Text(
            '+880',
            style: TextStyle(
              fontSize: AppSizes.fontSmall,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SetupInputField extends StatelessWidget {
  final Key? fieldKey;
  final String label;
  final String hint;
  final TextEditingController controller;
  final IconData? icon;
  final Widget? prefixWidget;
  final TextInputType? keyboardType;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;

  const _SetupInputField({
    this.fieldKey,
    required this.label,
    required this.hint,
    required this.controller,
    this.icon,
    this.prefixWidget,
    this.keyboardType,
    this.maxLines = 1,
    this.onChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label: label),
        const SizedBox(height: AppSizes.p6),
        TextFormField(
          key: fieldKey,
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          onChanged: onChanged,
          validator: validator,
          style: TextStyle(
            fontSize: AppSizes.fontSmall,
            color: colors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontSize: AppSizes.fontCaption,
              color: colors.textHint,
            ),
            prefixIcon:
                prefixWidget ??
                (icon != null
                    ? Icon(icon, size: AppSizes.iconXS, color: colors.textHint)
                    : null),
            filled: true,
            fillColor: colors.surfaceSubtle,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSizes.p12,
              vertical: AppSizes.p12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.radius12),
              borderSide: BorderSide(color: colors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.radius12),
              borderSide: BorderSide(color: colors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.radius12),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  final Color color;
  final double radius;

  const _DashedRRectPainter({
    required this.color,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    _drawDashedPath(canvas, path, paint);
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

class _DashedCirclePainter extends CustomPainter {
  final Color color;

  const _DashedCirclePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final path = Path()..addOval(Offset.zero & size);
    _drawDashedPath(canvas, path, paint);
  }

  @override
  bool shouldRepaint(covariant _DashedCirclePainter oldDelegate) =>
      oldDelegate.color != color;
}

void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
  const dashWidth = 6.0;
  const dashSpace = 4.0;
  for (final PathMetric metric in path.computeMetrics()) {
    double distance = 0.0;
    while (distance < metric.length) {
      final next = (distance + dashWidth).clamp(0.0, metric.length);
      canvas.drawPath(metric.extractPath(distance, next), paint);
      distance += dashWidth + dashSpace;
    }
  }
}
