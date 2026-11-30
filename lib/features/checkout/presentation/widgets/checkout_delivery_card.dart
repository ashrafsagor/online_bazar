import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/bd_locations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../data/models/checkout_models.dart';

class CheckoutDeliveryCard extends StatefulWidget {
  final CustomerAddressModel address;
  final int addressRevision;
  final bool canReset;
  final ValueChanged<CustomerAddressModel> onChanged;
  final VoidCallback onResetTap;

  const CheckoutDeliveryCard({
    super.key,
    required this.address,
    required this.addressRevision,
    required this.canReset,
    required this.onChanged,
    required this.onResetTap,
  });

  @override
  State<CheckoutDeliveryCard> createState() => _CheckoutDeliveryCardState();
}

class _CheckoutDeliveryCardState extends State<CheckoutDeliveryCard> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _exactLocationCtrl;
  late final TextEditingController _noteCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.address.fullName);
    _phoneCtrl = TextEditingController(text: widget.address.phone);
    _exactLocationCtrl = TextEditingController(
      text: widget.address.exactLocation,
    );
    _noteCtrl = TextEditingController(text: widget.address.deliveryNote);
  }

  @override
  void didUpdateWidget(covariant CheckoutDeliveryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.addressRevision != widget.addressRevision) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _syncController(_nameCtrl, widget.address.fullName);
        _syncController(_phoneCtrl, widget.address.phone);
        _syncController(_exactLocationCtrl, widget.address.exactLocation);
        _syncController(_noteCtrl, widget.address.deliveryNote);
      });
    }
  }

  void _syncController(TextEditingController ctrl, String nextValue) {
    if (ctrl.text != nextValue) {
      ctrl.value = TextEditingValue(
        text: nextValue,
        selection: TextSelection.collapsed(offset: nextValue.length),
      );
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _exactLocationCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _emitUpdate({
    String? fullName,
    String? phone,
    String? division,
    String? district,
    String? upazila,
    String? exactLocation,
    String? deliveryNote,
    bool? saveToProfile,
  }) {
    widget.onChanged(
      widget.address.copyWith(
        fullName: fullName ?? _nameCtrl.text,
        phone: phone ?? _phoneCtrl.text,
        division: division ?? widget.address.division,
        district: district ?? widget.address.district,
        upazila: upazila ?? widget.address.upazila,
        exactLocation: exactLocation ?? _exactLocationCtrl.text,
        deliveryNote: deliveryNote ?? _noteCtrl.text,
        saveToProfile: saveToProfile ?? widget.address.saveToProfile,
      ),
    );
  }

  InputDecoration _fieldDecoration(
    AppThemeColors colors, {
    String? hintText,
    IconData? prefixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        fontSize: AppSizes.fontCaption,
        color: colors.textHint,
      ),
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, size: AppSizes.iconXS, color: colors.textHint)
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
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radius12),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radius12),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final divisions = BdLocations.divisions;
    final safeDivision = divisions.contains(widget.address.division)
        ? widget.address.division
        : BdLocations.defaultDivision;

    final districts = BdLocations.districtsFor(safeDivision);
    final safeDistrict = districts.contains(widget.address.district)
        ? widget.address.district
        : districts.first;

    final upazilas = BdLocations.upazilasFor(safeDivision, safeDistrict);
    final safeUpazila = upazilas.contains(widget.address.upazila)
        ? widget.address.upazila
        : upazilas.first;

    final previewAddress = BdLocations.formatAddress(
      division: safeDivision,
      district: safeDistrict,
      upazila: safeUpazila,
      exactLocation: widget.address.exactLocation,
    );

    return Container(
      padding: const EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppSizes.radius16),
        border: context.isDarkMode ? Border.all(color: colors.border) : null,
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.03),
            blurRadius: AppSizes.p8,
            offset: const Offset(0, AppSizes.p2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: AppSizes.qtyControlButtonSize,
                height: AppSizes.qtyControlButtonSize,
                decoration: BoxDecoration(
                  color: colors.primarySoftBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.location_on_rounded,
                  size: AppSizes.iconXS,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSizes.p8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.deliveryAddressTitle,
                      style: TextStyle(
                        fontSize: AppSizes.fontSmall,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      AppStrings.recipientInfoSubtitle,
                      style: TextStyle(
                        fontSize: AppSizes.fontXXS,
                        color: colors.textHint,
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.canReset)
                TextButton.icon(
                  key: const Key('checkout_reset_address'),
                  onPressed: widget.onResetTap,
                  icon: const Icon(Icons.restart_alt_rounded, size: 14),
                  label: Text(
                    AppStrings.resetToSavedButton,
                    style: const TextStyle(
                      fontSize: AppSizes.fontXXS,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: colors.primarySoftBg,
                    foregroundColor: colors.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.p8,
                      vertical: AppSizes.p4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSizes.radius8),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSizes.p14),

          // 1. Recipient Full Name (Pre-filled, Overwritable)
          _CheckoutFieldLabel(label: AppStrings.recipientNameLabel),
          const SizedBox(height: AppSizes.p6),
          TextFormField(
            key: const Key('checkout_recipient_name'),
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            onChanged: (value) => _emitUpdate(fullName: value),
            validator: (value) => value == null || value.trim().isEmpty
                ? AppStrings.nameRequiredError
                : null,
            style: TextStyle(
              fontSize: AppSizes.fontSmall,
              color: colors.textPrimary,
            ),
            decoration: _fieldDecoration(
              colors,
              hintText: AppStrings.fullNameHint,
              prefixIcon: Icons.person_outline_rounded,
            ),
          ),
          const SizedBox(height: AppSizes.p12),

          // 2. Recipient Phone Number (Pre-filled, Overwritable)
          _CheckoutFieldLabel(label: AppStrings.recipientPhoneLabel),
          const SizedBox(height: AppSizes.p6),
          TextFormField(
            key: const Key('checkout_recipient_phone'),
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            onChanged: (value) => _emitUpdate(phone: value),
            validator: (value) {
              final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
              if (digits.length < 10) {
                return AppStrings.phoneRequiredError;
              }
              return null;
            },
            style: TextStyle(
              fontSize: AppSizes.fontSmall,
              color: colors.textPrimary,
            ),
            decoration: _fieldDecoration(
              colors,
              hintText: '017XXXXXXXX',
              prefixIcon: Icons.phone_outlined,
            ),
          ),
          const SizedBox(height: AppSizes.p12),

          // 3. Division & District Cascading Dropdowns
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CheckoutFieldLabel(label: AppStrings.divisionLabel),
                    const SizedBox(height: AppSizes.p6),
                    DropdownButtonFormField<String>(
                      key: ValueKey('division-$safeDivision'),
                      initialValue: safeDivision,
                      isExpanded: true,
                      dropdownColor: colors.surface,
                      style: TextStyle(
                        fontSize: AppSizes.fontCaption,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                      decoration: _fieldDecoration(colors),
                      items: divisions
                          .map(
                            (div) => DropdownMenuItem<String>(
                              value: div,
                              child: Text(
                                div,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (selectedDiv) {
                        if (selectedDiv == null) return;
                        final nextDistrict =
                            BdLocations.districtsFor(selectedDiv).first;
                        final nextUpazila = BdLocations.upazilasFor(
                          selectedDiv,
                          nextDistrict,
                        ).first;
                        _emitUpdate(
                          division: selectedDiv,
                          district: nextDistrict,
                          upazila: nextUpazila,
                        );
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
                    _CheckoutFieldLabel(label: AppStrings.districtLabel),
                    const SizedBox(height: AppSizes.p6),
                    DropdownButtonFormField<String>(
                      key: ValueKey('district-$safeDivision-$safeDistrict'),
                      initialValue: safeDistrict,
                      isExpanded: true,
                      dropdownColor: colors.surface,
                      style: TextStyle(
                        fontSize: AppSizes.fontCaption,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                      decoration: _fieldDecoration(colors),
                      items: districts
                          .map(
                            (dist) => DropdownMenuItem<String>(
                              value: dist,
                              child: Text(
                                dist,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (selectedDist) {
                        if (selectedDist == null) return;
                        final nextUpazila = BdLocations.upazilasFor(
                          safeDivision,
                          selectedDist,
                        ).first;
                        _emitUpdate(
                          division: safeDivision,
                          district: selectedDist,
                          upazila: nextUpazila,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.p12),

          // 4. Upazila / Thana Dropdown
          _CheckoutFieldLabel(label: AppStrings.upazilaLabel),
          const SizedBox(height: AppSizes.p6),
          DropdownButtonFormField<String>(
            key: ValueKey('upazila-$safeDivision-$safeDistrict-$safeUpazila'),
            initialValue: safeUpazila,
            isExpanded: true,
            dropdownColor: colors.surface,
            style: TextStyle(
              fontSize: AppSizes.fontSmall,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
            decoration: _fieldDecoration(
              colors,
              prefixIcon: Icons.location_city_outlined,
            ),
            items: upazilas
                .map(
                  (upa) => DropdownMenuItem<String>(
                    value: upa,
                    child: Text(
                      upa,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (selectedUpa) {
              if (selectedUpa == null) return;
              _emitUpdate(
                division: safeDivision,
                district: safeDistrict,
                upazila: selectedUpa,
              );
            },
          ),
          const SizedBox(height: AppSizes.p12),

          // 5. Exact Location Input (House, Road, Village / Area)
          _CheckoutFieldLabel(label: AppStrings.exactLocationLabel),
          const SizedBox(height: AppSizes.p6),
          TextFormField(
            key: const Key('checkout_exact_location'),
            controller: _exactLocationCtrl,
            maxLines: 2,
            onChanged: (value) => _emitUpdate(exactLocation: value),
            validator: (value) => value == null || value.trim().isEmpty
                ? AppStrings.exactLocationRequiredError
                : null,
            style: TextStyle(
              fontSize: AppSizes.fontSmall,
              color: colors.textPrimary,
            ),
            decoration: _fieldDecoration(
              colors,
              hintText: AppStrings.exactLocationHint,
              prefixIcon: Icons.home_outlined,
            ),
          ),
          const SizedBox(height: AppSizes.p12),

          // 6. Optional Delivery Note / Landmark
          _CheckoutFieldLabel(label: AppStrings.deliveryNoteLabel),
          const SizedBox(height: AppSizes.p6),
          TextFormField(
            key: const Key('checkout_delivery_note'),
            controller: _noteCtrl,
            onChanged: (value) => _emitUpdate(deliveryNote: value),
            style: TextStyle(
              fontSize: AppSizes.fontSmall,
              color: colors.textPrimary,
            ),
            decoration: _fieldDecoration(
              colors,
              hintText: AppStrings.deliveryNoteHint,
              prefixIcon: Icons.sticky_note_2_outlined,
            ),
          ),
          const SizedBox(height: AppSizes.p12),

          // 7. Live Formatted Address Preview
          Container(
            key: const Key('checkout_address_preview'),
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
                    previewAddress,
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
          const SizedBox(height: AppSizes.p8),

          // 8. Optional Toggle to Save Overwritten Info to Default Profile
          InkWell(
            key: const Key('checkout_save_to_profile'),
            onTap: () => _emitUpdate(
              saveToProfile: !widget.address.saveToProfile,
            ),
            borderRadius: BorderRadius.circular(AppSizes.radius8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSizes.p4),
              child: Row(
                children: [
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: Checkbox(
                      value: widget.address.saveToProfile,
                      onChanged: (checked) => _emitUpdate(
                        saveToProfile: checked ?? false,
                      ),
                      activeColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      side: BorderSide(color: colors.border),
                    ),
                  ),
                  const SizedBox(width: AppSizes.p8),
                  Expanded(
                    child: Text(
                      AppStrings.saveAsDefaultProfileInfo,
                      style: TextStyle(
                        fontSize: AppSizes.fontCaption,
                        fontWeight: FontWeight.w600,
                        color: colors.textBody,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSizes.p10),

          // 9. Amber Delivery Micro-Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.p12,
              vertical: AppSizes.p8,
            ),
            decoration: BoxDecoration(
              color: colors.amberSoftBg,
              borderRadius: BorderRadius.circular(AppSizes.radius12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.bolt_rounded,
                  size: AppSizes.p16,
                  color: colors.amberText,
                ),
                const SizedBox(width: AppSizes.p8),
                Expanded(
                  child: Text(
                    AppStrings.standardDeliveryBanner,
                    style: TextStyle(
                      fontSize: AppSizes.fontCaption,
                      fontWeight: FontWeight.w600,
                      color: colors.amberText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckoutFieldLabel extends StatelessWidget {
  final String label;

  const _CheckoutFieldLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasStar = label.endsWith('*');
    if (!hasStar) {
      return Text(
        label,
        style: TextStyle(
          fontSize: AppSizes.fontXXS,
          fontWeight: FontWeight.w700,
          color: colors.textLabel,
        ),
      );
    }

    return Text.rich(
      TextSpan(
        text: label.substring(0, label.length - 1),
        style: TextStyle(
          fontSize: AppSizes.fontXXS,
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
