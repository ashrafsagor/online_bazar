class AppConstants {
  AppConstants._();

  // Environment Config Keys
  static const String envFileName = '.env';
  static const String envSupabaseUrlKey = 'SUPABASE_URL';
  static const String envSupabaseAnonKey = 'SUPABASE_ANON_KEY';
  static const String placeholderSupabaseUrl = 'YOUR_SUPABASE_URL_HERE';
  static const String placeholderSupabaseAnonKey =
      'YOUR_SUPABASE_ANON_KEY_HERE';

  // Supabase OAuth / Deep Link Redirect URI
  static const String supabaseRedirectUrl =
      'io.supabase.onlinebazar://login-callback';

  // User Metadata Keys
  static const String metaFullNameKey = 'full_name';
  static const String metaRoleKey = 'role';

  // Supabase Database Table & Column Names
  static const String profilesTable = 'profiles';
  static const String shopsTable = 'shops';
  static const String productsTable = 'products';
  static const String favoritesTable = 'favorites';
  static const String cartItemsTable = 'cart_items';
  static const String categoriesTable = 'categories';
  static const String ordersTable = 'orders';
  static const String orderItemsTable = 'order_items';
  static const String productImagesBucket = 'product-images';
  static const String colId = 'id';
  static const String colUserId = 'user_id';
  static const String colOwnerId = 'owner_id';
  static const String colSellerId = 'seller_id';
  static const String colLogoUrl = 'logo_url';
  static const String colBannerUrl = 'banner_url';
  static const String colTagline = 'tagline';
  static const String colPrimaryCategory = 'primary_category';
  static const String colProductId = 'product_id';
  static const String colQuantity = 'quantity';
  static const String colIsActive = 'is_active';
  static const String colCreatedAt = 'created_at';
  static const String colShopId = 'shop_id';
  static const String colShopName = 'shop_name';
  static const String colVendorCode = 'vendor_code';
  static const String colLocation = 'location';
  static const String colIsVerified = 'is_verified';
  static const String colCategoryId = 'category_id';
  static const String colCategoryName = 'category_name';
  static const String colTitle = 'title';
  static const String colSku = 'sku';
  static const String colDescription = 'description';
  static const String colPrice = 'price';
  static const String colStrikePrice = 'strike_price';
  static const String colStock = 'stock';
  static const String colUnit = 'unit';
  static const String colImageUrl = 'image_url';
  static const String colRating = 'rating';
  static const String colReviewCount = 'review_count';
  static const String colFastDispatch = 'fast_dispatch';
  static const String colCodAllowed = 'cod_allowed';
  static const String colIsFeatured = 'is_featured';
  static const String colEmail = 'email';
  static const String colFullName = 'full_name';
  static const String colPhone = 'phone';
  static const String colAddress = 'address';
  static const String colOrderNumber = 'order_number';
  static const String colBuyerId = 'buyer_id';
  static const String colSubtotal = 'subtotal';
  static const String colDeliveryFee = 'delivery_fee';
  static const String colDiscount = 'discount';
  static const String colTotalAmount = 'total_amount';
  static const String colPaymentMethod = 'payment_method';
  static const String colPaymentStatus = 'payment_status';
  static const String colStatus = 'status';
  static const String colDeliveryAddress = 'delivery_address';
  static const String colRecipientName = 'recipient_name';
  static const String colRecipientPhone = 'recipient_phone';
  static const String colNotes = 'notes';
  static const String colOrderId = 'order_id';
  static const String colName = 'name';
  static const String colSlug = 'slug';
  static const String colIconName = 'icon_name';
  static const String colSortOrder = 'sort_order';
  static const String colProductTitle = 'product_title';
  static const String colProductImage = 'product_image';
  static const String colUnitPrice = 'unit_price';
  static const String colLineTotal = 'line_total';
  static const String colUpdatedAt = 'updated_at';
  static const String colIsBlocked = 'is_blocked';
  static const String colBlockReason = 'block_reason';

  // Marketplace Rules & Defaults
  static const String currencySymbol = '৳';
  static const int lowStockThreshold = 20;
  static const int defaultUnreadNotifications = 3;
  static const double standardDeliveryFee = 60.0;
  static const double voucherBazar100Discount = 100.0;
  static const String voucherCodeBazar100 = 'BAZAR100';
  static const String voucherCodeBazarFree = 'BAZARFREE';
  static const String paymentMethodCod = 'COD';
  static const String paymentMethodSslCommerz = 'SSLCommerz';
  static const String defaultDeliveryAddress =
      'House 14, Road 5, Dhanmondi, Dhaka 1209, Bangladesh';
  static const String defaultCustomerPhone = '01700000000';

  // Canonical Category & Language Keys
  static const String catAllKey = 'All Categories';
  static const String catGroceriesKey = 'Groceries';
  static const String catElectronicsKey = 'Electronics';
  static const String catFashionKey = 'Fashion';
  static const String catFreshProduceKey = 'Fresh Produce';
  static const String catHomeKitchenKey = 'Home & Kitchen';
  static const String langCodeEn = 'en';
  static const String langCodeBn = 'bn';
  static const String roleCustomer = 'customer';
  static const String roleSeller = 'seller';

  // Seller Defaults
  static const String defaultShopName = 'Fresh Valley Agro';
  static const String defaultShopTagline =
      'Farm-fresh groceries & organic essentials';
  static const String defaultShopLocation =
      'Shop 12, Krishi Market, Mohammadpur, Dhaka 1207';
  static const String defaultShopPhone = '+880 1712-345678';
  static const double defaultPlatformFeeRate = 0.05;

  // Validation Rules
  static const int minPasswordLength = 6;

  // Durations
  static const int splashDurationInSeconds = 1;
  static const Duration splashDuration = Duration(milliseconds: 1200);
  static const Duration splashAnimationDuration = Duration(milliseconds: 900);
  static const Duration initTimeoutDuration = Duration(seconds: 4);

  // App Metadata
  static const String appName = 'Online Bazar';
  static const String appTagline = 'Everyday Essentials, Delivered';
  static const String appVersion = 'VERSION 1.0';
}
