import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../home/data/models/product_model.dart';
import '../../data/models/seller_models.dart';
import '../cubit/seller_portal_cubit.dart';
import '../cubit/seller_portal_state.dart';
import '../widgets/seller_image_picker_sheet.dart';

class SellerProductFormPage extends StatefulWidget {
  final SellerProductItem? existingItem;

  const SellerProductFormPage({
    super.key,
    this.existingItem,
  });

  @override
  State<SellerProductFormPage> createState() => _SellerProductFormPageState();
}

class _SellerProductFormPageState extends State<SellerProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _skuCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _mrpCtrl;
  late final TextEditingController _imageUrlCtrl;

  late String _selectedCategory;
  late String _selectedUnit;
  late int _stock;
  late bool _fastDispatch;
  late bool _codAllowed;
  late bool _isActive;
  Uint8List? _pickedImageBytes;
  bool _isUploadingPhoto = false;

  static const _categories = [
    AppConstants.catGroceriesKey,
    AppConstants.catFreshProduceKey,
    AppConstants.catElectronicsKey,
    AppConstants.catFashionKey,
    AppConstants.catHomeKitchenKey,
  ];

  static const _units = [
    '1 kg',
    '500g pack',
    '5 kg pack',
    '1 liter',
    '1 pc',
  ];

  bool get _isEditing => widget.existingItem != null;

  @override
  void initState() {
    super.initState();
    final product = widget.existingItem?.product;
    _titleCtrl = TextEditingController(text: product?.title ?? '');
    _skuCtrl = TextEditingController(text: product?.sku ?? '');
    _descCtrl = TextEditingController(text: product?.description ?? '');
    _priceCtrl = TextEditingController(
      text: product != null ? product.price.toStringAsFixed(0) : '',
    );
    _mrpCtrl = TextEditingController(
      text: product?.strikePrice != null
          ? product!.strikePrice!.toStringAsFixed(0)
          : '',
    );
    _imageUrlCtrl = TextEditingController(
      text: product?.imageUrl ??
          'https://images.unsplash.com/photo-1587049352846-4a222e784d38?w=600&q=80',
    );
    _selectedCategory = product?.categoryName ?? AppConstants.catGroceriesKey;
    _selectedUnit =
        product != null && _units.contains(product.unit)
            ? product.unit
            : _units.first;
    _stock = product?.stock ?? 25;
    _fastDispatch = product?.fastDispatch ?? true;
    _codAllowed = product?.codAllowed ?? true;
    _isActive = widget.existingItem?.isActive ?? true;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _skuCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _mrpCtrl.dispose();
    _imageUrlCtrl.dispose();
    super.dispose();
  }

  int get _discountPreview {
    final price = double.tryParse(_priceCtrl.text.trim()) ?? 0;
    final mrp = double.tryParse(_mrpCtrl.text.trim()) ?? 0;
    if (price <= 0 || mrp <= price) return 0;
    return (((mrp - price) / mrp) * 100).round();
  }

  Future<void> _pickProductPhoto(
    BuildContext context,
    SellerPortalCubit cubit,
  ) async {
    final picked = await showSellerImagePickerSheet(
      context,
      title: AppStrings.productPhotosTitle,
      maxBytes: 5 * 1024 * 1024,
      currentUrl: _imageUrlCtrl.text,
      hasCurrentImage:
          _pickedImageBytes != null || _imageUrlCtrl.text.trim().isNotEmpty,
      maxWidth: 1200,
    );
    if (picked == null || !mounted) return;

    if (picked.removed) {
      setState(() {
        _pickedImageBytes = null;
        _imageUrlCtrl.text = '';
      });
      return;
    }

    if (picked.externalUrl != null) {
      setState(() {
        _pickedImageBytes = null;
        _imageUrlCtrl.text = picked.externalUrl!;
      });
      return;
    }

    final bytes = picked.bytes;
    if (bytes == null) return;

    setState(() {
      _pickedImageBytes = bytes;
      _isUploadingPhoto = true;
    });

    final result = await cubit.uploadProductMedia(
      bytes: bytes,
      fileName: picked.fileName ?? 'product.jpg',
    );

    if (!mounted) return;
    setState(() {
      _isUploadingPhoto = false;
      if (result.hasUrl) {
        _imageUrlCtrl.text = result.publicUrl!;
      }
    });

    if (result.hasError && context.mounted) {
      AppSnackBar.showError(context, result.errorMessage!);
    }
  }

  Future<void> _submitProduct(
    BuildContext context,
    SellerPortalCubit cubit,
  ) async {
    if (_formKey.currentState?.validate() != true) return;
    FocusScope.of(context).unfocus();

    final price = double.tryParse(_priceCtrl.text.trim()) ?? 0;
    final mrp = double.tryParse(_mrpCtrl.text.trim());
    final existing = widget.existingItem?.product;

    final model = ProductModel(
      id: existing?.id ?? '',
      shopId: existing?.shopId ?? '',
      shopName: existing?.shopName ?? '',
      categoryName: _selectedCategory,
      title: _titleCtrl.text.trim(),
      sku: _skuCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      price: price,
      strikePrice: (mrp != null && mrp > price) ? mrp : null,
      stock: _stock,
      unit: _selectedUnit,
      imageUrl: _imageUrlCtrl.text.trim(),
      fastDispatch: _fastDispatch,
      codAllowed: _codAllowed,
    );

    await cubit.saveProduct(model, isActive: _isActive);
    if (!context.mounted) return;
    AppSnackBar.showSuccess(context, AppStrings.productSavedSuccess);
    context.pop();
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
                      // Sticky Top Bar
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.p12,
                          vertical: AppSizes.p10,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          border: Border(
                            bottom: BorderSide(color: colors.border),
                          ),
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
                            Expanded(
                              child: Text(
                                _isEditing
                                    ? AppStrings.editProductTitle
                                    : AppStrings.addNewProductTitle,
                                style: TextStyle(
                                  fontSize: AppSizes.fontBody,
                                  fontWeight: FontWeight.w800,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => AppSnackBar.showSuccess(
                                context,
                                AppStrings.saveDraftAction,
                              ),
                              child: Text(
                                AppStrings.saveDraftAction,
                                style: TextStyle(
                                  fontSize: AppSizes.fontCaption,
                                  fontWeight: FontWeight.w700,
                                  color: colors.primaryText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Form Sections
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(AppSizes.p16),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                // Photos Card
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(AppSizes.p16),
                                  decoration: BoxDecoration(
                                    color: colors.card,
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.radius16,
                                    ),
                                    border: Border.all(color: colors.border),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            AppStrings.productPhotosTitle,
                                            style: TextStyle(
                                              fontSize: AppSizes.fontSmall,
                                              fontWeight: FontWeight.w800,
                                              color: colors.textPrimary,
                                            ),
                                          ),
                                          Text(
                                            '1 / 4',
                                            style: TextStyle(
                                              fontSize: AppSizes.fontXXS,
                                              color: colors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: AppSizes.p12),
                                      Row(
                                        children: [
                                          InkWell(
                                            onTap: _isUploadingPhoto
                                                ? null
                                                : () => _pickProductPhoto(
                                                    context,
                                                    cubit,
                                                  ),
                                            borderRadius: BorderRadius.circular(
                                              AppSizes.radius12,
                                            ),
                                            child: Stack(
                                              children: [
                                                Container(
                                                  width: 74,
                                                  height: 74,
                                                  decoration: BoxDecoration(
                                                    color: colors.surfaceSubtle,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          AppSizes.radius12,
                                                        ),
                                                    border: Border.all(
                                                      color: AppColors.primary,
                                                      width: 1.5,
                                                    ),
                                                  ),
                                                  clipBehavior: Clip.antiAlias,
                                                  child:
                                                      _pickedImageBytes != null
                                                      ? Image.memory(
                                                          _pickedImageBytes!,
                                                          fit: BoxFit.cover,
                                                        )
                                                      : (_imageUrlCtrl
                                                                .text
                                                                .isNotEmpty
                                                            ? Image.network(
                                                                _imageUrlCtrl
                                                                    .text,
                                                                fit: BoxFit
                                                                    .cover,
                                                                errorBuilder:
                                                                    (_, _, _) => Icon(
                                                                      Icons
                                                                          .image_outlined,
                                                                      color: colors
                                                                          .textHint,
                                                                    ),
                                                              )
                                                            : Icon(
                                                                Icons
                                                                    .image_outlined,
                                                                color: colors
                                                                    .textHint,
                                                              )),
                                                ),
                                                if (_isUploadingPhoto)
                                                  Container(
                                                    width: 74,
                                                    height: 74,
                                                    decoration: BoxDecoration(
                                                      color: Colors.black
                                                          .withValues(
                                                            alpha: 0.45,
                                                          ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            AppSizes.radius12,
                                                          ),
                                                    ),
                                                    alignment: Alignment.center,
                                                    child: const SizedBox(
                                                      width: 22,
                                                      height: 22,
                                                      child:
                                                          CircularProgressIndicator(
                                                            strokeWidth: 2,
                                                            color:
                                                                AppColors.white,
                                                          ),
                                                    ),
                                                  ),
                                                Positioned(
                                                  bottom: 4,
                                                  left: 4,
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal:
                                                              AppSizes.p6,
                                                          vertical: AppSizes.p2,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: AppColors.primary,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            AppSizes.radius4,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      AppStrings.coverBadge,
                                                      style: const TextStyle(
                                                        fontSize: 9,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        color: AppColors.white,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: AppSizes.p10),
                                          InkWell(
                                            onTap: _isUploadingPhoto
                                                ? null
                                                : () => _pickProductPhoto(
                                                    context,
                                                    cubit,
                                                  ),
                                            borderRadius: BorderRadius.circular(
                                              AppSizes.radius12,
                                            ),
                                            child: Container(
                                              width: 74,
                                              height: 74,
                                              decoration: BoxDecoration(
                                                color: colors.primarySoftBg,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      AppSizes.radius12,
                                                    ),
                                                border: Border.all(
                                                  color:
                                                      colors.primarySoftBorder,
                                                  width: 1.5,
                                                ),
                                              ),
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons.add_a_photo_outlined,
                                                    size: AppSizes.iconXS,
                                                    color: colors.primary,
                                                  ),
                                                  const SizedBox(
                                                    height: AppSizes.p4,
                                                  ),
                                                  Text(
                                                    AppStrings.addPhotoAction,
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontSize: 9,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: colors.primaryText,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: AppSizes.p16),

                                // Basic Details Card
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(AppSizes.p16),
                                  decoration: BoxDecoration(
                                    color: colors.card,
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.radius16,
                                    ),
                                    border: Border.all(color: colors.border),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        AppStrings.basicDetailsTitle,
                                        style: TextStyle(
                                          fontSize: AppSizes.fontSmall,
                                          fontWeight: FontWeight.w800,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: AppSizes.p12),
                                      _FormInput(
                                        label: AppStrings.productTitleLabel,
                                        hint: AppStrings.productTitleHint,
                                        controller: _titleCtrl,
                                        validator: (val) =>
                                            val == null || val.trim().isEmpty
                                            ? AppStrings.nameRequiredError
                                            : null,
                                      ),
                                      const SizedBox(height: AppSizes.p12),
                                      Text(
                                        AppStrings.primaryCategoryLabel,
                                        style: TextStyle(
                                          fontSize: AppSizes.fontCaption,
                                          fontWeight: FontWeight.w700,
                                          color: colors.textLabel,
                                        ),
                                      ),
                                      const SizedBox(height: AppSizes.p8),
                                      Wrap(
                                        spacing: AppSizes.p8,
                                        runSpacing: AppSizes.p8,
                                        children: _categories.map((cat) {
                                          final selected =
                                              _selectedCategory == cat;
                                          return ChoiceChip(
                                            selected: selected,
                                            label: Text(
                                              AppStrings.localizedCategory(cat),
                                            ),
                                            onSelected: (_) => setState(
                                              () => _selectedCategory = cat,
                                            ),
                                            selectedColor: AppColors.primary,
                                            backgroundColor:
                                                colors.surfaceSubtle,
                                            side: BorderSide(
                                              color: selected
                                                  ? AppColors.primary
                                                  : colors.border,
                                            ),
                                            labelStyle: TextStyle(
                                              fontSize: AppSizes.fontXXS,
                                              fontWeight: FontWeight.w700,
                                              color: selected
                                                  ? AppColors.white
                                                  : colors.textBody,
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                      const SizedBox(height: AppSizes.p12),
                                      _FormInput(
                                        label: AppStrings.skuCodeLabel,
                                        hint: AppStrings.skuCodeHint,
                                        controller: _skuCtrl,
                                      ),
                                      const SizedBox(height: AppSizes.p12),
                                      _FormInput(
                                        label: AppStrings.productDescriptionLabel,
                                        hint: AppStrings.productDescriptionHint,
                                        controller: _descCtrl,
                                        maxLines: 3,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: AppSizes.p16),

                                // Pricing & Stock Card
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(AppSizes.p16),
                                  decoration: BoxDecoration(
                                    color: colors.card,
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.radius16,
                                    ),
                                    border: Border.all(color: colors.border),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            AppStrings.pricingStockTitle,
                                            style: TextStyle(
                                              fontSize: AppSizes.fontSmall,
                                              fontWeight: FontWeight.w800,
                                              color: colors.textPrimary,
                                            ),
                                          ),
                                          if (_discountPreview > 0)
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: AppSizes.p8,
                                                    vertical: AppSizes.p4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: colors.primarySoftBg,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      AppSizes.radiusFull,
                                                    ),
                                              ),
                                              child: Text(
                                                '-$_discountPreview%${AppStrings.offSuffix}',
                                                style: TextStyle(
                                                  fontSize: AppSizes.fontMicro,
                                                  fontWeight: FontWeight.w800,
                                                  color: colors.primaryText,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: AppSizes.p12),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: _FormInput(
                                              label:
                                                  AppStrings.sellingPriceLabel,
                                              hint: '450',
                                              controller: _priceCtrl,
                                              keyboardType:
                                                  TextInputType.number,
                                              onChanged: (_) => setState(() {}),
                                              validator: (val) {
                                                final n = double.tryParse(
                                                  val?.trim() ?? '',
                                                );
                                                if (n == null || n <= 0) {
                                                  return AppStrings
                                                      .nameRequiredError;
                                                }
                                                return null;
                                              },
                                            ),
                                          ),
                                          const SizedBox(width: AppSizes.p12),
                                          Expanded(
                                            child: _FormInput(
                                              label: AppStrings.originalMrpLabel,
                                              hint: '520',
                                              controller: _mrpCtrl,
                                              keyboardType:
                                                  TextInputType.number,
                                              onChanged: (_) => setState(() {}),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: AppSizes.p12),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  AppStrings.stockQtyLabel,
                                                  style: TextStyle(
                                                    fontSize:
                                                        AppSizes.fontCaption,
                                                    fontWeight: FontWeight.w700,
                                                    color: colors.textLabel,
                                                  ),
                                                ),
                                                const SizedBox(
                                                  height: AppSizes.p6,
                                                ),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: AppSizes.p8,
                                                    vertical: AppSizes.p6,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: colors.surfaceSubtle,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          AppSizes.radius12,
                                                        ),
                                                    border: Border.all(
                                                      color: colors.border,
                                                    ),
                                                  ),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      InkWell(
                                                        onTap: () => setState(
                                                          () => _stock =
                                                              (_stock - 1)
                                                                  .clamp(0, 9999),
                                                        ),
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(
                                                                AppSizes.p4,
                                                              ),
                                                          child: Icon(
                                                            Icons
                                                                .remove_rounded,
                                                            size: AppSizes
                                                                .iconXS,
                                                            color:
                                                                colors.textBody,
                                                          ),
                                                        ),
                                                      ),
                                                      Text(
                                                        _stock.toString(),
                                                        style: TextStyle(
                                                          fontSize:
                                                              AppSizes.fontBody,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                          color: colors
                                                              .textPrimary,
                                                        ),
                                                      ),
                                                      InkWell(
                                                        onTap: () => setState(
                                                          () => _stock += 1,
                                                        ),
                                                        child: const Padding(
                                                          padding:
                                                              EdgeInsets.all(
                                                                AppSizes.p4,
                                                              ),
                                                          child: Icon(
                                                            Icons.add_rounded,
                                                            size: AppSizes
                                                                .iconXS,
                                                            color: AppColors
                                                                .primary,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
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
                                                Text(
                                                  AppStrings.unitMeasureLabel,
                                                  style: TextStyle(
                                                    fontSize:
                                                        AppSizes.fontCaption,
                                                    fontWeight: FontWeight.w700,
                                                    color: colors.textLabel,
                                                  ),
                                                ),
                                                const SizedBox(
                                                  height: AppSizes.p6,
                                                ),
                                                DropdownButtonFormField<String>(
                                                  initialValue: _selectedUnit,
                                                  dropdownColor: colors.surface,
                                                  style: TextStyle(
                                                    fontSize:
                                                        AppSizes.fontSmall,
                                                    fontWeight: FontWeight.w600,
                                                    color: colors.textPrimary,
                                                  ),
                                                  decoration: InputDecoration(
                                                    filled: true,
                                                    fillColor:
                                                        colors.surfaceSubtle,
                                                    contentPadding:
                                                        const EdgeInsets
                                                            .symmetric(
                                                          horizontal:
                                                              AppSizes.p12,
                                                          vertical:
                                                              AppSizes.p10,
                                                        ),
                                                    border: OutlineInputBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            AppSizes.radius12,
                                                          ),
                                                      borderSide: BorderSide(
                                                        color: colors.border,
                                                      ),
                                                    ),
                                                  ),
                                                  items: _units
                                                      .map(
                                                        (u) => DropdownMenuItem(
                                                          value: u,
                                                          child: Text(u),
                                                        ),
                                                      )
                                                      .toList(),
                                                  onChanged: (val) {
                                                    if (val != null) {
                                                      setState(
                                                        () => _selectedUnit =
                                                            val,
                                                      );
                                                    }
                                                  },
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: AppSizes.p16),

                                // Delivery & Listing Settings Card
                                Container(
                                  width: double.infinity,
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                      Text(
                                        AppStrings.deliveryListingSettingsTitle,
                                        style: TextStyle(
                                          fontSize: AppSizes.fontSmall,
                                          fontWeight: FontWeight.w800,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: AppSizes.p8),
                                      SwitchListTile.adaptive(
                                        contentPadding: EdgeInsets.zero,
                                        value: _fastDispatch,
                                        onChanged: (v) =>
                                            setState(() => _fastDispatch = v),
                                        activeThumbColor: AppColors.white,
                                        activeTrackColor: AppColors.primary,
                                        title: Text(
                                          AppStrings.fastDispatchTitle,
                                          style: TextStyle(
                                            fontSize: AppSizes.fontCaption,
                                            fontWeight: FontWeight.w700,
                                            color: colors.textHeading,
                                          ),
                                        ),
                                        subtitle: Text(
                                          AppStrings.fastDispatchSubtitle,
                                          style: TextStyle(
                                            fontSize: AppSizes.fontXXS,
                                            color: colors.textSecondary,
                                          ),
                                        ),
                                      ),
                                      SwitchListTile.adaptive(
                                        contentPadding: EdgeInsets.zero,
                                        value: _codAllowed,
                                        onChanged: (v) =>
                                            setState(() => _codAllowed = v),
                                        activeThumbColor: AppColors.white,
                                        activeTrackColor: AppColors.primary,
                                        title: Text(
                                          AppStrings.codToggleTitle,
                                          style: TextStyle(
                                            fontSize: AppSizes.fontCaption,
                                            fontWeight: FontWeight.w700,
                                            color: colors.textHeading,
                                          ),
                                        ),
                                        subtitle: Text(
                                          AppStrings.codToggleSubtitle,
                                          style: TextStyle(
                                            fontSize: AppSizes.fontXXS,
                                            color: colors.textSecondary,
                                          ),
                                        ),
                                      ),
                                      SwitchListTile.adaptive(
                                        contentPadding: EdgeInsets.zero,
                                        value: _isActive,
                                        onChanged: (v) =>
                                            setState(() => _isActive = v),
                                        activeThumbColor: AppColors.white,
                                        activeTrackColor: AppColors.primary,
                                        title: Text(
                                          AppStrings.publishLiveTitle,
                                          style: TextStyle(
                                            fontSize: AppSizes.fontCaption,
                                            fontWeight: FontWeight.w700,
                                            color: colors.textHeading,
                                          ),
                                        ),
                                        subtitle: Text(
                                          AppStrings.publishLiveSubtitle,
                                          style: TextStyle(
                                            fontSize: AppSizes.fontXXS,
                                            color: colors.textSecondary,
                                          ),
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
                    ],
                  ),
                ),
              ),
            ),
            bottomNavigationBar: Container(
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
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => context.pop(),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colors.textLabel,
                              side: BorderSide(color: colors.border),
                              minimumSize: const Size.fromHeight(
                                AppSizes.buttonHeight,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radius12,
                                ),
                              ),
                            ),
                            child: Text(AppStrings.cancelButtonLabel),
                          ),
                        ),
                        const SizedBox(width: AppSizes.p12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            onPressed: (state.isSubmitting || _isUploadingPhoto)
                                ? null
                                : () => _submitProduct(context, cubit),
                            icon: const Icon(Icons.check_circle_outline_rounded),
                            label: Text(
                              _isEditing
                                  ? AppStrings.updateProductButton
                                  : AppStrings.publishProductButton,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.white,
                              elevation: 0,
                              minimumSize: const Size.fromHeight(
                                AppSizes.buttonHeight,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radius12,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FormInput extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;

  const _FormInput({
    required this.label,
    required this.hint,
    required this.controller,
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
        Text(
          label,
          style: TextStyle(
            fontSize: AppSizes.fontCaption,
            fontWeight: FontWeight.w700,
            color: colors.textLabel,
          ),
        ),
        const SizedBox(height: AppSizes.p6),
        TextFormField(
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
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
