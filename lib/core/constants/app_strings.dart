import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import 'app_constants.dart';

/// Centralized UI strings backed by `AppLocalizations` (`.arb` files) so both
/// English (`en`) and Bengali (`bn`) stay synchronized across widgets, cubits,
/// models, and unit tests.
class AppStrings {
  AppStrings._();

  static Locale _locale = const Locale(AppConstants.langCodeEn);
  static AppLocalizations _l10n = lookupAppLocalizations(_locale);

  /// Observable locale notifier listened to by [OnlineBazarApp].
  static final ValueNotifier<Locale> localeNotifier = ValueNotifier<Locale>(
    _locale,
  );

  static Locale get currentLocale => _locale;

  static bool get isBangla => _locale.languageCode == AppConstants.langCodeBn;

  /// Updates the active app locale (`en` or `bn`) and triggers an app-wide rebuild.
  static void setLocale(Locale locale) {
    final normalizedCode = locale.languageCode == AppConstants.langCodeBn
        ? AppConstants.langCodeBn
        : AppConstants.langCodeEn;
    if (_locale.languageCode == normalizedCode) return;

    _locale = Locale(normalizedCode);
    _l10n = lookupAppLocalizations(_locale);
    localeNotifier.value = _locale;
  }

  /// Switches the active locale by language code (`'en'` or `'bn'`).
  static void setLanguageCode(String code) => setLocale(Locale(code));

  /// Subscribes [context] to Flutter's `Localizations` `InheritedWidget` when
  /// available, falling back safely to the active [_l10n] instance for
  /// isolated widget tests.
  static AppLocalizations of(BuildContext context) {
    final l10n = Localizations.of<AppLocalizations>(
      context,
      AppLocalizations,
    );
    if (l10n != null) {
      return l10n;
    }
    Localizations.maybeLocaleOf(context);
    return _l10n;
  }

  /// Translates a canonical category identifier (`All Categories`, `Electronics`,
  /// etc.) for display while keeping internal filtering keys stable.
  static String localizedCategory(String rawCategory) {
    final normalized = rawCategory.trim().toLowerCase();
    if (normalized == AppConstants.catAllKey.toLowerCase()) return catAll;
    if (normalized == AppConstants.catGroceriesKey.toLowerCase()) {
      return catGroceries;
    }
    if (normalized == AppConstants.catElectronicsKey.toLowerCase()) {
      return catElectronics;
    }
    if (normalized == AppConstants.catFashionKey.toLowerCase()) {
      return catFashion;
    }
    if (normalized == AppConstants.catFreshProduceKey.toLowerCase()) {
      return catFreshProduce;
    }
    if (normalized == AppConstants.catHomeKitchenKey.toLowerCase()) {
      return catHomeKitchen;
    }
    return rawCategory;
  }

  // App Branding
  static String get appName => _l10n.appName;
  static String get appTagline => _l10n.appTagline;
  static String get appVersion => _l10n.appVersion;

  // Auth - Login Screen
  static String get welcomeBackTitle => _l10n.welcomeBackTitle;
  static String get loginSubtitle => _l10n.loginSubtitle;
  static String get emailLabel => _l10n.emailLabel;
  static String get emailHint => _l10n.emailHint;
  static String get passwordLabel => _l10n.passwordLabel;
  static String get passwordHint => _l10n.passwordHint;
  static String get forgotPassword => _l10n.forgotPassword;
  static String get logInButton => _l10n.logInButton;
  static String get orDivider => _l10n.orDivider;
  static String get continueWithGoogle => _l10n.continueWithGoogle;
  static String get noAccountPrompt => _l10n.noAccountPrompt;
  static String get signUpLink => _l10n.signUpLink;

  // Auth - Sign Up Screen
  static String get createAccountTitle => _l10n.createAccountTitle;
  static String get signUpSubtitle => _l10n.signUpSubtitle;
  static String get customerRole => _l10n.customerRole;
  static String get sellerRole => _l10n.sellerRole;
  static String get fullNameLabel => _l10n.fullNameLabel;
  static String get fullNameHint => _l10n.fullNameHint;
  static String get createPasswordHint => _l10n.createPasswordHint;
  static String get confirmPasswordLabel => _l10n.confirmPasswordLabel;
  static String get confirmPasswordHint => _l10n.confirmPasswordHint;
  static String get signUpButton => _l10n.signUpButton;
  static String get alreadyHaveAccountPrompt => _l10n.alreadyHaveAccountPrompt;
  static String get logInLink => _l10n.logInLink;

