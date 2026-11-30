import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/bd_locations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';

class EditProfileDialog extends StatefulWidget {
  final String initialFullName;
  final String initialPhone;
  final void Function(String fullName, String phone) onSave;

  const EditProfileDialog({
    super.key,
    required this.initialFullName,
    required this.initialPhone,
    required this.onSave,
  });

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initialFullName);
    _phoneCtrl = TextEditingController(text: widget.initialPhone);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (_formKey.currentState?.validate() != true) return;
    widget.onSave(_nameCtrl.text.trim(), _phoneCtrl.text.trim());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return _ModernDialogShell(
      icon: Icons.person_outline_rounded,
      title: AppStrings.editProfileTitle,
      subtitle: 'Update your personal name and contact number',
      saveButtonLabel: AppStrings.saveProfileButton,
      onSave: _handleSubmit,
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ModernLabeledField(
              label: AppStrings.fullNameLabel,
              hint: AppStrings.fullNameHint,
              controller: _nameCtrl,
              prefixIcon: Icons.badge_outlined,
              textInputAction: TextInputAction.next,
              validator: (val) => (val == null || val.trim().isEmpty)
                  ? AppStrings.nameRequiredError
                  : null,
            ),
            const SizedBox(height: AppSizes.p14),
            _ModernLabeledField(
              label: AppStrings.phoneNumberLabel,
              hint: '017XXXXXXXX',
              controller: _phoneCtrl,
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              validator: (val) {
                final digits = (val ?? '').replaceAll(RegExp(r'\D'), '');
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

class EditDeliveryAddressDialog extends StatefulWidget {
  final String initialAddress;
  final ValueChanged<String> onSave;

  const EditDeliveryAddressDialog({
    super.key,
    required this.initialAddress,
    required this.onSave,
  });

  @override
  State<EditDeliveryAddressDialog> createState() =>
      _EditDeliveryAddressDialogState();
}

class _EditDeliveryAddressDialogState extends State<EditDeliveryAddressDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _division;
  late String _district;
  late String _upazila;
  late final TextEditingController _exactLocationCtrl;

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
    _exactLocationCtrl = TextEditingController(text: parsed.exactLocation);
  }

  @override
  void dispose() {
    _exactLocationCtrl.dispose();
    super.dispose();
  }

  String get _formattedPreview => BdLocations.formatAddress(
    division: _division,
    district: _district,
    upazila: _upazila,
    exactLocation: _exactLocationCtrl.text,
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

    return _ModernDialogShell(
      icon: Icons.location_on_outlined,
      title: AppStrings.editAddressDialogTitle,
      subtitle: AppStrings.recipientInfoSubtitle,
      saveButtonLabel: AppStrings.saveAddressButton,
      onSave: _handleSubmit,
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Division & District Cascading Row (Same as Checkout)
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
                        key: ValueKey('acct-div-$_division'),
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
                        key: ValueKey('acct-dist-$_division-$_district'),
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

            // 2. Upazila / Thana Dropdown
            _FieldLabel(label: AppStrings.upazilaLabel),
            const SizedBox(height: AppSizes.p6),
            DropdownButtonFormField<String>(
              key: ValueKey('acct-upa-$_division-$_district-$_upazila'),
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
              onChanged: (nextUpa) {
                if (nextUpa == null) return;
                setState(() => _upazila = nextUpa);
              },
            ),
            const SizedBox(height: AppSizes.p12),

            // 3. Exact / Street Address Input
            _ModernLabeledField(
              label: AppStrings.streetAddressLabel,
              hint: AppStrings.exactLocationHint,
              controller: _exactLocationCtrl,
              prefixIcon: Icons.home_outlined,
              maxLines: 2,
              onChanged: (_) => setState(() {}),
              validator: (val) => (val == null || val.trim().isEmpty)
                  ? AppStrings.exactLocationRequiredError
                  : null,
            ),
            const SizedBox(height: AppSizes.p12),

            // 4. Live Assembled Address Preview (Same as Checkout)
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

class _ModernDialogShell extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String saveButtonLabel;
  final Widget child;
  final VoidCallback onSave;

  const _ModernDialogShell({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.saveButtonLabel,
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
                        saveButtonLabel,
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

class _ModernLabeledField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final IconData prefixIcon;
  final TextInputType keyboardType;
  final TextInputAction? textInputAction;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;

  const _ModernLabeledField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.prefixIcon,
    this.keyboardType = TextInputType.text,
    this.textInputAction,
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
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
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
