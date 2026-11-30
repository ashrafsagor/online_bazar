import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/bd_locations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';

// ============================================================================
// 1. EDIT SELLER SHOP INFO DIALOG (Name, Tagline, Phone)
// ============================================================================
class EditSellerShopInfoDialog extends StatefulWidget {
  final String initialName;
  final String initialTagline;
  final String initialPhone;
  final void Function(String name, String tagline, String phone) onSave;

  const EditSellerShopInfoDialog({
    super.key,
    required this.initialName,
    required this.initialTagline,
    required this.initialPhone,
    required this.onSave,
  });

  @override
  State<EditSellerShopInfoDialog> createState() =>
      _EditSellerShopInfoDialogState();
}

class _EditSellerShopInfoDialogState extends State<EditSellerShopInfoDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _taglineCtrl;
  late final TextEditingController _phoneCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initialName);
    _taglineCtrl = TextEditingController(text: widget.initialTagline);
    _phoneCtrl = TextEditingController(text: widget.initialPhone);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _taglineCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (_formKey.currentState?.validate() != true) return;
    widget.onSave(
      _nameCtrl.text.trim(),
      _taglineCtrl.text.trim(),
      _phoneCtrl.text.trim(),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return _SellerModernDialogShell(
      icon: Icons.storefront_outlined,
      title: AppStrings.editShopInfoTitle,
      subtitle: 'Update your store name, tagline and contact phone',
      saveLabel: AppStrings.saveProfileButton,
      onSave: _handleSubmit,
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _SellerDialogField(
              label: AppStrings.shopNameLabel,
              hint: AppStrings.shopNameHint,
              controller: _nameCtrl,
              prefixIcon: Icons.storefront_outlined,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? AppStrings.nameRequiredError
                  : null,
            ),
            const SizedBox(height: AppSizes.p12),
            _SellerDialogField(
              label: AppStrings.shopTaglineLabel,
              hint: AppStrings.shopTaglineHint,
              controller: _taglineCtrl,
              prefixIcon: Icons.edit_note_rounded,
            ),
            const SizedBox(height: AppSizes.p12),
            _SellerDialogField(
              label: AppStrings.businessPhoneLabel,
              hint: '+880 1712-345678',
              controller: _phoneCtrl,
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: (v) {
                final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                if (digits.length < 10) return AppStrings.phoneRequiredError;
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 2. EDIT SELLER PICKUP ADDRESS DIALOG (Division -> District -> Upazila)
// ============================================================================
class EditSellerPickupAddressDialog extends StatefulWidget {
  final String initialAddress;
  final ValueChanged<String> onSave;

  const EditSellerPickupAddressDialog({
    super.key,
    required this.initialAddress,
    required this.onSave,
  });

  @override
  State<EditSellerPickupAddressDialog> createState() =>
      _EditSellerPickupAddressDialogState();
}

class _EditSellerPickupAddressDialogState
    extends State<EditSellerPickupAddressDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _division;
  late String _district;
  late String _upazila;
  late final TextEditingController _streetCtrl;

  @override
  void initState() {
    super.initState();
    final parsed = BdLocations.parseAddress(widget.initialAddress);
    _division = BdLocations.divisions.contains(parsed.division)
        ? parsed.division
        : BdLocations.defaultDivision;
    final districts = BdLocations.districtsFor(_division);
    _district = districts.contains(parsed.district)
        ? parsed.district
        : districts.first;
    final upazilas = BdLocations.upazilasFor(_division, _district);
    _upazila = upazilas.contains(parsed.upazila)
        ? parsed.upazila
        : upazilas.first;
    _streetCtrl = TextEditingController(text: parsed.exactLocation);
  }

  @override
  void dispose() {
    _streetCtrl.dispose();
    super.dispose();
  }

  String get _formattedPreview => BdLocations.formatAddress(
    division: _division,
    district: _district,
    upazila: _upazila,
    exactLocation: _streetCtrl.text,
  );

  InputDecoration _dropdownDecoration(
    AppThemeColors colors, {
    IconData? prefixIcon,
  }) {
    return InputDecoration(
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, size: AppSizes.iconXS, color: colors.primary)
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
  }

  void _handleSubmit() {
    if (_formKey.currentState?.validate() != true) return;
    widget.onSave(_formattedPreview);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final divisions = BdLocations.divisions;
    final districts = BdLocations.districtsFor(_division);
    final upazilas = BdLocations.upazilasFor(_division, _district);

    return _SellerModernDialogShell(
      icon: Icons.location_on_outlined,
      title: AppStrings.pickupAddressLabel,
      subtitle: AppStrings.pickupAddressNote,
      saveLabel: AppStrings.saveAddressButton,
      onSave: _handleSubmit,
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _LabelText(AppStrings.divisionLabel),
                      const SizedBox(height: AppSizes.p6),
                      DropdownButtonFormField<String>(
                        key: ValueKey('seller-div-$_division'),
                        initialValue: _division,
                        isExpanded: true,
                        dropdownColor: colors.surface,
                        style: TextStyle(
                          fontSize: AppSizes.fontCaption,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                        decoration: _dropdownDecoration(colors),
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
                      _LabelText(AppStrings.districtLabel),
                      const SizedBox(height: AppSizes.p6),
                      DropdownButtonFormField<String>(
                        key: ValueKey('seller-dist-$_division-$_district'),
                        initialValue: _district,
                        isExpanded: true,
                        dropdownColor: colors.surface,
                        style: TextStyle(
                          fontSize: AppSizes.fontCaption,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                        decoration: _dropdownDecoration(colors),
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
            _LabelText(AppStrings.upazilaLabel),
            const SizedBox(height: AppSizes.p6),
            DropdownButtonFormField<String>(
              key: ValueKey('seller-upa-$_division-$_district-$_upazila'),
              initialValue: _upazila,
              isExpanded: true,
              dropdownColor: colors.surface,
              style: TextStyle(
                fontSize: AppSizes.fontSmall,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
              decoration: _dropdownDecoration(
                colors,
                prefixIcon: Icons.location_city_outlined,
              ),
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
            _SellerDialogField(
              label: AppStrings.streetAddressLabel,
              hint: 'Shop 12, Market Name, Road...',
              controller: _streetCtrl,
              prefixIcon: Icons.store_mall_directory_outlined,
              maxLines: 2,
              onChanged: (_) => setState(() {}),
              validator: (v) => (v == null || v.trim().isEmpty)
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
                      _formattedPreview,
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
    );
  }
}

// ============================================================================
// 3. EDIT BUSINESS HOURS DIALOG (From Time -> To Time Picker + Days)
// ============================================================================
class EditBusinessHoursDialog extends StatefulWidget {
  final String initialHours;
  final ValueChanged<String> onSave;

  const EditBusinessHoursDialog({
    super.key,
    required this.initialHours,
    required this.onSave,
  });

  @override
  State<EditBusinessHoursDialog> createState() =>
      _EditBusinessHoursDialogState();
}

class _EditBusinessHoursDialogState extends State<EditBusinessHoursDialog> {
  static const List<String> _dayOptions = [
    'Every Day',
    'Sat – Thu',
    'Sun – Thu',
    'Mon – Fri',
  ];

  String _selectedDays = 'Every Day';
  bool _is24Hours = false;
  TimeOfDay _openTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _closeTime = const TimeOfDay(hour: 22, minute: 0);

  @override
  void initState() {
    super.initState();
    _parseInitial(widget.initialHours);
  }

  void _parseInitial(String raw) {
    for (final opt in _dayOptions) {
      if (raw.toLowerCase().contains(opt.toLowerCase())) {
        _selectedDays = opt;
        break;
      }
    }
    if (raw.toLowerCase().contains('24 hours')) {
      _is24Hours = true;
    }
  }

  String _formatTime(TimeOfDay t) {
    final hourOfPeriod = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final minute = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hourOfPeriod:$minute $period';
  }

  String get _formattedSchedule => _is24Hours
      ? '$_selectedDays • Open 24 Hours'
      : '$_selectedDays • ${_formatTime(_openTime)} – ${_formatTime(_closeTime)}';

  Future<void> _pickTime({required bool isOpening}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isOpening ? _openTime : _closeTime,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _is24Hours = false;
      if (isOpening) {
        _openTime = picked;
      } else {
        _closeTime = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return _SellerModernDialogShell(
      icon: Icons.schedule_rounded,
      title: AppStrings.businessHoursTitle,
      subtitle: 'Select operating days and store opening & closing hours',
      saveLabel: AppStrings.saveProfileButton,
      onSave: () {
        widget.onSave(_formattedSchedule);
        Navigator.of(context).pop();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _LabelText('Operating Days'),
          const SizedBox(height: AppSizes.p8),
          Wrap(
            spacing: AppSizes.p8,
            runSpacing: AppSizes.p8,
            children: _dayOptions.map((day) {
              final selected = _selectedDays == day;
              return ChoiceChip(
                selected: selected,
                showCheckmark: false,
                label: Text(day),
                onSelected: (_) => setState(() => _selectedDays = day),
                selectedColor: AppColors.primary,
                backgroundColor: colors.surfaceSubtle,
                side: BorderSide(
                  color: selected ? AppColors.primary : colors.border,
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

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const _LabelText('Time Range (From – To)'),
              InkWell(
                onTap: () => setState(() => _is24Hours = !_is24Hours),
                borderRadius: BorderRadius.circular(AppSizes.radius8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.p6,
                    vertical: 2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _is24Hours
                            ? Icons.check_box_rounded
                            : Icons.check_box_outline_blank_rounded,
                        size: 16,
                        color: _is24Hours ? AppColors.primary : colors.textHint,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '24 Hours Open',
                        style: TextStyle(
                          fontSize: AppSizes.fontXXS,
                          fontWeight: FontWeight.w700,
                          color: _is24Hours
                              ? colors.primaryText
                              : colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.p8),

          // Interactive From & To Time Selector Cards
          Opacity(
            opacity: _is24Hours ? 0.45 : 1.0,
            child: IgnorePointer(
              ignoring: _is24Hours,
              child: Row(
                children: [
                  Expanded(
                    child: _TimePickerBox(
                      label: 'From (Opens)',
                      timeText: _formatTime(_openTime),
                      icon: Icons.wb_sunny_outlined,
                      onTap: () => _pickTime(isOpening: true),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.p8,
                    ),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                      color: colors.textHint,
                    ),
                  ),
                  Expanded(
                    child: _TimePickerBox(
                      label: 'To (Closes)',
                      timeText: _formatTime(_closeTime),
                      icon: Icons.nights_stay_outlined,
                      onTap: () => _pickTime(isOpening: false),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSizes.p12),

          // Live Schedule Preview
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSizes.p10),
            decoration: BoxDecoration(
              color: colors.amberSoftBg,
              borderRadius: BorderRadius.circular(AppSizes.radius12),
              border: Border.all(
                color: AppColors.secondary.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.access_time_filled_rounded,
                  size: 16,
                  color: colors.amberText,
                ),
                const SizedBox(width: AppSizes.p8),
                Expanded(
                  child: Text(
                    _formattedSchedule,
                    style: TextStyle(
                      fontSize: AppSizes.fontCaption,
                      fontWeight: FontWeight.w700,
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

class _TimePickerBox extends StatelessWidget {
  final String label;
  final String timeText;
  final IconData icon;
  final VoidCallback onTap;

  const _TimePickerBox({
    required this.label,
    required this.timeText,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radius12),
      child: Container(
        padding: const EdgeInsets.all(AppSizes.p12),
        decoration: BoxDecoration(
          color: colors.surfaceSubtle,
          borderRadius: BorderRadius.circular(AppSizes.radius12),
          border: Border.all(color: colors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 13, color: colors.primary),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppSizes.fontMicro,
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              timeText,
              style: TextStyle(
                fontSize: AppSizes.fontSmall,
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 4. EDIT PAYOUT ACCOUNT DIALOG (bKash, Nagad, Rocket, Bank Account — Demo UI)
// ============================================================================
class EditPayoutAccountDialog extends StatefulWidget {
  final String initialPayoutAccount;
  final ValueChanged<String> onSave;

  const EditPayoutAccountDialog({
    super.key,
    required this.initialPayoutAccount,
    required this.onSave,
  });

  @override
  State<EditPayoutAccountDialog> createState() =>
      _EditPayoutAccountDialogState();
}

class _EditPayoutAccountDialogState extends State<EditPayoutAccountDialog> {
  static const List<String> _banks = [
    'City Bank',
    'BRAC Bank',
    'Dutch-Bangla Bank',
    'Islami Bank BD',
    'Eastern Bank',
  ];

  final _formKey = GlobalKey<FormState>();
  String _provider = 'bKash'; // bKash | Nagad | Rocket | Bank
  String _walletType = 'Personal'; // Personal | Merchant
  String _selectedBank = _banks.first;
  late final TextEditingController _accountNumberCtrl;
  late final TextEditingController _holderNameCtrl;

  @override
  void initState() {
    super.initState();
    final raw = widget.initialPayoutAccount;
    if (raw.toLowerCase().contains('nagad')) {
      _provider = 'Nagad';
    } else if (raw.toLowerCase().contains('rocket')) {
      _provider = 'Rocket';
    } else if (raw.toLowerCase().contains('bank')) {
      _provider = 'Bank';
    }
    if (raw.toLowerCase().contains('merchant')) {
      _walletType = 'Merchant';
    }

    final digitsMatch = RegExp(r'[0-9]{6,}').firstMatch(
      raw.replaceAll('-', ''),
    );
    _accountNumberCtrl = TextEditingController(
      text: digitsMatch?.group(0) ?? '',
    );
    _holderNameCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _accountNumberCtrl.dispose();
    _holderNameCtrl.dispose();
    super.dispose();
  }

  bool get _isBank => _provider == 'Bank';

  void _handleSubmit() {
    if (_formKey.currentState?.validate() != true) return;
    final accNum = _accountNumberCtrl.text.trim();
    final holder = _holderNameCtrl.text.trim();

    final summary = _isBank
        ? '$_selectedBank • A/C $accNum${holder.isNotEmpty ? ' ($holder)' : ''}'
        : '$_provider $_walletType • $accNum';

    widget.onSave(summary);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return _SellerModernDialogShell(
      icon: Icons.account_balance_wallet_outlined,
      title: AppStrings.payoutAccountTitle,
      subtitle: 'Choose where your seller earnings will be withdrawn (Demo)',
      saveLabel: AppStrings.saveProfileButton,
      onSave: _handleSubmit,
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _LabelText('Select Payout Method'),
            const SizedBox(height: AppSizes.p8),

            // 2x2 Branded Provider Selector Cards
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSizes.p8,
              crossAxisSpacing: AppSizes.p8,
              childAspectRatio: 2.75,
              children: [
                _PayoutProviderCard(
                  label: 'bKash',
                  badgeBg: AppColors.bkashBg,
                  badgeText: AppColors.bkashText,
                  icon: Icons.phone_android_rounded,
                  selected: _provider == 'bKash',
                  onTap: () => setState(() => _provider = 'bKash'),
                ),
                _PayoutProviderCard(
                  label: 'Nagad',
                  badgeBg: AppColors.nagadBg,
                  badgeText: AppColors.nagadText,
                  icon: Icons.phone_android_rounded,
                  selected: _provider == 'Nagad',
                  onTap: () => setState(() => _provider = 'Nagad'),
                ),
                _PayoutProviderCard(
                  label: 'Rocket',
                  badgeBg: AppColors.rocketBg,
                  badgeText: AppColors.rocketText,
                  icon: Icons.account_balance_wallet_outlined,
                  selected: _provider == 'Rocket',
                  onTap: () => setState(() => _provider = 'Rocket'),
                ),
                _PayoutProviderCard(
                  label: 'Bank',
                  badgeBg: AppColors.visaBg,
                  badgeText: AppColors.visaText,
                  icon: Icons.account_balance_rounded,
                  selected: _provider == 'Bank',
                  onTap: () => setState(() => _provider = 'Bank'),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.p14),

            if (!_isBank) ...[
              const _LabelText('Wallet Type'),
              const SizedBox(height: AppSizes.p6),
              Row(
                children: ['Personal', 'Merchant'].map((type) {
                  final selected = _walletType == type;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: type == 'Personal' ? AppSizes.p8 : 0,
                      ),
                      child: ChoiceChip(
                        selected: selected,
                        showCheckmark: false,
                        label: SizedBox(
                          width: double.infinity,
                          child: Text(type, textAlign: TextAlign.center),
                        ),
                        onSelected: (_) => setState(() => _walletType = type),
                        selectedColor: AppColors.primary,
                        backgroundColor: colors.surfaceSubtle,
                        side: BorderSide(
                          color: selected ? AppColors.primary : colors.border,
                        ),
                        labelStyle: TextStyle(
                          fontSize: AppSizes.fontCaption,
                          fontWeight: FontWeight.w700,
                          color: selected ? AppColors.white : colors.textBody,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSizes.p12),
              _SellerDialogField(
                label: '$_provider Mobile Number*',
                hint: '017XXXXXXXX',
                controller: _accountNumberCtrl,
                prefixIcon: Icons.onetwothree_rounded,
                keyboardType: TextInputType.phone,
                validator: (v) {
                  final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                  if (digits.length < 11) {
                    return 'Enter a valid 11-digit $_provider number';
                  }
                  return null;
                },
              ),
            ] else ...[
              const _LabelText('Select Bank'),
              const SizedBox(height: AppSizes.p6),
              DropdownButtonFormField<String>(
                initialValue: _selectedBank,
                isExpanded: true,
                dropdownColor: colors.surface,
                style: TextStyle(
                  fontSize: AppSizes.fontSmall,
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
                decoration: InputDecoration(
                  prefixIcon: Icon(
                    Icons.account_balance_outlined,
                    size: AppSizes.iconXS,
                    color: colors.primary,
                  ),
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
                ),
                items: _banks
                    .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedBank = v);
                },
              ),
              const SizedBox(height: AppSizes.p12),
              _SellerDialogField(
                label: 'Account Holder Name*',
                hint: 'e.g. Kamal Hossain',
                controller: _holderNameCtrl,
                prefixIcon: Icons.person_outline_rounded,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? AppStrings.nameRequiredError
                    : null,
              ),
              const SizedBox(height: AppSizes.p12),
              _SellerDialogField(
                label: 'Bank Account Number*',
                hint: 'e.g. 1501204455667',
                controller: _accountNumberCtrl,
                prefixIcon: Icons.numbers_rounded,
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || v.trim().length < 6)
                    ? 'Enter a valid account number'
                    : null,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PayoutProviderCard extends StatelessWidget {
  final String label;
  final Color badgeBg;
  final Color badgeText;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _PayoutProviderCard({
    required this.label,
    required this.badgeBg,
    required this.badgeText,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radius12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.p10),
        decoration: BoxDecoration(
          color: selected ? colors.primarySoftBg : colors.surfaceSubtle,
          borderRadius: BorderRadius.circular(AppSizes.radius12),
          border: Border.all(
            color: selected ? AppColors.primary : colors.border,
            width: selected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(AppSizes.radius8),
              ),
              child: Icon(icon, size: 15, color: badgeText),
            ),
            const SizedBox(width: AppSizes.p8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppSizes.fontCaption,
                  fontWeight: FontWeight.w800,
                  color: badgeText,
                ),
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_circle_rounded,
                size: 16,
                color: AppColors.primary,
              ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// SHARED MODERN DIALOG SHELL & FIELD HELPERS
// ============================================================================
class _SellerModernDialogShell extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String saveLabel;
  final Widget child;
  final VoidCallback onSave;

  const _SellerModernDialogShell({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.saveLabel,
    required this.child,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Dialog(
      backgroundColor: colors.card,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSizes.p20,
        vertical: AppSizes.p24,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radius24),
        side: BorderSide(color: colors.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.p20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: colors.primarySoftBg,
                      borderRadius: BorderRadius.circular(AppSizes.radius12),
                      border: Border.all(color: colors.primarySoftBorder),
                    ),
                    child: Icon(
                      icon,
                      size: AppSizes.iconSmall,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(width: AppSizes.p12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: AppSizes.fontBody,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: AppSizes.fontXXS,
                            color: colors.textSecondary,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSizes.p4),
                      child: Icon(
                        Icons.close_rounded,
                        size: AppSizes.iconXS,
                        color: colors.textHint,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.p16),
              Divider(height: 1, color: colors.border),
              const SizedBox(height: AppSizes.p16),
              child,
              const SizedBox(height: AppSizes.p20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colors.textLabel,
                        side: BorderSide(color: colors.border),
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSizes.p12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSizes.radius12,
                          ),
                        ),
                      ),
                      child: Text(
                        AppStrings.cancelButtonLabel,
                        style: const TextStyle(
                          fontSize: AppSizes.fontCaption,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.p10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: onSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSizes.p12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSizes.radius12,
                          ),
                        ),
                      ),
                      child: Text(
                        saveLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: AppSizes.fontCaption,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LabelText extends StatelessWidget {
  final String label;

  const _LabelText(this.label);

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

class _SellerDialogField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final IconData prefixIcon;
  final TextInputType keyboardType;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;

  const _SellerDialogField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.prefixIcon,
    this.keyboardType = TextInputType.text,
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
        _LabelText(label),
        const SizedBox(height: AppSizes.p6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          onChanged: onChanged,
          validator: validator,
          style: TextStyle(
            fontSize: AppSizes.fontSmall,
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontSize: AppSizes.fontCaption,
              fontWeight: FontWeight.w400,
              color: colors.textHint,
            ),
            prefixIcon: Padding(
              padding: EdgeInsets.only(
                bottom: maxLines > 1 ? (maxLines - 1) * 18.0 : 0,
              ),
              child: Icon(
                prefixIcon,
                size: AppSizes.iconXS,
                color: colors.primary,
              ),
            ),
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
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.radius12),
              borderSide: const BorderSide(color: AppColors.error),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.radius12),
              borderSide: const BorderSide(
                color: AppColors.error,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