  // Auth - Forgot Password Screen
  static String get accountRecoveryLabel => _l10n.accountRecoveryLabel;
  static String get forgotPasswordTitle => _l10n.forgotPasswordTitle;
  static String get forgotPasswordSubtitle => _l10n.forgotPasswordSubtitle;
  static String get registeredEmailLabel => _l10n.registeredEmailLabel;
  static String get recoveryEmailHint => _l10n.recoveryEmailHint;
  static String get sendRecoveryLink => _l10n.sendRecoveryLink;
  static String get rememberedPasswordPrompt => _l10n.rememberedPasswordPrompt;
  static String get verificationSentTitle => _l10n.verificationSentTitle;
  static String get verificationSentMessage => _l10n.verificationSentMessage;

  // Validation & Auth Feedback Messages
  static String get nameRequiredError => _l10n.nameRequiredError;
  static String get emailRequiredError => _l10n.emailRequiredError;
  static String get emailInvalidError => _l10n.emailInvalidError;
  static String get passwordRequiredError => _l10n.passwordRequiredError;
  static String get passwordLengthError => _l10n.passwordLengthError;
  static String get confirmPasswordRequiredError =>
      _l10n.confirmPasswordRequiredError;
  static String get passwordsDoNotMatchError => _l10n.passwordsDoNotMatchError;
  static String get supabaseNotInitializedError =>
      _l10n.supabaseNotInitializedError;
  static String get unexpectedAuthError => _l10n.unexpectedAuthError;
  static String get signUpVerificationMessage => _l10n.signUpVerificationMessage;
  static String get signUpSuccessMessage => _l10n.signUpSuccessMessage;
  static String get loginSuccessMessage => _l10n.loginSuccessMessage;

  // Home Screen
  static String get homeTitle => _l10n.homeTitle;
  static String get loggedInAsLabel => _l10n.loggedInAsLabel;
  static String get roleBadgePrefix => _l10n.roleBadgePrefix;
  static String get signOutButton => _l10n.signOutButton;

  // Search & Filter
  static String get searchProductsHint => _l10n.searchProductsHint;
  static String get filterOptionsTooltip => _l10n.filterOptionsTooltip;

  // Promo Banner
  static String get megaSaleBadge => _l10n.megaSaleBadge;
  static String get megaSaleHeadline => _l10n.megaSaleHeadline;
  static String get exploreDealsButton => _l10n.exploreDealsButton;

  // Categories
  static String get categoriesHeader => _l10n.categoriesHeader;
  static String get seeAllLabel => _l10n.seeAllLabel;
  static String get catAll => _l10n.catAll;
  static String get catGroceries => _l10n.catGroceries;
  static String get catElectronics => _l10n.catElectronics;
  static String get catFashion => _l10n.catFashion;
  static String get catFreshProduce => _l10n.catFreshProduce;
  static String get catHomeKitchen => _l10n.catHomeKitchen;

  // Trending & Sorting
  static String get trendingTodayTitle => _l10n.trendingTodayTitle;
  static String get itemsCountSuffix => _l10n.itemsCountSuffix;
  static String get sortPopular => _l10n.sortPopular;
  static String get sortPriceLowHigh => _l10n.sortPriceLowHigh;
  static String get sortPriceHighLow => _l10n.sortPriceHighLow;

  // Product Card
  static String get leftInStockSuffix => _l10n.leftInStockSuffix;
  static String get addToCartButton => _l10n.addToCartButton;
  static String get shortCartButton => _l10n.shortCartButton;
  static String get shortBuyButton => _l10n.shortBuyButton;
  static String get inCartPrefix => _l10n.inCartPrefix;
  static String get addedToCartMessage => _l10n.addedToCartMessage;
  static String get addedToFavoritesMessage => _l10n.addedToFavoritesMessage;
  static String get removedFromFavoritesMessage =>
      _l10n.removedFromFavoritesMessage;
  static String get noProductsFoundTitle => _l10n.noProductsFoundTitle;
  static String get noProductsFoundSubtitle => _l10n.noProductsFoundSubtitle;
  static String get resetFiltersButton => _l10n.resetFiltersButton;

  // Bottom Navigation Bar
  static String get navHome => _l10n.navHome;
  static String get navCategories => _l10n.navCategories;
  static String get navCart => _l10n.navCart;
  static String get navOrders => _l10n.navOrders;
  static String get navAccount => _l10n.navAccount;

