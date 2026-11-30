import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../checkout/data/models/checkout_models.dart';
import '../../../home/data/models/product_model.dart';
import '../../../home/data/repositories/home_repository.dart';
import '../../../home/presentation/widgets/product_card.dart';
import 'product_details_page.dart';

class StoreProductsArgs {
  final String shopId;
  final String shopName;

  const StoreProductsArgs({
    required this.shopId,
    required this.shopName,
  });
}

class StoreProductsPage extends StatefulWidget {
  final StoreProductsArgs args;

  const StoreProductsPage({super.key, required this.args});

  @override
  State<StoreProductsPage> createState() => _StoreProductsPageState();
}

class _StoreProductsPageState extends State<StoreProductsPage> {
  final HomeRepository _homeRepository = HomeRepository();
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  List<ProductModel> _storeProducts = const [];
  Set<String> _favoriteIds = {};
  Map<String, int> _cartQuantities = {};
  String _searchQuery = '';

  String _shopTagline = '';
  String _shopLocation = 'Dhaka, Bangladesh';
  String _shopLogoUrl = '';
  String _shopBannerUrl = '';
  double _shopRating = 4.9;

  @override
  void initState() {
    super.initState();
    _loadStoreData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _totalCartCount =>
      _cartQuantities.values.fold<int>(0, (sum, q) => sum + q);

  String get _shopInitials {
    final parts = widget.args.shopName
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'OB';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  Future<void> _loadStoreData() async {
    setState(() => _isLoading = true);

    final results = await Future.wait<dynamic>([
      _homeRepository.fetchProducts(),
      _homeRepository.fetchFavoriteIds(),
      _homeRepository.fetchCartQuantities(),
      _fetchShopMetadata(),
    ]);

    if (!mounted) return;

    final allProducts = results[0] as List<ProductModel>;
    final favs = results[1] as Set<String>;
    final cart = results[2] as Map<String, int>;
    final shopMeta = results[3] as Map<String, dynamic>?;

    final targetId = widget.args.shopId.trim();
    final targetName = widget.args.shopName.trim().toLowerCase();

    final matched = allProducts.where((p) {
      if (targetId.isNotEmpty && p.shopId == targetId) return true;
      return p.shopName.trim().toLowerCase() == targetName;
    }).toList();

    if (shopMeta != null) {
      final desc =
          (shopMeta[AppConstants.colDescription] as String?)?.trim() ?? '';
      final tag = (shopMeta[AppConstants.colTagline] as String?)?.trim() ?? '';
      final loc = (shopMeta[AppConstants.colLocation] as String?)?.trim() ?? '';
      _shopTagline = tag.isNotEmpty ? tag : desc;
      if (loc.isNotEmpty) _shopLocation = loc;
      _shopLogoUrl =
          (shopMeta[AppConstants.colLogoUrl] as String?)?.trim() ?? '';
      _shopBannerUrl =
          (shopMeta[AppConstants.colBannerUrl] as String?)?.trim() ?? '';
      final rawRating = shopMeta[AppConstants.colRating];
      if (rawRating is num) _shopRating = rawRating.toDouble();
    }

    setState(() {
      _storeProducts = matched;
      _favoriteIds = favs;
      _cartQuantities = cart;
      _isLoading = false;
    });
  }

  Future<Map<String, dynamic>?> _fetchShopMetadata() async {
    if (!SupabaseConfig.isInitialized) return null;
    try {
      final shopId = widget.args.shopId.trim();
      if (RegExp(r'^[0-9a-fA-F-]{36}$').hasMatch(shopId)) {
        final byId = await SupabaseConfig.client
            .from(AppConstants.shopsTable)
            .select()
            .eq(AppConstants.colId, shopId)
            .maybeSingle();
        if (byId != null) return byId;
      }
      return await SupabaseConfig.client
          .from(AppConstants.shopsTable)
          .select()
          .ilike(AppConstants.colName, widget.args.shopName.trim())
          .maybeSingle();
    } catch (_) {
      return null;
    }
  }

  Future<void> _toggleFavorite(ProductModel product) async {
    final wasFav = _favoriteIds.contains(product.id);
    setState(() {
      if (wasFav) {
        _favoriteIds.remove(product.id);
      } else {
        _favoriteIds.add(product.id);
      }
    });
    await _homeRepository.toggleFavorite(
      productId: product.id,
      isCurrentlyFavorite: wasFav,
    );
  }

  Future<void> _addToCart(ProductModel product) async {
    if (product.stock <= 0) return;
    await _homeRepository.addQuantityToCart(
      productId: product.id,
      quantityToAdd: 1,
      maxStock: product.stock,
    );
    final latestCart = await _homeRepository.fetchCartQuantities();
    if (!mounted) return;
    setState(() => _cartQuantities = latestCart);
    AppSnackBar.showSuccess(context, AppStrings.addedToCartMessage);
  }

  List<ProductModel> get _filteredProducts {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _storeProducts;
    return _storeProducts.where((p) {
      return p.title.toLowerCase().contains(q) ||
          p.categoryName.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    AppStrings.of(context);
    final colors = context.colors;
    final visibleProducts = _filteredProducts;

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
                // Top Bar
                Container(
                  height: AppSizes.detailsAppBarHeight,
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.p12),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    border: Border(bottom: BorderSide(color: colors.border)),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => context.pop(),
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          color: colors.textLabel,
                        ),
                      ),
                      const SizedBox(width: AppSizes.p4),
                      Expanded(
                        child: Text(
                          widget.args.shopName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: AppSizes.fontBody,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          IconButton(
                            onPressed: () async {
                              await context.push(AppRoutes.cart);
                              if (mounted) _loadStoreData();
                            },
                            icon: Icon(
                              Icons.shopping_bag_outlined,
                              color: colors.textLabel,
                            ),
                          ),
                          if (_totalCartCount > 0)
                            Positioned(
                              top: 6,
                              right: 6,
                              child: Container(
                                constraints: const BoxConstraints(
                                  minWidth: AppSizes.notificationBadgeSize,
                                  minHeight: AppSizes.notificationBadgeSize,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                alignment: Alignment.center,
                                decoration: const BoxDecoration(
                                  color: AppColors.secondary,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  _totalCartCount.toString(),
                                  style: const TextStyle(
                                    fontSize: AppSizes.fontMicro,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        )
                      : RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: _loadStoreData,
                          child: CustomScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            slivers: [
                              SliverPadding(
                                padding: const EdgeInsets.fromLTRB(
                                  AppSizes.p16,
                                  AppSizes.p12,
                                  AppSizes.p16,
                                  AppSizes.p12,
                                ),
                                sliver: SliverList(
                                  delegate: SliverChildListDelegate([
                                    // Storefront Hero Card
                                    Container(
                                      decoration: BoxDecoration(
                                        color: colors.card,
                                        borderRadius: BorderRadius.circular(
                                          AppSizes.radius16,
                                        ),
                                        border: Border.all(
                                          color: colors.border,
                                        ),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(
                                            height: 92,
                                            width: double.infinity,
                                            child: _shopBannerUrl.isNotEmpty
                                                ? Image.network(
                                                    _shopBannerUrl,
                                                    fit: BoxFit.cover,
                                                    errorBuilder: (_, _, _) =>
                                                        Container(
                                                          decoration:
                                                              const BoxDecoration(
                                                                gradient: AppColors
                                                                    .promoBannerGradient,
                                                              ),
                                                        ),
                                                  )
                                                : Container(
                                                    decoration:
                                                        const BoxDecoration(
                                                          gradient: AppColors
                                                              .promoBannerGradient,
                                                        ),
                                                  ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(
                                              AppSizes.p16,
                                            ),
                                            child: Row(
                                              children: [
                                                Container(
                                                  width: 52,
                                                  height: 52,
                                                  decoration: BoxDecoration(
                                                    color: colors.primarySoftBg,
                                                    shape: BoxShape.circle,
                                                    border: Border.all(
                                                      color: colors
                                                          .primarySoftBorder,
                                                      width: 2,
                                                    ),
                                                  ),
                                                  clipBehavior: Clip.antiAlias,
                                                  alignment: Alignment.center,
                                                  child: _shopLogoUrl.isNotEmpty
                                                      ? Image.network(
                                                          _shopLogoUrl,
                                                          width: 52,
                                                          height: 52,
                                                          fit: BoxFit.cover,
                                                          errorBuilder:
                                                              (_, _, _) => Text(
                                                                _shopInitials,
                                                                style: TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w800,
                                                                  color: colors
                                                                      .primaryText,
                                                                ),
                                                              ),
                                                        )
                                                      : Text(
                                                          _shopInitials,
                                                          style: TextStyle(
                                                            fontSize: AppSizes
                                                                .fontBody,
                                                            fontWeight:
                                                                FontWeight.w800,
                                                            color: colors
                                                                .primaryText,
                                                          ),
                                                        ),
                                                ),
                                                const SizedBox(
                                                  width: AppSizes.p12,
                                                ),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          Flexible(
                                                            child: Text(
                                                              widget
                                                                  .args
                                                                  .shopName,
                                                              maxLines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style: TextStyle(
                                                                fontSize: AppSizes
                                                                    .fontBody,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w800,
                                                                color: colors
                                                                    .textPrimary,
                                                              ),
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            width: AppSizes.p4,
                                                          ),
                                                          const Icon(
                                                            Icons
                                                                .verified_rounded,
                                                            size: AppSizes.p16,
                                                            color: AppColors
                                                                .primary,
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 3),
                                                      Text(
                                                        _shopTagline.isNotEmpty
                                                            ? _shopTagline
                                                            : AppStrings
                                                                  .officialPartnerStore,
                                                        maxLines: 2,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          fontSize: AppSizes
                                                              .fontCaption,
                                                          color: colors
                                                              .textSecondary,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 6),
                                                      Row(
                                                        children: [
                                                          Icon(
                                                            Icons
                                                                .location_on_outlined,
                                                            size: 13,
                                                            color:
                                                                colors.textHint,
                                                          ),
                                                          const SizedBox(
                                                            width: 3,
                                                          ),
                                                          Flexible(
                                                            child: Text(
                                                              _shopLocation,
                                                              maxLines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style: TextStyle(
                                                                fontSize: AppSizes
                                                                    .fontXXS,
                                                                color: colors
                                                                    .textHint,
                                                              ),
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            width: AppSizes.p10,
                                                          ),
                                                          const Icon(
                                                            Icons.star_rounded,
                                                            size: 14,
                                                            color: AppColors
                                                                .secondary,
                                                          ),
                                                          const SizedBox(
                                                            width: 2,
                                                          ),
                                                          Text(
                                                            _shopRating
                                                                .toStringAsFixed(
                                                                  1,
                                                                ),
                                                            style: TextStyle(
                                                              fontSize: AppSizes
                                                                  .fontXXS,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              color: colors
                                                                  .amberText,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            width: AppSizes.p10,
                                                          ),
                                                          Text(
                                                            '${_storeProducts.length} ${AppStrings.itemsCountSuffix}',
                                                            style: TextStyle(
                                                              fontSize: AppSizes
                                                                  .fontXXS,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              color: colors
                                                                  .primaryText,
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
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: AppSizes.p12),

                                    // Search within Store
                                    TextField(
                                      controller: _searchController,
                                      onChanged: (v) =>
                                          setState(() => _searchQuery = v),
                                      style: TextStyle(
                                        fontSize: AppSizes.fontSmall,
                                        color: colors.textPrimary,
                                      ),
                                      decoration: InputDecoration(
                                        hintText:
                                            'Search inside ${widget.args.shopName}...',
                                        hintStyle: TextStyle(
                                          fontSize: AppSizes.fontCaption,
                                          color: colors.textHint,
                                        ),
                                        prefixIcon: Icon(
                                          Icons.search_rounded,
                                          size: AppSizes.iconSmall,
                                          color: colors.textHint,
                                        ),
                                        suffixIcon: _searchQuery.isNotEmpty
                                            ? IconButton(
                                                onPressed: () {
                                                  _searchController.clear();
                                                  setState(
                                                    () => _searchQuery = '',
                                                  );
                                                },
                                                icon: Icon(
                                                  Icons.close_rounded,
                                                  size: 18,
                                                  color: colors.textHint,
                                                ),
                                              )
                                            : null,
                                        filled: true,
                                        fillColor: colors.surface,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: AppSizes.p12,
                                              vertical: AppSizes.p10,
                                            ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            AppSizes.radius12,
                                          ),
                                          borderSide: BorderSide(
                                            color: colors.border,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            AppSizes.radius12,
                                          ),
                                          borderSide: BorderSide(
                                            color: colors.border,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            AppSizes.radius12,
                                          ),
                                          borderSide: const BorderSide(
                                            color: AppColors.primary,
                                            width: 1.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ]),
                                ),
                              ),
                              if (visibleProducts.isEmpty)
                                SliverFillRemaining(
                                  hasScrollBody: false,
                                  child: Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(
                                        AppSizes.p24,
                                      ),
                                      child: Text(
                                        AppStrings.noProductsFoundTitle,
                                        style: TextStyle(
                                          fontSize: AppSizes.fontSmall,
                                          fontWeight: FontWeight.w600,
                                          color: colors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              else
                                SliverPadding(
                                  padding: const EdgeInsets.fromLTRB(
                                    AppSizes.p16,
                                    0,
                                    AppSizes.p16,
                                    AppSizes.p24,
                                  ),
                                  sliver: SliverGrid(
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 2,
                                          mainAxisSpacing: AppSizes.p12,
                                          crossAxisSpacing: AppSizes.p12,
                                          childAspectRatio:
                                              AppSizes.productGridAspectRatio,
                                        ),
                                    delegate: SliverChildBuilderDelegate((
                                      context,
                                      index,
                                    ) {
                                      final item = visibleProducts[index];
                                      return ProductCard(
                                        product: item,
                                        isFavorite: _favoriteIds.contains(
                                          item.id,
                                        ),
                                        cartQuantity:
                                            _cartQuantities[item.id] ?? 0,
                                        onFavoriteTap: () =>
                                            _toggleFavorite(item),
                                        onAddToCartTap: () => _addToCart(item),
                                        onBuyNowTap: () async {
                                          if (item.stock <= 0) return;
                                          await context.push(
                                            AppRoutes.checkout,
                                            extra: CheckoutArgs(
                                              items: [
                                                CheckoutItem(
                                                  product: item,
                                                  quantity: 1,
                                                ),
                                              ],
                                              isFromCart: false,
                                            ),
                                          );
                                          if (mounted) _loadStoreData();
                                        },
                                        onCardTap: () async {
                                          await context.push(
                                            AppRoutes.productDetails,
                                            extra: ProductDetailsArgs(
                                              product: item,
                                              isFavorite: _favoriteIds.contains(
                                                item.id,
                                              ),
                                              initialCartCount: _totalCartCount,
                                            ),
                                          );
                                          if (mounted) _loadStoreData();
                                        },
                                      );
                                    }, childCount: visibleProducts.length),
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
    );
  }
}
