import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../../../checkout/data/models/checkout_models.dart';
import '../../../checkout/data/repositories/checkout_repository.dart';
import '../../../home/data/repositories/home_repository.dart';
import '../../../orders/data/models/order_model.dart';
import '../../../orders/data/repositories/orders_repository.dart';
import '../../data/models/account_profile_model.dart';
import 'account_state.dart';

class AccountCubit extends Cubit<AccountState> {
  final CheckoutRepository _checkoutRepository;
  final OrdersRepository _ordersRepository;
  final HomeRepository _homeRepository;
  final AuthRepository _authRepository;

  AccountCubit({
    CheckoutRepository? checkoutRepository,
    OrdersRepository? ordersRepository,
    HomeRepository? homeRepository,
    AuthRepository? authRepository,
  }) : _checkoutRepository = checkoutRepository ?? CheckoutRepository(),
       _ordersRepository = ordersRepository ?? OrdersRepository(),
       _homeRepository = homeRepository ?? HomeRepository(),
       _authRepository = authRepository ?? AuthRepository(),
       super(
         AccountState(
           status: AccountStatus.loading,
           selectedLanguage: AppStrings.currentLocale.languageCode,
           appearanceMode: _appearanceFromThemeMode(AppTheme.currentThemeMode),
         ),
       ) {
    loadAccountData();
  }

  Future<void> loadAccountData() async {
    emit(state.copyWith(status: AccountStatus.loading, clearFeedback: true));

    final results = await Future.wait([
      _checkoutRepository.fetchCustomerAddress(),
      _ordersRepository.fetchOrders(),
      _homeRepository.fetchFavoriteIds(),
      _homeRepository.fetchCartQuantities(),
    ]);

    if (isClosed) return;

    final address = results[0] as CustomerAddressModel;
    final orders = results[1] as List<OrderModel>;
    final favoriteIds = results[2] as Set<String>;
    final cartMap = results[3] as Map<String, int>;
    final cartCount = cartMap.values.fold<int>(0, (sum, qty) => sum + qty);

    final user = SupabaseConfig.currentUser;
    final profile = AccountProfileModel(
      id: user?.id ?? 'active-customer',
      fullName: address.fullName == AppStrings.fullNameHint
          ? 'Ashraf Sagor'
          : address.fullName,
      email: user?.email ?? 'ashrafsagor@gmail.com',
      phone: address.phone,
      address: address.address,
    );

    emit(
      state.copyWith(
        status: AccountStatus.loaded,
        activeProfile: profile,
        switchableProfiles: AccountProfileModel.savedSwitchProfiles(profile),
        orders: orders,
        wishlistCount: favoriteIds.length,
        cartBadgeCount: cartCount,
        clearFeedback: true,
      ),
    );
  }

  Future<void> syncActivity() async {
    final results = await Future.wait([
      _ordersRepository.fetchOrders(),
      _homeRepository.fetchFavoriteIds(),
      _homeRepository.fetchCartQuantities(),
    ]);

    if (isClosed) return;

    final orders = results[0] as List<OrderModel>;
    final favoriteIds = results[1] as Set<String>;
    final cartMap = results[2] as Map<String, int>;
    final cartCount = cartMap.values.fold<int>(0, (sum, qty) => sum + qty);

    emit(
      state.copyWith(
        orders: orders,
        wishlistCount: favoriteIds.length,
        cartBadgeCount: cartCount,
        clearFeedback: true,
      ),
    );
  }

  Future<void> updatePersonalInfo({
    required String fullName,
    required String phone,
  }) => _saveProfileUpdates(
    fullName: fullName,
    phone: phone,
    successMessage: AppStrings.profileUpdatedSuccess,
  );

  Future<void> updateDeliveryAddress(String address) => _saveProfileUpdates(
    address: address,
    successMessage: AppStrings.addressUpdatedSuccess,
  );

  Future<void> _saveProfileUpdates({
    String? fullName,
    String? phone,
    String? address,
    required String successMessage,
  }) async {
    final trimmedName = fullName?.trim() ?? '';
    final trimmedPhone = phone?.trim() ?? '';
    final trimmedAddress = address?.trim() ?? '';

    final updatedProfile = state.activeProfile.copyWith(
      fullName: trimmedName.isNotEmpty
          ? trimmedName
          : state.activeProfile.fullName,
      phone: trimmedPhone.isNotEmpty ? trimmedPhone : state.activeProfile.phone,
      address: trimmedAddress.isNotEmpty
          ? trimmedAddress
          : state.activeProfile.address,
    );

    emit(
      state.copyWith(
        activeProfile: updatedProfile,
        switchableProfiles: AccountProfileModel.savedSwitchProfiles(
          updatedProfile,
        ),
        feedbackMessage: successMessage,
      ),
    );

    await _checkoutRepository.saveCustomerAddress(
      CustomerAddressModel(
        fullName: updatedProfile.fullName,
        phone: updatedProfile.phone,
        address: updatedProfile.address,
      ),
    );
  }

  void switchProfile(AccountProfileModel profile) {
    emit(
      state.copyWith(
        activeProfile: profile,
        feedbackMessage: '${AppStrings.switchedToPrefix} ${profile.fullName}',
      ),
    );
  }

  void selectLanguage(String languageCode) {
    final normalizedCode = languageCode == AppConstants.langCodeBn
        ? AppConstants.langCodeBn
        : AppConstants.langCodeEn;
    AppStrings.setLanguageCode(normalizedCode);

    final languageDisplay = normalizedCode == AppConstants.langCodeBn
        ? AppStrings.languageBangla
        : AppStrings.languageEnglish;

    emit(
      state.copyWith(
        selectedLanguage: normalizedCode,
        feedbackMessage: '${AppStrings.languageTitle}: $languageDisplay',
      ),
    );
  }

  void selectAppearance(AppAppearanceMode mode) {
    AppTheme.setThemeMode(_themeModeFromAppearance(mode));
    emit(
      state.copyWith(
        appearanceMode: mode,
        feedbackMessage: mode.label,
      ),
    );
  }

  static AppAppearanceMode _appearanceFromThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return AppAppearanceMode.light;
      case ThemeMode.dark:
        return AppAppearanceMode.dark;
      case ThemeMode.system:
        return AppAppearanceMode.system;
    }
  }

  static ThemeMode _themeModeFromAppearance(AppAppearanceMode mode) {
    switch (mode) {
      case AppAppearanceMode.light:
        return ThemeMode.light;
      case AppAppearanceMode.dark:
        return ThemeMode.dark;
      case AppAppearanceMode.system:
        return ThemeMode.system;
    }
  }

  void showComingSoon(String featureTitle) {
    emit(
      state.copyWith(
        feedbackMessage: '$featureTitle ${AppStrings.featureComingSoonSuffix}',
      ),
    );
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
    if (isClosed) return;
    emit(state.copyWith(status: AccountStatus.signedOut, clearFeedback: true));
  }
}