  // Product Details Screen
  static String get productDetailsTitle => _l10n.productDetailsTitle;
  static String get inStockLabel => _l10n.inStockLabel;
  static String get outOfStockLabel => _l10n.outOfStockLabel;
  static String get reviewsSuffix => _l10n.reviewsSuffix;
  static String get savePrefix => _l10n.savePrefix;
  static String get offSuffix => _l10n.offSuffix;
  static String get officialPartnerStore => _l10n.officialPartnerStore;
  static String get visitStoreLabel => _l10n.visitStoreLabel;
  static String get quantityLabel => _l10n.quantityLabel;
  static String get maxStockPrefix => _l10n.maxStockPrefix;
  static String get maxStockSuffix => _l10n.maxStockSuffix;
  static String get deliveryAndServiceHeader => _l10n.deliveryAndServiceHeader;
  static String get fastDeliveryTitle => _l10n.fastDeliveryTitle;
  static String get standardDeliveryTitle => _l10n.standardDeliveryTitle;
  static String get defaultDeliveryFee => _l10n.defaultDeliveryFee;
  static String get codAndBkashAvailable => _l10n.codAndBkashAvailable;
  static String get onlinePaymentOnly => _l10n.onlinePaymentOnly;
  static String get easyReturnGuarantee => _l10n.easyReturnGuarantee;
  static String get specificationsTitle => _l10n.specificationsTitle;
  static String get detailsLabel => _l10n.detailsLabel;
  static String get descriptionLabel => _l10n.descriptionLabel;
  static String get specCategoryLabel => _l10n.specCategoryLabel;
  static String get specSkuLabel => _l10n.specSkuLabel;
  static String get specPackSizeLabel => _l10n.specPackSizeLabel;
  static String get specAvailabilityLabel => _l10n.specAvailabilityLabel;
  static String get warrantyBadgeText => _l10n.warrantyBadgeText;
  static String get authenticGuaranteeText => _l10n.authenticGuaranteeText;
  static String get customerReviewsTitle => _l10n.customerReviewsTitle;
  static String get viewAllLabel => _l10n.viewAllLabel;
  static String get verifiedBuyerBadge => _l10n.verifiedBuyerBadge;
  static String get sampleReviewerName => _l10n.sampleReviewerName;
  static String get sampleReviewQuote => _l10n.sampleReviewQuote;
  static String get totalLabel => _l10n.totalLabel;
  static String get addToCartLabel => _l10n.addToCartLabel;
  static String get buyNowLabel => _l10n.buyNowLabel;
  static String get addedToCartSuccess => _l10n.addedToCartSuccess;
  static String get shareComingSoonMessage => _l10n.shareComingSoonMessage;
  static String get checkoutNextStepMessage => _l10n.checkoutNextStepMessage;

  // Cart Screen
  static String get cartTitle => _l10n.cartTitle;
  static String get clearAllLabel => _l10n.clearAllLabel;
  static String get selectAllLabel => _l10n.selectAllLabel;
  static String get emptyCartTitle => _l10n.emptyCartTitle;
  static String get emptyCartSubtitle => _l10n.emptyCartSubtitle;
  static String get startShoppingButton => _l10n.startShoppingButton;
  static String get couponHint => _l10n.couponHint;
  static String get applyButton => _l10n.applyButton;
  static String get couponAppliedMessage => _l10n.couponAppliedMessage;
  static String get invalidCouponMessage => _l10n.invalidCouponMessage;
  static String get cartSummaryHeader => _l10n.cartSummaryHeader;
  static String get itemsSubtotalLabel => _l10n.itemsSubtotalLabel;
  static String get estimatedDeliveryLabel => _l10n.estimatedDeliveryLabel;
  static String get platformVoucherLabel => _l10n.platformVoucherLabel;
  static String get totalAmountLabel => _l10n.totalAmountLabel;
  static String get vatIncludedCaption => _l10n.vatIncludedCaption;
  static String get inclusiveOfDelivery => _l10n.inclusiveOfDelivery;
  static String get proceedToCheckoutButton => _l10n.proceedToCheckoutButton;
  static String get selectAtLeastOneItemError =>
      _l10n.selectAtLeastOneItemError;

