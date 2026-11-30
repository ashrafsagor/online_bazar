import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Online Bazar'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Multi-Vendor Commerce'**
  String get appTagline;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'v1.0.0'**
  String get appVersion;

  /// No description provided for @welcomeBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBackTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue to Online Bazar'**
  String get loginSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'ashrafsagor@gmail.com'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'••••••••'**
  String get passwordHint;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @logInButton.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get logInButton;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get orDivider;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @noAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get noAccountPrompt;

  /// No description provided for @signUpLink.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUpLink;

  /// No description provided for @createAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccountTitle;

  /// No description provided for @signUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join Online Bazar in seconds'**
  String get signUpSubtitle;

  /// No description provided for @customerRole.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customerRole;

  /// No description provided for @sellerRole.
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get sellerRole;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullNameLabel;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Ashraf Sagor'**
  String get fullNameHint;

  /// No description provided for @createPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Create password'**
  String get createPasswordHint;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordLabel;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter password'**
  String get confirmPasswordHint;

  /// No description provided for @signUpButton.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUpButton;

  /// No description provided for @alreadyHaveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get alreadyHaveAccountPrompt;

  /// No description provided for @logInLink.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get logInLink;

  /// No description provided for @accountRecoveryLabel.
  ///
  /// In en, this message translates to:
  /// **'Account Recovery'**
  String get accountRecoveryLabel;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your registered email address and we\'ll send you a password reset link.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @registeredEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Registered Email'**
  String get registeredEmailLabel;

  /// No description provided for @recoveryEmailHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a password reset link directly to this email.'**
  String get recoveryEmailHint;

  /// No description provided for @sendRecoveryLink.
  ///
  /// In en, this message translates to:
  /// **'Send Recovery Link'**
  String get sendRecoveryLink;

  /// No description provided for @rememberedPasswordPrompt.
  ///
  /// In en, this message translates to:
  /// **'Remembered your password? '**
  String get rememberedPasswordPrompt;

  /// No description provided for @verificationSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification sent!'**
  String get verificationSentTitle;

  /// No description provided for @verificationSentMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox for the password reset link. Valid for 10 minutes.'**
  String get verificationSentMessage;

  /// No description provided for @nameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name'**
  String get nameRequiredError;

  /// No description provided for @emailRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email address'**
  String get emailRequiredError;

  /// No description provided for @emailInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get emailInvalidError;

  /// No description provided for @passwordRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get passwordRequiredError;

  /// No description provided for @passwordLengthError.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordLengthError;

  /// No description provided for @confirmPasswordRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get confirmPasswordRequiredError;

  /// No description provided for @passwordsDoNotMatchError.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatchError;

  /// No description provided for @supabaseNotInitializedError.
  ///
  /// In en, this message translates to:
  /// **'Supabase is not initialized yet. Please check your internet connection.'**
  String get supabaseNotInitializedError;

  /// No description provided for @unexpectedAuthError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get unexpectedAuthError;

  /// No description provided for @signUpVerificationMessage.
  ///
  /// In en, this message translates to:
  /// **'Account created! Please check your email inbox to verify your account before logging in.'**
  String get signUpVerificationMessage;

  /// No description provided for @signUpSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Account created successfully! Welcome to Online Bazar.'**
  String get signUpSuccessMessage;

  /// No description provided for @loginSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Logged in successfully!'**
  String get loginSuccessMessage;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Online Bazar Home'**
  String get homeTitle;

  /// No description provided for @loggedInAsLabel.
  ///
  /// In en, this message translates to:
  /// **'Logged in as'**
  String get loggedInAsLabel;

  /// No description provided for @roleBadgePrefix.
  ///
  /// In en, this message translates to:
  /// **'Role: '**
  String get roleBadgePrefix;

  /// No description provided for @signOutButton.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOutButton;

  /// No description provided for @searchProductsHint.
  ///
  /// In en, this message translates to:
  /// **'Search products or verified shops...'**
  String get searchProductsHint;

  /// No description provided for @filterOptionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Filter & Sort Options'**
  String get filterOptionsTooltip;

  /// No description provided for @megaSaleBadge.
  ///
  /// In en, this message translates to:
  /// **'MEGA SALE'**
  String get megaSaleBadge;

  /// No description provided for @megaSaleHeadline.
  ///
  /// In en, this message translates to:
  /// **'Multi-Vendor Mega Sale — Up to 35% Off'**
  String get megaSaleHeadline;

  /// No description provided for @exploreDealsButton.
  ///
  /// In en, this message translates to:
  /// **'Explore Deals'**
  String get exploreDealsButton;

  /// No description provided for @categoriesHeader.
  ///
  /// In en, this message translates to:
  /// **'CATEGORIES'**
  String get categoriesHeader;

  /// No description provided for @seeAllLabel.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get seeAllLabel;

  /// No description provided for @catAll.
  ///
  /// In en, this message translates to:
  /// **'All Categories'**
  String get catAll;

  /// No description provided for @catGroceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get catGroceries;

  /// No description provided for @catElectronics.
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get catElectronics;

  /// No description provided for @catFashion.
  ///
  /// In en, this message translates to:
  /// **'Fashion'**
  String get catFashion;

  /// No description provided for @catFreshProduce.
  ///
  /// In en, this message translates to:
  /// **'Fresh Produce'**
  String get catFreshProduce;

  /// No description provided for @catHomeKitchen.
  ///
  /// In en, this message translates to:
  /// **'Home & Kitchen'**
  String get catHomeKitchen;

  /// No description provided for @trendingTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Trending Today'**
  String get trendingTodayTitle;

  /// No description provided for @itemsCountSuffix.
  ///
  /// In en, this message translates to:
  /// **'items'**
  String get itemsCountSuffix;

  /// No description provided for @sortPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get sortPopular;

  /// No description provided for @sortPriceLowHigh.
  ///
  /// In en, this message translates to:
  /// **'Price: Low to High'**
  String get sortPriceLowHigh;

  /// No description provided for @sortPriceHighLow.
  ///
  /// In en, this message translates to:
  /// **'Price: High to Low'**
  String get sortPriceHighLow;

  /// No description provided for @leftInStockSuffix.
  ///
  /// In en, this message translates to:
  /// **'left in stock'**
  String get leftInStockSuffix;

  /// No description provided for @addToCartButton.
  ///
  /// In en, this message translates to:
  /// **'+ Add to Cart'**
  String get addToCartButton;

  /// No description provided for @shortCartButton.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get shortCartButton;

  /// No description provided for @shortBuyButton.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get shortBuyButton;

  /// No description provided for @inCartPrefix.
  ///
  /// In en, this message translates to:
  /// **'In Cart'**
  String get inCartPrefix;

  /// No description provided for @addedToCartMessage.
  ///
  /// In en, this message translates to:
  /// **'added to cart!'**
  String get addedToCartMessage;

  /// No description provided for @addedToFavoritesMessage.
  ///
  /// In en, this message translates to:
  /// **'Added to wishlist'**
  String get addedToFavoritesMessage;

  /// No description provided for @removedFromFavoritesMessage.
  ///
  /// In en, this message translates to:
  /// **'Removed from wishlist'**
  String get removedFromFavoritesMessage;

  /// No description provided for @noProductsFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get noProductsFoundTitle;

  /// No description provided for @noProductsFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try selecting another category or clearing your search filter.'**
  String get noProductsFoundSubtitle;

  /// No description provided for @resetFiltersButton.
  ///
  /// In en, this message translates to:
  /// **'Reset Filters'**
  String get resetFiltersButton;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get navCategories;

  /// No description provided for @navCart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get navCart;

  /// No description provided for @navOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get navOrders;

  /// No description provided for @navAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// No description provided for @productDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Product Details'**
  String get productDetailsTitle;

  /// No description provided for @inStockLabel.
  ///
  /// In en, this message translates to:
  /// **'In Stock'**
  String get inStockLabel;

  /// No description provided for @outOfStockLabel.
  ///
  /// In en, this message translates to:
  /// **'Out of Stock'**
  String get outOfStockLabel;

  /// No description provided for @reviewsSuffix.
  ///
  /// In en, this message translates to:
  /// **'reviews'**
  String get reviewsSuffix;

  /// No description provided for @savePrefix.
  ///
  /// In en, this message translates to:
  /// **'Save '**
  String get savePrefix;

  /// No description provided for @offSuffix.
  ///
  /// In en, this message translates to:
  /// **' OFF'**
  String get offSuffix;

  /// No description provided for @officialPartnerStore.
  ///
  /// In en, this message translates to:
  /// **'Official Partner Store'**
  String get officialPartnerStore;

  /// No description provided for @visitStoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Visit Store'**
  String get visitStoreLabel;

  /// No description provided for @quantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantityLabel;

  /// No description provided for @maxStockPrefix.
  ///
  /// In en, this message translates to:
  /// **'(Max: '**
  String get maxStockPrefix;

  /// No description provided for @maxStockSuffix.
  ///
  /// In en, this message translates to:
  /// **' available in stock)'**
  String get maxStockSuffix;

  /// No description provided for @deliveryAndServiceHeader.
  ///
  /// In en, this message translates to:
  /// **'DELIVERY & SERVICE'**
  String get deliveryAndServiceHeader;

  /// No description provided for @fastDeliveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Fast Delivery (24–48 hrs)'**
  String get fastDeliveryTitle;

  /// No description provided for @standardDeliveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Standard Delivery (2–4 days)'**
  String get standardDeliveryTitle;

  /// No description provided for @defaultDeliveryFee.
  ///
  /// In en, this message translates to:
  /// **'৳60'**
  String get defaultDeliveryFee;

  /// No description provided for @codAndBkashAvailable.
  ///
  /// In en, this message translates to:
  /// **'Cash on Delivery & bKash available'**
  String get codAndBkashAvailable;

  /// No description provided for @onlinePaymentOnly.
  ///
  /// In en, this message translates to:
  /// **'Prepaid via bKash & SSLCommerz'**
  String get onlinePaymentOnly;

  /// No description provided for @easyReturnGuarantee.
  ///
  /// In en, this message translates to:
  /// **'7 Days Easy Return Guarantee'**
  String get easyReturnGuarantee;

  /// No description provided for @specificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Specifications'**
  String get specificationsTitle;

  /// No description provided for @detailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get detailsLabel;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Product Description'**
  String get descriptionLabel;

  /// No description provided for @specCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get specCategoryLabel;

  /// No description provided for @specSkuLabel.
  ///
  /// In en, this message translates to:
  /// **'SKU / Model'**
  String get specSkuLabel;

  /// No description provided for @specPackSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Pack / Unit'**
  String get specPackSizeLabel;

  /// No description provided for @specAvailabilityLabel.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get specAvailabilityLabel;

  /// No description provided for @warrantyBadgeText.
  ///
  /// In en, this message translates to:
  /// **'1-Year Official Brand Warranty included'**
  String get warrantyBadgeText;

  /// No description provided for @authenticGuaranteeText.
  ///
  /// In en, this message translates to:
  /// **'100% Authentic Verified Marketplace Product'**
  String get authenticGuaranteeText;

  /// No description provided for @customerReviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer Reviews'**
  String get customerReviewsTitle;

  /// No description provided for @viewAllLabel.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAllLabel;

  /// No description provided for @verifiedBuyerBadge.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verifiedBuyerBadge;

  /// No description provided for @sampleReviewerName.
  ///
  /// In en, this message translates to:
  /// **'Ashraf Sagor'**
  String get sampleReviewerName;

  /// No description provided for @sampleReviewQuote.
  ///
  /// In en, this message translates to:
  /// **'\"Authentic product and fast packaging! Delivery arrived right on time within 24 hours.\"'**
  String get sampleReviewQuote;

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalLabel;

  /// No description provided for @addToCartLabel.
  ///
  /// In en, this message translates to:
  /// **'Add to Cart'**
  String get addToCartLabel;

  /// No description provided for @buyNowLabel.
  ///
  /// In en, this message translates to:
  /// **'Buy Now'**
  String get buyNowLabel;

  /// No description provided for @addedToCartSuccess.
  ///
  /// In en, this message translates to:
  /// **'Added to cart successfully!'**
  String get addedToCartSuccess;

  /// No description provided for @shareComingSoonMessage.
  ///
  /// In en, this message translates to:
  /// **'Product link copied to share!'**
  String get shareComingSoonMessage;

  /// No description provided for @checkoutNextStepMessage.
  ///
  /// In en, this message translates to:
  /// **'Order confirmation & delivery tracking coming next!'**
  String get checkoutNextStepMessage;

  /// No description provided for @cartTitle.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cartTitle;

  /// No description provided for @clearAllLabel.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAllLabel;

  /// No description provided for @selectAllLabel.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get selectAllLabel;

  /// No description provided for @emptyCartTitle.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get emptyCartTitle;

  /// No description provided for @emptyCartSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse products on the marketplace and add items to your cart.'**
  String get emptyCartSubtitle;

  /// No description provided for @startShoppingButton.
  ///
  /// In en, this message translates to:
  /// **'Browse Products'**
  String get startShoppingButton;

  /// No description provided for @couponHint.
  ///
  /// In en, this message translates to:
  /// **'Enter coupon (e.g. BAZAR100)'**
  String get couponHint;

  /// No description provided for @applyButton.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyButton;

  /// No description provided for @couponAppliedMessage.
  ///
  /// In en, this message translates to:
  /// **'Coupon applied successfully!'**
  String get couponAppliedMessage;

  /// No description provided for @invalidCouponMessage.
  ///
  /// In en, this message translates to:
  /// **'Try BAZAR100 (৳100 off) or BAZARFREE (Free Delivery)'**
  String get invalidCouponMessage;

  /// No description provided for @cartSummaryHeader.
  ///
  /// In en, this message translates to:
  /// **'CART SUMMARY'**
  String get cartSummaryHeader;

  /// No description provided for @itemsSubtotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Items Subtotal'**
  String get itemsSubtotalLabel;

  /// No description provided for @estimatedDeliveryLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated Delivery'**
  String get estimatedDeliveryLabel;

  /// No description provided for @platformVoucherLabel.
  ///
  /// In en, this message translates to:
  /// **'Platform Voucher'**
  String get platformVoucherLabel;

  /// No description provided for @totalAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmountLabel;

  /// No description provided for @vatIncludedCaption.
  ///
  /// In en, this message translates to:
  /// **'VAT & local fees included'**
  String get vatIncludedCaption;

  /// No description provided for @inclusiveOfDelivery.
  ///
  /// In en, this message translates to:
  /// **'Inclusive of delivery'**
  String get inclusiveOfDelivery;

  /// No description provided for @proceedToCheckoutButton.
  ///
  /// In en, this message translates to:
  /// **'Proceed to Checkout'**
  String get proceedToCheckoutButton;

  /// No description provided for @selectAtLeastOneItemError.
  ///
  /// In en, this message translates to:
  /// **'Please select at least one item to checkout.'**
  String get selectAtLeastOneItemError;

  /// No description provided for @checkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkoutTitle;

  /// No description provided for @deliveryAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery Address'**
  String get deliveryAddressTitle;

  /// No description provided for @primaryHomeAddress.
  ///
  /// In en, this message translates to:
  /// **'Primary Home Address'**
  String get primaryHomeAddress;

  /// No description provided for @recipientInfoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm or edit recipient & location for this order'**
  String get recipientInfoSubtitle;

  /// No description provided for @resetToSavedButton.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetToSavedButton;

  /// No description provided for @recipientNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Recipient Name *'**
  String get recipientNameLabel;

  /// No description provided for @recipientPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number *'**
  String get recipientPhoneLabel;

  /// No description provided for @divisionLabel.
  ///
  /// In en, this message translates to:
  /// **'Division *'**
  String get divisionLabel;

  /// No description provided for @districtLabel.
  ///
  /// In en, this message translates to:
  /// **'District *'**
  String get districtLabel;

  /// No description provided for @upazilaLabel.
  ///
  /// In en, this message translates to:
  /// **'Upazila / Thana *'**
  String get upazilaLabel;

  /// No description provided for @exactLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Exact Location (House, Road, Village / Area) *'**
  String get exactLocationLabel;

  /// No description provided for @exactLocationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. House 14, Road 5, Block B, Near Mosque'**
  String get exactLocationHint;

  /// No description provided for @deliveryNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Delivery Note / Landmark (Optional)'**
  String get deliveryNoteLabel;

  /// No description provided for @deliveryNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Call before arrival, 3rd floor'**
  String get deliveryNoteHint;

  /// No description provided for @saveAsDefaultProfileInfo.
  ///
  /// In en, this message translates to:
  /// **'Save updated info to my profile'**
  String get saveAsDefaultProfileInfo;

  /// No description provided for @phoneRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid mobile number'**
  String get phoneRequiredError;

  /// No description provided for @exactLocationRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your exact house, road, or village location'**
  String get exactLocationRequiredError;

  /// No description provided for @invalidDeliveryInfoError.
  ///
  /// In en, this message translates to:
  /// **'Please complete the required delivery details above'**
  String get invalidDeliveryInfoError;

  /// No description provided for @changeButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'CHANGE'**
  String get changeButtonLabel;

  /// No description provided for @editAddressDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Delivery Address'**
  String get editAddressDialogTitle;

  /// No description provided for @phoneNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumberLabel;

  /// No description provided for @streetAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Delivery Address'**
  String get streetAddressLabel;

  /// No description provided for @saveAddressButton.
  ///
  /// In en, this message translates to:
  /// **'Save Address'**
  String get saveAddressButton;

  /// No description provided for @cancelButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButtonLabel;

  /// No description provided for @standardDeliveryBanner.
  ///
  /// In en, this message translates to:
  /// **'Standard Delivery (24–48 hrs across Dhaka)'**
  String get standardDeliveryBanner;

  /// No description provided for @orderItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Items'**
  String get orderItemsTitle;

  /// No description provided for @verifiedVendorBadge.
  ///
  /// In en, this message translates to:
  /// **'Verified Vendor'**
  String get verifiedVendorBadge;

  /// No description provided for @paymentMethodTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentMethodTitle;

  /// No description provided for @selectPaymentGatewaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select payment gateway'**
  String get selectPaymentGatewaySubtitle;

  /// No description provided for @digitalPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Digital Payment / Mobile Banking & Cards'**
  String get digitalPaymentTitle;

  /// No description provided for @digitalPaymentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pay securely via bKash, Nagad, Rocket, or Debit/Credit Cards'**
  String get digitalPaymentSubtitle;

  /// No description provided for @codTitle.
  ///
  /// In en, this message translates to:
  /// **'Cash on Delivery (COD)'**
  String get codTitle;

  /// No description provided for @codSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pay with cash directly to the courier upon delivery at your doorstep.'**
  String get codSubtitle;

  /// No description provided for @priceDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Price Details'**
  String get priceDetailsTitle;

  /// No description provided for @pricesInBdtLabel.
  ///
  /// In en, this message translates to:
  /// **'All prices in BDT (৳)'**
  String get pricesInBdtLabel;

  /// No description provided for @multiVendorDeliveryFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Multi-Vendor Delivery Fee'**
  String get multiVendorDeliveryFeeLabel;

  /// No description provided for @platformVoucherDiscountLabel.
  ///
  /// In en, this message translates to:
  /// **'Platform Voucher Discount'**
  String get platformVoucherDiscountLabel;

  /// No description provided for @grandTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Grand Total'**
  String get grandTotalLabel;

  /// No description provided for @vatAndTaxesIncluded.
  ///
  /// In en, this message translates to:
  /// **'VAT & Taxes included'**
  String get vatAndTaxesIncluded;

  /// No description provided for @totalPayableLabel.
  ///
  /// In en, this message translates to:
  /// **'TOTAL PAYABLE'**
  String get totalPayableLabel;

  /// No description provided for @placeOrderButton.
  ///
  /// In en, this message translates to:
  /// **'Place Order'**
  String get placeOrderButton;

  /// No description provided for @orderPlacedSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Placed Successfully!'**
  String get orderPlacedSuccessTitle;

  /// No description provided for @orderPlacedSuccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Thank you for shopping with Online Bazar. Your order is now being processed.'**
  String get orderPlacedSuccessSubtitle;

  /// No description provided for @backToHomeButton.
  ///
  /// In en, this message translates to:
  /// **'Back to Marketplace'**
  String get backToHomeButton;

  /// No description provided for @favoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'My Wishlist'**
  String get favoritesTitle;

  /// No description provided for @favoritesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get favoritesTooltip;

  /// No description provided for @emptyFavoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your wishlist is empty'**
  String get emptyFavoritesTitle;

  /// No description provided for @emptyFavoritesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart icon on any product to save it here for later.'**
  String get emptyFavoritesSubtitle;

  /// No description provided for @exploreMarketplaceButton.
  ///
  /// In en, this message translates to:
  /// **'Explore Marketplace'**
  String get exploreMarketplaceButton;

  /// No description provided for @browseCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get browseCategoriesTitle;

  /// No description provided for @browseCategoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Explore departments from verified vendors'**
  String get browseCategoriesSubtitle;

  /// No description provided for @searchCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Search categories or products...'**
  String get searchCategoriesHint;

  /// No description provided for @departmentsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'ALL DEPARTMENTS'**
  String get departmentsSectionTitle;

  /// No description provided for @productsInSuffix.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get productsInSuffix;

  /// No description provided for @allProductsLabel.
  ///
  /// In en, this message translates to:
  /// **'All Products'**
  String get allProductsLabel;

  /// No description provided for @fromPricePrefix.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fromPricePrefix;

  /// No description provided for @emptyCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'No products in this category yet'**
  String get emptyCategoryTitle;

  /// No description provided for @emptyCategorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try another department or clear your search filter.'**
  String get emptyCategorySubtitle;

  /// No description provided for @browseAllCategoriesButton.
  ///
  /// In en, this message translates to:
  /// **'Browse All Categories'**
  String get browseAllCategoriesButton;

  /// No description provided for @itemsLabel.
  ///
  /// In en, this message translates to:
  /// **'items'**
  String get itemsLabel;

  /// No description provided for @itemLabel.
  ///
  /// In en, this message translates to:
  /// **'item'**
  String get itemLabel;

  /// No description provided for @myOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get myOrdersTitle;

  /// No description provided for @myOrdersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track shipments & view order history'**
  String get myOrdersSubtitle;

  /// No description provided for @orderFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get orderFilterAll;

  /// No description provided for @orderFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get orderFilterActive;

  /// No description provided for @orderFilterDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get orderFilterDelivered;

  /// No description provided for @orderFilterCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get orderFilterCancelled;

  /// No description provided for @orderStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get orderStatusPending;

  /// No description provided for @orderStatusProcessing.
  ///
  /// In en, this message translates to:
  /// **'Packed & Processing'**
  String get orderStatusProcessing;

  /// No description provided for @orderStatusShipped.
  ///
  /// In en, this message translates to:
  /// **'On the Way'**
  String get orderStatusShipped;

  /// No description provided for @orderStatusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get orderStatusDelivered;

  /// No description provided for @orderStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get orderStatusCancelled;

  /// No description provided for @trackDeliveryButton.
  ///
  /// In en, this message translates to:
  /// **'Track Delivery'**
  String get trackDeliveryButton;

  /// No description provided for @cancelOrderButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel Order'**
  String get cancelOrderButton;

  /// No description provided for @buyAgainButton.
  ///
  /// In en, this message translates to:
  /// **'Buy Again'**
  String get buyAgainButton;

  /// No description provided for @emptyOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'No orders found'**
  String get emptyOrdersTitle;

  /// No description provided for @emptyOrdersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When you place an order, you can track delivery status and view receipts here.'**
  String get emptyOrdersSubtitle;

  /// No description provided for @cancelOrderConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this order?'**
  String get cancelOrderConfirmTitle;

  /// No description provided for @cancelOrderConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This order has not shipped yet. Are you sure you want to cancel it?'**
  String get cancelOrderConfirmMessage;

  /// No description provided for @keepOrderButton.
  ///
  /// In en, this message translates to:
  /// **'Keep Order'**
  String get keepOrderButton;

  /// No description provided for @orderCancelledSuccess.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled successfully.'**
  String get orderCancelledSuccess;

  /// No description provided for @itemsAddedToCartAgain.
  ///
  /// In en, this message translates to:
  /// **'Items added back to your cart.'**
  String get itemsAddedToCartAgain;

  /// No description provided for @trackDeliveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Track Delivery'**
  String get trackDeliveryTitle;

  /// No description provided for @orderReferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'ORDER REFERENCE'**
  String get orderReferenceLabel;

  /// No description provided for @orderIdCopiedMessage.
  ///
  /// In en, this message translates to:
  /// **'Order ID copied to clipboard.'**
  String get orderIdCopiedMessage;

  /// No description provided for @estimatedDeliveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Estimated Delivery'**
  String get estimatedDeliveryTitle;

  /// No description provided for @estimatedDeliveryWindow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow • By 6:00 PM'**
  String get estimatedDeliveryWindow;

  /// No description provided for @fastTrackBadge.
  ///
  /// In en, this message translates to:
  /// **'Fast Track'**
  String get fastTrackBadge;

  /// No description provided for @placedPrefix.
  ///
  /// In en, this message translates to:
  /// **'Placed:'**
  String get placedPrefix;

  /// No description provided for @paymentPrefix.
  ///
  /// In en, this message translates to:
  /// **'Payment:'**
  String get paymentPrefix;

  /// No description provided for @defaultRiderName.
  ///
  /// In en, this message translates to:
  /// **'Rashed Karim'**
  String get defaultRiderName;

  /// No description provided for @defaultRiderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Express Courier Partner • Dhaka'**
  String get defaultRiderSubtitle;

  /// No description provided for @defaultRiderPhone.
  ///
  /// In en, this message translates to:
  /// **'01700-000000'**
  String get defaultRiderPhone;

  /// No description provided for @callingRiderMessage.
  ///
  /// In en, this message translates to:
  /// **'Calling rider'**
  String get callingRiderMessage;

  /// No description provided for @riderChatNote.
  ///
  /// In en, this message translates to:
  /// **'Rider Rashed Karim is en route with your package.'**
  String get riderChatNote;

  /// No description provided for @liveTrackingTitle.
  ///
  /// In en, this message translates to:
  /// **'Live Tracking'**
  String get liveTrackingTitle;

  /// No description provided for @stepOrderConfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Confirmed'**
  String get stepOrderConfirmedTitle;

  /// No description provided for @stepPaymentModePrefix.
  ///
  /// In en, this message translates to:
  /// **'Payment mode:'**
  String get stepPaymentModePrefix;

  /// No description provided for @stepPackedTitle.
  ///
  /// In en, this message translates to:
  /// **'Packed by Vendors'**
  String get stepPackedTitle;

  /// No description provided for @stepPackedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Quality check & sealed by verified sellers'**
  String get stepPackedSubtitle;

  /// No description provided for @stepCompletedLabel.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get stepCompletedLabel;

  /// No description provided for @stepDispatchedTitle.
  ///
  /// In en, this message translates to:
  /// **'Dispatched to Hub'**
  String get stepDispatchedTitle;

  /// No description provided for @stepDispatchedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Arrived at Dhaka Central Sort Facility'**
  String get stepDispatchedSubtitle;

  /// No description provided for @stepHubScanLabel.
  ///
  /// In en, this message translates to:
  /// **'Hub Scan'**
  String get stepHubScanLabel;

  /// No description provided for @stepOutForDeliveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Out for Delivery'**
  String get stepOutForDeliveryTitle;

  /// No description provided for @stepOutForDeliverySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Dhaka Central Route • Rider assigned'**
  String get stepOutForDeliverySubtitle;

  /// No description provided for @stepInTransitLabel.
  ///
  /// In en, this message translates to:
  /// **'In Transit'**
  String get stepInTransitLabel;

  /// No description provided for @stepCourierLabel.
  ///
  /// In en, this message translates to:
  /// **'Courier'**
  String get stepCourierLabel;

  /// No description provided for @stepTransitNotePrefix.
  ///
  /// In en, this message translates to:
  /// **'Estimated arrival at'**
  String get stepTransitNotePrefix;

  /// No description provided for @stepTransitNoteSuffix.
  ///
  /// In en, this message translates to:
  /// **'in ~45 mins'**
  String get stepTransitNoteSuffix;

  /// No description provided for @stepDeliveredTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get stepDeliveredTitle;

  /// No description provided for @stepDeliveredSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Recipient handover & confirmation'**
  String get stepDeliveredSubtitle;

  /// No description provided for @stepDoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get stepDoneLabel;

  /// No description provided for @stepExpectedTomorrowLabel.
  ///
  /// In en, this message translates to:
  /// **'Expected Tomorrow'**
  String get stepExpectedTomorrowLabel;

  /// No description provided for @orderDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Details'**
  String get orderDetailsTitle;

  /// No description provided for @totalAmountPaidLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmountPaidLabel;

  /// No description provided for @viewDigitalReceiptButton.
  ///
  /// In en, this message translates to:
  /// **'View Digital Receipt'**
  String get viewDigitalReceiptButton;

  /// No description provided for @digitalReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Digital Receipt'**
  String get digitalReceiptTitle;

  /// No description provided for @needHelpOrderLink.
  ///
  /// In en, this message translates to:
  /// **'Need help with this order?'**
  String get needHelpOrderLink;

  /// No description provided for @supportMessage.
  ///
  /// In en, this message translates to:
  /// **'Support team notified. We will contact you shortly.'**
  String get supportMessage;

  /// No description provided for @trackOrderButton.
  ///
  /// In en, this message translates to:
  /// **'Track Order'**
  String get trackOrderButton;

  /// No description provided for @orderConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Confirmation'**
  String get orderConfirmationTitle;

  /// No description provided for @continueShoppingButton.
  ///
  /// In en, this message translates to:
  /// **'Continue Shopping'**
  String get continueShoppingButton;

  /// No description provided for @confirmationSmsPrefix.
  ///
  /// In en, this message translates to:
  /// **'Thank you for shopping with Online Bazar. Confirmation sent to'**
  String get confirmationSmsPrefix;

  /// No description provided for @orderStatusHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Status'**
  String get orderStatusHeaderTitle;

  /// No description provided for @orderFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment & Order Failed'**
  String get orderFailedTitle;

  /// No description provided for @orderFailedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We could not process your payment yet. Please try again, choose Cash on Delivery (COD), or return to your cart.'**
  String get orderFailedSubtitle;

  /// No description provided for @gatewayNotIntegratedMessage.
  ///
  /// In en, this message translates to:
  /// **'Online payment gateway (SSLCommerz) is not integrated yet. Please select Cash on Delivery (COD) to complete your order now.'**
  String get gatewayNotIntegratedMessage;

  /// No description provided for @retryPaymentButton.
  ///
  /// In en, this message translates to:
  /// **'Retry Payment'**
  String get retryPaymentButton;

  /// No description provided for @backToCartButton.
  ///
  /// In en, this message translates to:
  /// **'Back to Cart'**
  String get backToCartButton;

  /// No description provided for @verifiedCustomerBadge.
  ///
  /// In en, this message translates to:
  /// **'Verified Customer'**
  String get verifiedCustomerBadge;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfileTitle;

  /// No description provided for @saveProfileButton.
  ///
  /// In en, this message translates to:
  /// **'Save Profile'**
  String get saveProfileButton;

  /// No description provided for @profileUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully.'**
  String get profileUpdatedSuccess;

  /// No description provided for @addressUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Delivery address updated successfully.'**
  String get addressUpdatedSuccess;

  /// No description provided for @myOrdersSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get myOrdersSectionTitle;

  /// No description provided for @orderHistoryLink.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get orderHistoryLink;

  /// No description provided for @toPayLabel.
  ///
  /// In en, this message translates to:
  /// **'To Pay'**
  String get toPayLabel;

  /// No description provided for @toShipLabel.
  ///
  /// In en, this message translates to:
  /// **'To Ship'**
  String get toShipLabel;

  /// No description provided for @toReceiveLabel.
  ///
  /// In en, this message translates to:
  /// **'To Receive'**
  String get toReceiveLabel;

  /// No description provided for @toReviewLabel.
  ///
  /// In en, this message translates to:
  /// **'To Review'**
  String get toReviewLabel;

  /// No description provided for @activeDeliveryBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery update • Tap to track live'**
  String get activeDeliveryBannerTitle;

  /// No description provided for @appPreferencesTitle.
  ///
  /// In en, this message translates to:
  /// **'App Preferences'**
  String get appPreferencesTitle;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageBangla.
  ///
  /// In en, this message translates to:
  /// **'বাংলা'**
  String get languageBangla;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @lightModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get lightModeLabel;

  /// No description provided for @darkModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkModeLabel;

  /// No description provided for @systemModeLabel.
  ///
  /// In en, this message translates to:
  /// **'System Mode'**
  String get systemModeLabel;

  /// No description provided for @homeAddressTag.
  ///
  /// In en, this message translates to:
  /// **'HOME'**
  String get homeAddressTag;

  /// No description provided for @wishlistAndSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Wishlist & Saved Items'**
  String get wishlistAndSavedTitle;

  /// No description provided for @wishlistAndSavedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Items saved for later purchase'**
  String get wishlistAndSavedSubtitle;

  /// No description provided for @savedPaymentMethodsTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved Payment Methods'**
  String get savedPaymentMethodsTitle;

  /// No description provided for @savedPaymentMethodsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'bKash, Nagad & SSLCommerz'**
  String get savedPaymentMethodsSubtitle;

  /// No description provided for @notificationSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification Settings'**
  String get notificationSettingsTitle;

  /// No description provided for @notificationSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Order updates, flash deals & SMS alerts'**
  String get notificationSettingsSubtitle;

  /// No description provided for @helpSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & Customer Support'**
  String get helpSupportTitle;

  /// No description provided for @helpSupportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'24/7 Live Chat • Helpline 16247'**
  String get helpSupportSubtitle;

  /// No description provided for @onlineStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get onlineStatusLabel;

  /// No description provided for @logOutButton.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logOutButton;

  /// No description provided for @deleteAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccountButton;

  /// No description provided for @featureComingSoonSuffix.
  ///
  /// In en, this message translates to:
  /// **'feature will be added soon.'**
  String get featureComingSoonSuffix;

  /// No description provided for @accountCopyright.
  ///
  /// In en, this message translates to:
  /// **'© 2025 Online Bazar. All rights reserved.'**
  String get accountCopyright;

  /// No description provided for @switchAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch Account'**
  String get switchAccountTitle;

  /// No description provided for @switchAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Switch between your profiles'**
  String get switchAccountSubtitle;

  /// No description provided for @activeBadgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeBadgeLabel;

  /// No description provided for @switchActionLabel.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get switchActionLabel;

  /// No description provided for @addAnotherAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Add another account'**
  String get addAnotherAccountButton;

  /// No description provided for @manageProfilesAction.
  ///
  /// In en, this message translates to:
  /// **'Manage profiles'**
  String get manageProfilesAction;

  /// No description provided for @signOutAllAction.
  ///
  /// In en, this message translates to:
  /// **'Sign out all'**
  String get signOutAllAction;

  /// No description provided for @switchedToPrefix.
  ///
  /// In en, this message translates to:
  /// **'Switched to'**
  String get switchedToPrefix;

  /// No description provided for @sellerNavDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get sellerNavDashboard;

  /// No description provided for @sellerNavOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get sellerNavOrders;

  /// No description provided for @sellerNavProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get sellerNavProducts;

  /// No description provided for @sellerNavShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get sellerNavShop;

  /// No description provided for @sellerPortalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Seller Portal'**
  String get sellerPortalSubtitle;

  /// No description provided for @sellerOpenStatusBadge.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get sellerOpenStatusBadge;

  /// No description provided for @sellerPausedStatusBadge.
  ///
  /// In en, this message translates to:
  /// **'Vacation'**
  String get sellerPausedStatusBadge;

  /// No description provided for @sellerStepOneBadge.
  ///
  /// In en, this message translates to:
  /// **'Step 1 of 1'**
  String get sellerStepOneBadge;

  /// No description provided for @openSellerShopTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Your Seller Shop'**
  String get openSellerShopTitle;

  /// No description provided for @launchStoreHeadline.
  ///
  /// In en, this message translates to:
  /// **'Launch Your Store on Online Bazar'**
  String get launchStoreHeadline;

  /// No description provided for @launchStoreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your shop identity, pickup address, and start selling to thousands of customers.'**
  String get launchStoreSubtitle;

  /// No description provided for @storeIdentityTitle.
  ///
  /// In en, this message translates to:
  /// **'Store Identity & Branding'**
  String get storeIdentityTitle;

  /// No description provided for @storeCoverBannerLabel.
  ///
  /// In en, this message translates to:
  /// **'Store Cover Banner'**
  String get storeCoverBannerLabel;

  /// No description provided for @uploadBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload Store Banner 16:9'**
  String get uploadBannerTitle;

  /// No description provided for @uploadBannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Recommended 1200×675px PNG or JPG'**
  String get uploadBannerSubtitle;

  /// No description provided for @shopLogoAvatarLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop Logo / Avatar'**
  String get shopLogoAvatarLabel;

  /// No description provided for @logoShortLabel.
  ///
  /// In en, this message translates to:
  /// **'Logo'**
  String get logoShortLabel;

  /// No description provided for @uploadLogoTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload Square Shop Logo'**
  String get uploadLogoTitle;

  /// No description provided for @uploadLogoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'500×500px recommended for shop avatar.'**
  String get uploadLogoSubtitle;

  /// No description provided for @logoFileSpecHint.
  ///
  /// In en, this message translates to:
  /// **'PNG, SVG or JPEG up to 3MB'**
  String get logoFileSpecHint;

  /// No description provided for @selectOneHint.
  ///
  /// In en, this message translates to:
  /// **'Select one'**
  String get selectOneHint;

  /// No description provided for @chooseFromGalleryLabel.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGalleryLabel;

  /// No description provided for @takePhotoCameraLabel.
  ///
  /// In en, this message translates to:
  /// **'Take Photo with Camera'**
  String get takePhotoCameraLabel;

  /// No description provided for @pasteImageUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Paste Image URL'**
  String get pasteImageUrlLabel;

  /// No description provided for @removeImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Remove Image'**
  String get removeImageLabel;

  /// No description provided for @changeImageBadge.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeImageBadge;

  /// No description provided for @uploadingImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get uploadingImageLabel;

  /// No description provided for @imageTooLargeError.
  ///
  /// In en, this message translates to:
  /// **'Image size exceeds the allowed limit (max 3MB for logo, 5MB for banner).'**
  String get imageTooLargeError;

  /// No description provided for @shopDetailsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop Details & Contact'**
  String get shopDetailsSectionTitle;

  /// No description provided for @shopNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop Name *'**
  String get shopNameLabel;

  /// No description provided for @shopNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Fresh Valley Agro'**
  String get shopNameHint;

  /// No description provided for @shopTaglineLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop Title / Tagline'**
  String get shopTaglineLabel;

  /// No description provided for @shopTaglineHint.
  ///
  /// In en, this message translates to:
  /// **'Farm-fresh groceries & organic essentials'**
  String get shopTaglineHint;

  /// No description provided for @primaryCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Primary Category *'**
  String get primaryCategoryLabel;

  /// No description provided for @businessPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Business Phone Number *'**
  String get businessPhoneLabel;

  /// No description provided for @pickupAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop & Pickup Address *'**
  String get pickupAddressLabel;

  /// No description provided for @pickupAddressNote.
  ///
  /// In en, this message translates to:
  /// **'Used by our courier partners for daily order pickup.'**
  String get pickupAddressNote;

  /// No description provided for @aboutShopLabel.
  ///
  /// In en, this message translates to:
  /// **'About Your Shop (Optional)'**
  String get aboutShopLabel;

  /// No description provided for @aboutShopHint.
  ///
  /// In en, this message translates to:
  /// **'Describe your specialty, sourcing, and delivery policy...'**
  String get aboutShopHint;

  /// No description provided for @shopVerificationNotice.
  ///
  /// In en, this message translates to:
  /// **'Stores go live immediately after verification. Credentials are validated within 2–4 hours.'**
  String get shopVerificationNotice;

  /// No description provided for @createShopCta.
  ///
  /// In en, this message translates to:
  /// **'Create Shop & Go to Dashboard'**
  String get createShopCta;

  /// No description provided for @shopCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your shop is now live on Online Bazar!'**
  String get shopCreatedSuccess;

  /// No description provided for @totalShopBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Shop Balance'**
  String get totalShopBalanceLabel;

  /// No description provided for @thisMonthLabel.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get thisMonthLabel;

  /// No description provided for @todaySalesLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todaySalesLabel;

  /// No description provided for @pendingPayoutLabel.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pendingPayoutLabel;

  /// No description provided for @withdrawButton.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdrawButton;

  /// No description provided for @withdrawSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal request submitted to bKash Merchant!'**
  String get withdrawSuccessMessage;

  /// No description provided for @sellerPendingOrdersKpi.
  ///
  /// In en, this message translates to:
  /// **'Pending Orders'**
  String get sellerPendingOrdersKpi;

  /// No description provided for @sellerActiveProductsKpi.
  ///
  /// In en, this message translates to:
  /// **'Active Products'**
  String get sellerActiveProductsKpi;

  /// No description provided for @sellerLowStockKpi.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Alert'**
  String get sellerLowStockKpi;

  /// No description provided for @sellerCompletedKpi.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get sellerCompletedKpi;

  /// No description provided for @needsActionLabel.
  ///
  /// In en, this message translates to:
  /// **'Needs action'**
  String get needsActionLabel;

  /// No description provided for @belowThresholdLabel.
  ///
  /// In en, this message translates to:
  /// **'Below 20 units'**
  String get belowThresholdLabel;

  /// No description provided for @fulfillmentRateLabel.
  ///
  /// In en, this message translates to:
  /// **'98.6% rate'**
  String get fulfillmentRateLabel;

  /// No description provided for @addProductQuickAction.
  ///
  /// In en, this message translates to:
  /// **'+ Add Product'**
  String get addProductQuickAction;

  /// No description provided for @viewOrdersQuickAction.
  ///
  /// In en, this message translates to:
  /// **'View Orders'**
  String get viewOrdersQuickAction;

  /// No description provided for @shopProfileQuickAction.
  ///
  /// In en, this message translates to:
  /// **'Shop Profile'**
  String get shopProfileQuickAction;

  /// No description provided for @recentIncomingOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent Incoming Orders'**
  String get recentIncomingOrdersTitle;

  /// No description provided for @acceptOrderButton.
  ///
  /// In en, this message translates to:
  /// **'Accept Order'**
  String get acceptOrderButton;

  /// No description provided for @rejectOrderButton.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get rejectOrderButton;

  /// No description provided for @markPackedShipButton.
  ///
  /// In en, this message translates to:
  /// **'Mark Packed & Ship'**
  String get markPackedShipButton;

  /// No description provided for @myProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Products'**
  String get myProductsTitle;

  /// No description provided for @addNewProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Add New Product'**
  String get addNewProductTitle;

  /// No description provided for @editProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Product'**
  String get editProductTitle;

  /// No description provided for @saveDraftAction.
  ///
  /// In en, this message translates to:
  /// **'Save Draft'**
  String get saveDraftAction;

  /// No description provided for @productPhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'Product Photos'**
  String get productPhotosTitle;

  /// No description provided for @coverBadge.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get coverBadge;

  /// No description provided for @addPhotoAction.
  ///
  /// In en, this message translates to:
  /// **'Add Photo'**
  String get addPhotoAction;

  /// No description provided for @searchSellerProductsHint.
  ///
  /// In en, this message translates to:
  /// **'Search product name or SKU...'**
  String get searchSellerProductsHint;

  /// No description provided for @filterActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get filterActiveLabel;

  /// No description provided for @filterLowStockLabel.
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get filterLowStockLabel;

  /// No description provided for @filterPausedLabel.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get filterPausedLabel;

  /// No description provided for @restockNowButton.
  ///
  /// In en, this message translates to:
  /// **'Restock Now'**
  String get restockNowButton;

  /// No description provided for @addStockButton.
  ///
  /// In en, this message translates to:
  /// **'+ Add Stock'**
  String get addStockButton;

  /// No description provided for @editButton.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editButton;

  /// No description provided for @totalInventoryValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Inventory Value'**
  String get totalInventoryValueLabel;

  /// No description provided for @basicDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Basic Details'**
  String get basicDetailsTitle;

  /// No description provided for @productTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Product Title *'**
  String get productTitleLabel;

  /// No description provided for @productTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Organic Sundarban Honey (500g)'**
  String get productTitleHint;

  /// No description provided for @skuCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'SKU Code'**
  String get skuCodeLabel;

  /// No description provided for @skuCodeHint.
  ///
  /// In en, this message translates to:
  /// **'OB-GRO-108'**
  String get skuCodeHint;

  /// No description provided for @productDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Product Description'**
  String get productDescriptionLabel;

  /// No description provided for @productDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe quality, origin, weight, and storage tips...'**
  String get productDescriptionHint;

  /// No description provided for @pricingStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Pricing & Stock'**
  String get pricingStockTitle;

  /// No description provided for @sellingPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Selling Price (৳) *'**
  String get sellingPriceLabel;

  /// No description provided for @originalMrpLabel.
  ///
  /// In en, this message translates to:
  /// **'Original MRP (৳)'**
  String get originalMrpLabel;

  /// No description provided for @stockQtyLabel.
  ///
  /// In en, this message translates to:
  /// **'Stock Quantity *'**
  String get stockQtyLabel;

  /// No description provided for @unitMeasureLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit *'**
  String get unitMeasureLabel;

  /// No description provided for @deliveryListingSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery & Listing Settings'**
  String get deliveryListingSettingsTitle;

  /// No description provided for @fastDispatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Fast Dispatch (24h)'**
  String get fastDispatchTitle;

  /// No description provided for @fastDispatchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Priority shipping badge for customers'**
  String get fastDispatchSubtitle;

  /// No description provided for @codToggleTitle.
  ///
  /// In en, this message translates to:
  /// **'Cash on Delivery (COD)'**
  String get codToggleTitle;

  /// No description provided for @codToggleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow buyers to pay upon delivery'**
  String get codToggleSubtitle;

  /// No description provided for @publishLiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Publish Product Live'**
  String get publishLiveTitle;

  /// No description provided for @publishLiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Visible on Online Bazar immediately'**
  String get publishLiveSubtitle;

  /// No description provided for @publishProductButton.
  ///
  /// In en, this message translates to:
  /// **'Publish Product'**
  String get publishProductButton;

  /// No description provided for @updateProductButton.
  ///
  /// In en, this message translates to:
  /// **'Save Product Changes'**
  String get updateProductButton;

  /// No description provided for @productSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Product saved to your store catalog!'**
  String get productSavedSuccess;

  /// No description provided for @stockUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Stock updated successfully.'**
  String get stockUpdatedMessage;

  /// No description provided for @storeOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Store Orders'**
  String get storeOrdersTitle;

  /// No description provided for @storeOrdersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track & fulfill customer orders'**
  String get storeOrdersSubtitle;

  /// No description provided for @orderStatusNewTab.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get orderStatusNewTab;

  /// No description provided for @courierCutoffBanner.
  ///
  /// In en, this message translates to:
  /// **'Dhaka Hub Express Cut-off: 4:30 PM'**
  String get courierCutoffBanner;

  /// No description provided for @orderDetailsLink.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get orderDetailsLink;

  /// No description provided for @packHandoverButton.
  ///
  /// In en, this message translates to:
  /// **'Pack & Handover'**
  String get packHandoverButton;

  /// No description provided for @fulfillmentStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Fulfillment Status'**
  String get fulfillmentStatusTitle;

  /// No description provided for @stepAcceptedLabel.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get stepAcceptedLabel;

  /// No description provided for @stepPackingLabel.
  ///
  /// In en, this message translates to:
  /// **'Packing'**
  String get stepPackingLabel;

  /// No description provided for @stepShippedLabel.
  ///
  /// In en, this message translates to:
  /// **'Shipped'**
  String get stepShippedLabel;

  /// No description provided for @stepDeliveredLabel.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get stepDeliveredLabel;

  /// No description provided for @customerDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer Details'**
  String get customerDetailsTitle;

  /// No description provided for @customerNotePrefix.
  ///
  /// In en, this message translates to:
  /// **'Note:'**
  String get customerNotePrefix;

  /// No description provided for @itemsToPackTitle.
  ///
  /// In en, this message translates to:
  /// **'Items to Pack'**
  String get itemsToPackTitle;

  /// No description provided for @itemCheckedLabel.
  ///
  /// In en, this message translates to:
  /// **'Checked & Packed'**
  String get itemCheckedLabel;

  /// No description provided for @paymentEarningsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment & Seller Earnings'**
  String get paymentEarningsTitle;

  /// No description provided for @marketplaceCommissionLabel.
  ///
  /// In en, this message translates to:
  /// **'Marketplace Fee (5%)'**
  String get marketplaceCommissionLabel;

  /// No description provided for @netSellerPayoutLabel.
  ///
  /// In en, this message translates to:
  /// **'Net Seller Payout'**
  String get netSellerPayoutLabel;

  /// No description provided for @reportIssueButton.
  ///
  /// In en, this message translates to:
  /// **'Report Issue'**
  String get reportIssueButton;

  /// No description provided for @markPackedReadyButton.
  ///
  /// In en, this message translates to:
  /// **'Mark Packed & Ready for Rider'**
  String get markPackedReadyButton;

  /// No description provided for @markShippedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Order marked packed & handed to rider!'**
  String get markShippedSuccess;

  /// No description provided for @markDeliveredButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm Delivered'**
  String get markDeliveredButton;

  /// No description provided for @shopProfileSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop Profile & Settings'**
  String get shopProfileSettingsTitle;

  /// No description provided for @verifiedStoreBadge.
  ///
  /// In en, this message translates to:
  /// **'Verified Store'**
  String get verifiedStoreBadge;

  /// No description provided for @storeOperationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Store Operations'**
  String get storeOperationsTitle;

  /// No description provided for @storeAvailabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Store Availability'**
  String get storeAvailabilityTitle;

  /// No description provided for @acceptingOrdersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Customers can place new orders'**
  String get acceptingOrdersSubtitle;

  /// No description provided for @vacationModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Store paused (Vacation mode)'**
  String get vacationModeSubtitle;

  /// No description provided for @businessHoursTitle.
  ///
  /// In en, this message translates to:
  /// **'Business Hours'**
  String get businessHoursTitle;

  /// No description provided for @defaultBusinessHours.
  ///
  /// In en, this message translates to:
  /// **'Daily • 9:00 AM – 10:00 PM'**
  String get defaultBusinessHours;

  /// No description provided for @payoutAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Payout Account'**
  String get payoutAccountTitle;

  /// No description provided for @defaultPayoutAccount.
  ///
  /// In en, this message translates to:
  /// **'bKash Merchant • 01712-***678'**
  String get defaultPayoutAccount;

  /// No description provided for @instantOrderAlertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Instant New Order Sound'**
  String get instantOrderAlertsTitle;

  /// No description provided for @instantOrderAlertsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Play alert when new orders arrive'**
  String get instantOrderAlertsSubtitle;

  /// No description provided for @sellerHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Seller Help Center & Commission Policy'**
  String get sellerHelpTitle;

  /// No description provided for @deleteStoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate / Delete Store'**
  String get deleteStoreTitle;

  /// No description provided for @signOutSellerButton.
  ///
  /// In en, this message translates to:
  /// **'Log Out of Seller Account'**
  String get signOutSellerButton;

  /// No description provided for @editShopInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Shop Details'**
  String get editShopInfoTitle;

  /// No description provided for @manageLabel.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manageLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
