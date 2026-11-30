import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../orders/data/models/order_model.dart';
import '../../data/models/account_profile_model.dart';

enum AccountStatus {
  initial,
  loading,
  loaded,
  signedOut,
}

enum AppAppearanceMode {
  light,
  dark,
  system;

  String get label {
    switch (this) {
      case AppAppearanceMode.light:
        return AppStrings.lightModeLabel;
      case AppAppearanceMode.dark:
        return AppStrings.darkModeLabel;
      case AppAppearanceMode.system:
        return AppStrings.systemModeLabel;
    }
  }
}

class AccountState {
  final AccountStatus status;
  final AccountProfileModel activeProfile;
  final List<AccountProfileModel> switchableProfiles;
  final List<OrderModel> orders;
  final int wishlistCount;
  final int cartBadgeCount;
  final String selectedLanguage;
  final AppAppearanceMode appearanceMode;
  final String? feedbackMessage;

  const AccountState({
    this.status = AccountStatus.initial,
    this.activeProfile = const AccountProfileModel(
      id: 'active-customer',
      fullName: 'Ashraf Sagor',
      email: 'ashrafsagor@gmail.com',
      phone: AppConstants.defaultCustomerPhone,
      address: AppConstants.defaultDeliveryAddress,
    ),
    this.switchableProfiles = const [],
    this.orders = const [],
    this.wishlistCount = 0,
    this.cartBadgeCount = 0,
    this.selectedLanguage = AppConstants.langCodeEn,
    this.appearanceMode = AppAppearanceMode.light,
    this.feedbackMessage,
  });

  bool get isLoading => status == AccountStatus.loading;

  int get toPayCount => orders
      .where(
        (o) =>
            o.status != OrderStatus.cancelled &&
            o.paymentStatus.toLowerCase() == 'pending',
      )
      .length;

  int get toShipCount =>
      orders.where((o) => o.status == OrderStatus.processing).length;

  int get toReceiveCount =>
      orders.where((o) => o.status == OrderStatus.shipped).length;

  int get toReviewCount =>
      orders.where((o) => o.status == OrderStatus.delivered).length;

  OrderModel? get activeTrackableOrder {
    for (final order in orders) {
      if (order.status.isActive) return order;
    }
    return null;
  }

  AccountState copyWith({
    AccountStatus? status,
    AccountProfileModel? activeProfile,
    List<AccountProfileModel>? switchableProfiles,
    List<OrderModel>? orders,
    int? wishlistCount,
    int? cartBadgeCount,
    String? selectedLanguage,
    AppAppearanceMode? appearanceMode,
    String? feedbackMessage,
    bool clearFeedback = false,
  }) {
    return AccountState(
      status: status ?? this.status,
      activeProfile: activeProfile ?? this.activeProfile,
      switchableProfiles: switchableProfiles ?? this.switchableProfiles,
      orders: orders ?? this.orders,
      wishlistCount: wishlistCount ?? this.wishlistCount,
      cartBadgeCount: cartBadgeCount ?? this.cartBadgeCount,
      selectedLanguage: selectedLanguage ?? this.selectedLanguage,
      appearanceMode: appearanceMode ?? this.appearanceMode,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
    );
  }
}