  // Checkout Screen
  static String get checkoutTitle => _l10n.checkoutTitle;
  static String get deliveryAddressTitle => _l10n.deliveryAddressTitle;
  static String get primaryHomeAddress => _l10n.primaryHomeAddress;
  static String get recipientInfoSubtitle => _l10n.recipientInfoSubtitle;
  static String get resetToSavedButton => _l10n.resetToSavedButton;
  static String get recipientNameLabel => _l10n.recipientNameLabel;
  static String get recipientPhoneLabel => _l10n.recipientPhoneLabel;
  static String get divisionLabel => _l10n.divisionLabel;
  static String get districtLabel => _l10n.districtLabel;
  static String get upazilaLabel => _l10n.upazilaLabel;
  static String get exactLocationLabel => _l10n.exactLocationLabel;
  static String get exactLocationHint => _l10n.exactLocationHint;
  static String get deliveryNoteLabel => _l10n.deliveryNoteLabel;
  static String get deliveryNoteHint => _l10n.deliveryNoteHint;
  static String get saveAsDefaultProfileInfo => _l10n.saveAsDefaultProfileInfo;
  static String get phoneRequiredError => _l10n.phoneRequiredError;
  static String get exactLocationRequiredError =>
      _l10n.exactLocationRequiredError;
  static String get invalidDeliveryInfoError => _l10n.invalidDeliveryInfoError;
  static String get changeButtonLabel => _l10n.changeButtonLabel;
  static String get editAddressDialogTitle => _l10n.editAddressDialogTitle;
  static String get phoneNumberLabel => _l10n.phoneNumberLabel;
  static String get streetAddressLabel => _l10n.streetAddressLabel;
  static String get saveAddressButton => _l10n.saveAddressButton;
  static String get cancelButtonLabel => _l10n.cancelButtonLabel;
  static String get standardDeliveryBanner => _l10n.standardDeliveryBanner;
  static String get orderItemsTitle => _l10n.orderItemsTitle;
  static String get verifiedVendorBadge => _l10n.verifiedVendorBadge;
  static String get paymentMethodTitle => _l10n.paymentMethodTitle;
  static String get selectPaymentGatewaySubtitle =>
      _l10n.selectPaymentGatewaySubtitle;
  static String get digitalPaymentTitle => _l10n.digitalPaymentTitle;
  static String get digitalPaymentSubtitle => _l10n.digitalPaymentSubtitle;
  static String get codTitle => _l10n.codTitle;
  static String get codSubtitle => _l10n.codSubtitle;
  static String get priceDetailsTitle => _l10n.priceDetailsTitle;
  static String get pricesInBdtLabel => _l10n.pricesInBdtLabel;
  static String get multiVendorDeliveryFeeLabel =>
      _l10n.multiVendorDeliveryFeeLabel;
  static String get platformVoucherDiscountLabel =>
      _l10n.platformVoucherDiscountLabel;
  static String get grandTotalLabel => _l10n.grandTotalLabel;
  static String get vatAndTaxesIncluded => _l10n.vatAndTaxesIncluded;
  static String get totalPayableLabel => _l10n.totalPayableLabel;
  static String get placeOrderButton => _l10n.placeOrderButton;
  static String get orderPlacedSuccessTitle => _l10n.orderPlacedSuccessTitle;
  static String get orderPlacedSuccessSubtitle =>
      _l10n.orderPlacedSuccessSubtitle;
  static String get backToHomeButton => _l10n.backToHomeButton;

  // Favorites / Wishlist Screen
  static String get favoritesTitle => _l10n.favoritesTitle;
  static String get favoritesTooltip => _l10n.favoritesTooltip;
  static String get emptyFavoritesTitle => _l10n.emptyFavoritesTitle;
  static String get emptyFavoritesSubtitle => _l10n.emptyFavoritesSubtitle;
  static String get exploreMarketplaceButton => _l10n.exploreMarketplaceButton;

  // Categories Screen
  static String get browseCategoriesTitle => _l10n.browseCategoriesTitle;
  static String get browseCategoriesSubtitle => _l10n.browseCategoriesSubtitle;
  static String get searchCategoriesHint => _l10n.searchCategoriesHint;
  static String get departmentsSectionTitle => _l10n.departmentsSectionTitle;
  static String get productsInSuffix => _l10n.productsInSuffix;
  static String get allProductsLabel => _l10n.allProductsLabel;
  static String get fromPricePrefix => _l10n.fromPricePrefix;
  static String get emptyCategoryTitle => _l10n.emptyCategoryTitle;
  static String get emptyCategorySubtitle => _l10n.emptyCategorySubtitle;
  static String get browseAllCategoriesButton =>
      _l10n.browseAllCategoriesButton;
  static String get itemsLabel => _l10n.itemsLabel;
  static String get itemLabel => _l10n.itemLabel;

  // Orders Screen
  static String get myOrdersTitle => _l10n.myOrdersTitle;
  static String get myOrdersSubtitle => _l10n.myOrdersSubtitle;
  static String get orderFilterAll => _l10n.orderFilterAll;
  static String get orderFilterActive => _l10n.orderFilterActive;
  static String get orderFilterDelivered => _l10n.orderFilterDelivered;
  static String get orderFilterCancelled => _l10n.orderFilterCancelled;
  static String get orderStatusPending => _l10n.orderStatusPending;
  static String get orderStatusProcessing => _l10n.orderStatusProcessing;
  static String get orderStatusShipped => _l10n.orderStatusShipped;
  static String get orderStatusDelivered => _l10n.orderStatusDelivered;
  static String get orderStatusCancelled => _l10n.orderStatusCancelled;
  static String get trackDeliveryButton => _l10n.trackDeliveryButton;
  static String get cancelOrderButton => _l10n.cancelOrderButton;
  static String get buyAgainButton => _l10n.buyAgainButton;
  static String get emptyOrdersTitle => _l10n.emptyOrdersTitle;
  static String get emptyOrdersSubtitle => _l10n.emptyOrdersSubtitle;
  static String get cancelOrderConfirmTitle => _l10n.cancelOrderConfirmTitle;
  static String get cancelOrderConfirmMessage =>
      _l10n.cancelOrderConfirmMessage;
  static String get keepOrderButton => _l10n.keepOrderButton;
  static String get orderCancelledSuccess => _l10n.orderCancelledSuccess;
  static String get itemsAddedToCartAgain => _l10n.itemsAddedToCartAgain;

  // Track Delivery Screen
  static String get trackDeliveryTitle => _l10n.trackDeliveryTitle;
  static String get orderReferenceLabel => _l10n.orderReferenceLabel;
  static String get orderIdCopiedMessage => _l10n.orderIdCopiedMessage;
  static String get estimatedDeliveryTitle => _l10n.estimatedDeliveryTitle;
  static String get estimatedDeliveryWindow => _l10n.estimatedDeliveryWindow;
  static String get fastTrackBadge => _l10n.fastTrackBadge;
  static String get placedPrefix => _l10n.placedPrefix;
  static String get paymentPrefix => _l10n.paymentPrefix;
  static String get defaultRiderName => _l10n.defaultRiderName;
  static String get defaultRiderSubtitle => _l10n.defaultRiderSubtitle;
  static String get defaultRiderPhone => _l10n.defaultRiderPhone;
  static String get callingRiderMessage => _l10n.callingRiderMessage;
  static String get riderChatNote => _l10n.riderChatNote;
  static String get liveTrackingTitle => _l10n.liveTrackingTitle;
  static String get stepOrderConfirmedTitle => _l10n.stepOrderConfirmedTitle;
  static String get stepPaymentModePrefix => _l10n.stepPaymentModePrefix;
  static String get stepPackedTitle => _l10n.stepPackedTitle;
  static String get stepPackedSubtitle => _l10n.stepPackedSubtitle;
  static String get stepCompletedLabel => _l10n.stepCompletedLabel;
  static String get stepDispatchedTitle => _l10n.stepDispatchedTitle;
  static String get stepDispatchedSubtitle => _l10n.stepDispatchedSubtitle;
  static String get stepHubScanLabel => _l10n.stepHubScanLabel;
  static String get stepOutForDeliveryTitle => _l10n.stepOutForDeliveryTitle;
  static String get stepOutForDeliverySubtitle =>
      _l10n.stepOutForDeliverySubtitle;
  static String get stepInTransitLabel => _l10n.stepInTransitLabel;
  static String get stepCourierLabel => _l10n.stepCourierLabel;
  static String get stepTransitNotePrefix => _l10n.stepTransitNotePrefix;
  static String get stepTransitNoteSuffix => _l10n.stepTransitNoteSuffix;
  static String get stepDeliveredTitle => _l10n.stepDeliveredTitle;
  static String get stepDeliveredSubtitle => _l10n.stepDeliveredSubtitle;
  static String get stepDoneLabel => _l10n.stepDoneLabel;
  static String get stepExpectedTomorrowLabel =>
      _l10n.stepExpectedTomorrowLabel;
  static String get orderDetailsTitle => _l10n.orderDetailsTitle;
  static String get totalAmountPaidLabel => _l10n.totalAmountPaidLabel;
  static String get viewDigitalReceiptButton => _l10n.viewDigitalReceiptButton;
  static String get digitalReceiptTitle => _l10n.digitalReceiptTitle;
  static String get needHelpOrderLink => _l10n.needHelpOrderLink;
  static String get supportMessage => _l10n.supportMessage;
  static String get trackOrderButton => _l10n.trackOrderButton;

  // Order Confirmation & Failed Screens
  static String get orderConfirmationTitle => _l10n.orderConfirmationTitle;
  static String get continueShoppingButton => _l10n.continueShoppingButton;
  static String get confirmationSmsPrefix => _l10n.confirmationSmsPrefix;
  static String get orderStatusHeaderTitle => _l10n.orderStatusHeaderTitle;
  static String get orderFailedTitle => _l10n.orderFailedTitle;
  static String get orderFailedSubtitle => _l10n.orderFailedSubtitle;
  static String get gatewayNotIntegratedMessage =>
      _l10n.gatewayNotIntegratedMessage;
  static String get retryPaymentButton => _l10n.retryPaymentButton;
  static String get backToCartButton => _l10n.backToCartButton;

  // Account & Settings Screen + Switch Account Modal
  static String get verifiedCustomerBadge => _l10n.verifiedCustomerBadge;
  static String get editProfileTitle => _l10n.editProfileTitle;
  static String get saveProfileButton => _l10n.saveProfileButton;
  static String get profileUpdatedSuccess => _l10n.profileUpdatedSuccess;
  static String get addressUpdatedSuccess => _l10n.addressUpdatedSuccess;
  static String get myOrdersSectionTitle => _l10n.myOrdersSectionTitle;
  static String get orderHistoryLink => _l10n.orderHistoryLink;
  static String get toPayLabel => _l10n.toPayLabel;
  static String get toShipLabel => _l10n.toShipLabel;
  static String get toReceiveLabel => _l10n.toReceiveLabel;
  static String get toReviewLabel => _l10n.toReviewLabel;
  static String get activeDeliveryBannerTitle =>
      _l10n.activeDeliveryBannerTitle;
  static String get appPreferencesTitle => _l10n.appPreferencesTitle;
  static String get languageTitle => _l10n.languageTitle;
  static String get languageEnglish => _l10n.languageEnglish;
  static String get languageBangla => _l10n.languageBangla;
  static String get appearanceTitle => _l10n.appearanceTitle;
  static String get lightModeLabel => _l10n.lightModeLabel;
  static String get darkModeLabel => _l10n.darkModeLabel;
  static String get systemModeLabel => _l10n.systemModeLabel;
  static String get homeAddressTag => _l10n.homeAddressTag;
  static String get wishlistAndSavedTitle => _l10n.wishlistAndSavedTitle;
  static String get wishlistAndSavedSubtitle => _l10n.wishlistAndSavedSubtitle;
  static String get savedPaymentMethodsTitle => _l10n.savedPaymentMethodsTitle;
  static String get savedPaymentMethodsSubtitle =>
      _l10n.savedPaymentMethodsSubtitle;
  static String get notificationSettingsTitle =>
      _l10n.notificationSettingsTitle;
  static String get notificationSettingsSubtitle =>
      _l10n.notificationSettingsSubtitle;
  static String get helpSupportTitle => _l10n.helpSupportTitle;
  static String get helpSupportSubtitle => _l10n.helpSupportSubtitle;
  static String get onlineStatusLabel => _l10n.onlineStatusLabel;
  static String get logOutButton => _l10n.logOutButton;
  static String get deleteAccountButton => _l10n.deleteAccountButton;
  static String get featureComingSoonSuffix => _l10n.featureComingSoonSuffix;
  static String get accountCopyright => _l10n.accountCopyright;

  // Switch Account Modal
  static String get switchAccountTitle => _l10n.switchAccountTitle;
  static String get switchAccountSubtitle => _l10n.switchAccountSubtitle;
  static String get activeBadgeLabel => _l10n.activeBadgeLabel;
  static String get switchActionLabel => _l10n.switchActionLabel;
  static String get addAnotherAccountButton => _l10n.addAnotherAccountButton;
  static String get manageProfilesAction => _l10n.manageProfilesAction;
  static String get signOutAllAction => _l10n.signOutAllAction;
  static String get switchedToPrefix => _l10n.switchedToPrefix;

  // Seller Portal Navigation & Chrome
  static String get sellerNavDashboard => _l10n.sellerNavDashboard;
  static String get sellerNavOrders => _l10n.sellerNavOrders;
  static String get sellerNavProducts => _l10n.sellerNavProducts;
  static String get sellerNavShop => _l10n.sellerNavShop;
  static String get sellerPortalSubtitle => _l10n.sellerPortalSubtitle;
  static String get sellerOpenStatusBadge => _l10n.sellerOpenStatusBadge;
  static String get sellerPausedStatusBadge => _l10n.sellerPausedStatusBadge;
  static String get sellerStepOneBadge => _l10n.sellerStepOneBadge;

  // Seller Shop Setup Onboarding
  static String get openSellerShopTitle => _l10n.openSellerShopTitle;
  static String get launchStoreHeadline => _l10n.launchStoreHeadline;
  static String get launchStoreSubtitle => _l10n.launchStoreSubtitle;
  static String get storeIdentityTitle => _l10n.storeIdentityTitle;
  static String get storeCoverBannerLabel => _l10n.storeCoverBannerLabel;
  static String get uploadBannerTitle => _l10n.uploadBannerTitle;
  static String get uploadBannerSubtitle => _l10n.uploadBannerSubtitle;
  static String get shopLogoAvatarLabel => _l10n.shopLogoAvatarLabel;
  static String get logoShortLabel => _l10n.logoShortLabel;
  static String get uploadLogoTitle => _l10n.uploadLogoTitle;
  static String get uploadLogoSubtitle => _l10n.uploadLogoSubtitle;
  static String get logoFileSpecHint => _l10n.logoFileSpecHint;
  static String get selectOneHint => _l10n.selectOneHint;
  static String get chooseFromGalleryLabel => _l10n.chooseFromGalleryLabel;
  static String get takePhotoCameraLabel => _l10n.takePhotoCameraLabel;
  static String get pasteImageUrlLabel => _l10n.pasteImageUrlLabel;
  static String get removeImageLabel => _l10n.removeImageLabel;
  static String get changeImageBadge => _l10n.changeImageBadge;
  static String get uploadingImageLabel => _l10n.uploadingImageLabel;
  static String get imageTooLargeError => _l10n.imageTooLargeError;
  static String get shopDetailsSectionTitle => _l10n.shopDetailsSectionTitle;
  static String get shopNameLabel => _l10n.shopNameLabel;
  static String get shopNameHint => _l10n.shopNameHint;
  static String get shopTaglineLabel => _l10n.shopTaglineLabel;
  static String get shopTaglineHint => _l10n.shopTaglineHint;
  static String get primaryCategoryLabel => _l10n.primaryCategoryLabel;
  static String get businessPhoneLabel => _l10n.businessPhoneLabel;
  static String get pickupAddressLabel => _l10n.pickupAddressLabel;
  static String get pickupAddressNote => _l10n.pickupAddressNote;
  static String get aboutShopLabel => _l10n.aboutShopLabel;
  static String get aboutShopHint => _l10n.aboutShopHint;
  static String get shopVerificationNotice => _l10n.shopVerificationNotice;
  static String get createShopCta => _l10n.createShopCta;
  static String get shopCreatedSuccess => _l10n.shopCreatedSuccess;

  // Seller Dashboard Home
  static String get totalShopBalanceLabel => _l10n.totalShopBalanceLabel;
  static String get thisMonthLabel => _l10n.thisMonthLabel;
  static String get todaySalesLabel => _l10n.todaySalesLabel;
  static String get pendingPayoutLabel => _l10n.pendingPayoutLabel;
  static String get withdrawButton => _l10n.withdrawButton;
  static String get withdrawSuccessMessage => _l10n.withdrawSuccessMessage;
  static String get sellerPendingOrdersKpi => _l10n.sellerPendingOrdersKpi;
  static String get sellerActiveProductsKpi => _l10n.sellerActiveProductsKpi;
  static String get sellerLowStockKpi => _l10n.sellerLowStockKpi;
  static String get sellerCompletedKpi => _l10n.sellerCompletedKpi;
  static String get needsActionLabel => _l10n.needsActionLabel;
  static String get belowThresholdLabel => _l10n.belowThresholdLabel;
  static String get fulfillmentRateLabel => _l10n.fulfillmentRateLabel;
  static String get addProductQuickAction => _l10n.addProductQuickAction;
  static String get viewOrdersQuickAction => _l10n.viewOrdersQuickAction;
  static String get shopProfileQuickAction => _l10n.shopProfileQuickAction;
  static String get recentIncomingOrdersTitle =>
      _l10n.recentIncomingOrdersTitle;
  static String get acceptOrderButton => _l10n.acceptOrderButton;
  static String get rejectOrderButton => _l10n.rejectOrderButton;
  static String get markPackedShipButton => _l10n.markPackedShipButton;

  // Seller Inventory & Product Form
  static String get myProductsTitle => _l10n.myProductsTitle;
  static String get addNewProductTitle => _l10n.addNewProductTitle;
  static String get editProductTitle => _l10n.editProductTitle;
  static String get saveDraftAction => _l10n.saveDraftAction;
  static String get productPhotosTitle => _l10n.productPhotosTitle;
  static String get coverBadge => _l10n.coverBadge;
  static String get addPhotoAction => _l10n.addPhotoAction;
  static String get searchSellerProductsHint => _l10n.searchSellerProductsHint;
  static String get filterActiveLabel => _l10n.filterActiveLabel;
  static String get filterLowStockLabel => _l10n.filterLowStockLabel;
  static String get filterPausedLabel => _l10n.filterPausedLabel;
  static String get restockNowButton => _l10n.restockNowButton;
  static String get addStockButton => _l10n.addStockButton;
  static String get editButton => _l10n.editButton;
  static String get totalInventoryValueLabel => _l10n.totalInventoryValueLabel;
  static String get basicDetailsTitle => _l10n.basicDetailsTitle;
  static String get productTitleLabel => _l10n.productTitleLabel;
  static String get productTitleHint => _l10n.productTitleHint;
  static String get skuCodeLabel => _l10n.skuCodeLabel;
  static String get skuCodeHint => _l10n.skuCodeHint;
  static String get productDescriptionLabel => _l10n.productDescriptionLabel;
  static String get productDescriptionHint => _l10n.productDescriptionHint;
  static String get pricingStockTitle => _l10n.pricingStockTitle;
  static String get sellingPriceLabel => _l10n.sellingPriceLabel;
  static String get originalMrpLabel => _l10n.originalMrpLabel;
  static String get stockQtyLabel => _l10n.stockQtyLabel;
  static String get unitMeasureLabel => _l10n.unitMeasureLabel;
  static String get deliveryListingSettingsTitle =>
      _l10n.deliveryListingSettingsTitle;
  static String get fastDispatchTitle => _l10n.fastDispatchTitle;
  static String get fastDispatchSubtitle => _l10n.fastDispatchSubtitle;
  static String get codToggleTitle => _l10n.codToggleTitle;
  static String get codToggleSubtitle => _l10n.codToggleSubtitle;
  static String get publishLiveTitle => _l10n.publishLiveTitle;
  static String get publishLiveSubtitle => _l10n.publishLiveSubtitle;
  static String get publishProductButton => _l10n.publishProductButton;
  static String get updateProductButton => _l10n.updateProductButton;
  static String get productSavedSuccess => _l10n.productSavedSuccess;
  static String get stockUpdatedMessage => _l10n.stockUpdatedMessage;

  // Seller Orders & Fulfillment
  static String get storeOrdersTitle => _l10n.storeOrdersTitle;
  static String get storeOrdersSubtitle => _l10n.storeOrdersSubtitle;
  static String get orderStatusNewTab => _l10n.orderStatusNewTab;
  static String get courierCutoffBanner => _l10n.courierCutoffBanner;
  static String get orderDetailsLink => _l10n.orderDetailsLink;
  static String get packHandoverButton => _l10n.packHandoverButton;
  static String get fulfillmentStatusTitle => _l10n.fulfillmentStatusTitle;
  static String get stepAcceptedLabel => _l10n.stepAcceptedLabel;
  static String get stepPackingLabel => _l10n.stepPackingLabel;
  static String get stepShippedLabel => _l10n.stepShippedLabel;
  static String get stepDeliveredLabel => _l10n.stepDeliveredLabel;
  static String get customerDetailsTitle => _l10n.customerDetailsTitle;
  static String get customerNotePrefix => _l10n.customerNotePrefix;
  static String get itemsToPackTitle => _l10n.itemsToPackTitle;
  static String get itemCheckedLabel => _l10n.itemCheckedLabel;
  static String get paymentEarningsTitle => _l10n.paymentEarningsTitle;
  static String get marketplaceCommissionLabel =>
      _l10n.marketplaceCommissionLabel;
  static String get netSellerPayoutLabel => _l10n.netSellerPayoutLabel;
  static String get reportIssueButton => _l10n.reportIssueButton;
  static String get markPackedReadyButton => _l10n.markPackedReadyButton;
  static String get markShippedSuccess => _l10n.markShippedSuccess;
  static String get markDeliveredButton => _l10n.markDeliveredButton;

  // Seller Shop Profile & Settings
  static String get shopProfileSettingsTitle => _l10n.shopProfileSettingsTitle;
  static String get verifiedStoreBadge => _l10n.verifiedStoreBadge;
  static String get storeOperationsTitle => _l10n.storeOperationsTitle;
  static String get storeAvailabilityTitle => _l10n.storeAvailabilityTitle;
  static String get acceptingOrdersSubtitle => _l10n.acceptingOrdersSubtitle;
  static String get vacationModeSubtitle => _l10n.vacationModeSubtitle;
  static String get businessHoursTitle => _l10n.businessHoursTitle;
  static String get defaultBusinessHours => _l10n.defaultBusinessHours;
  static String get payoutAccountTitle => _l10n.payoutAccountTitle;
  static String get defaultPayoutAccount => _l10n.defaultPayoutAccount;
  static String get instantOrderAlertsTitle => _l10n.instantOrderAlertsTitle;
  static String get instantOrderAlertsSubtitle =>
      _l10n.instantOrderAlertsSubtitle;
  static String get sellerHelpTitle => _l10n.sellerHelpTitle;
  static String get deleteStoreTitle => _l10n.deleteStoreTitle;
  static String get signOutSellerButton => _l10n.signOutSellerButton;
  static String get editShopInfoTitle => _l10n.editShopInfoTitle;
  static String get manageLabel => _l10n.manageLabel;
}
