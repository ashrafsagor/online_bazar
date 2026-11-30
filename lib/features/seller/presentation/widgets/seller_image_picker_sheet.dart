import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/utils/app_snackbar.dart';

class PickedImageData {
  final Uint8List? bytes;
  final String? fileName;
  final String? externalUrl;
  final bool removed;

  const PickedImageData({
    this.bytes,
    this.fileName,
    this.externalUrl,
    this.removed = false,
  });
}

Future<PickedImageData?> showSellerImagePickerSheet(
  BuildContext context, {
  required String title,
  required int maxBytes,
  String? currentUrl,
  bool hasCurrentImage = false,
  double maxWidth = 1200,
}) async {
  final colors = context.colors;
  final picker = ImagePicker();

  final action = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSizes.radius24),
      ),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.p16,
            AppSizes.p12,
            AppSizes.p16,
            AppSizes.p20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.border,
                    borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.p14),
              Text(
                title,
                style: TextStyle(
                  fontSize: AppSizes.fontBody,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSizes.p10),
              _PickerOptionTile(
                icon: Icons.photo_library_outlined,
                iconBg: colors.primarySoftBg,
                iconColor: colors.primary,
                title: AppStrings.chooseFromGalleryLabel,
                subtitle: 'Pick JPG, PNG or WEBP from your device gallery',
                onTap: () => Navigator.of(sheetContext).pop('gallery'),
              ),
              const SizedBox(height: AppSizes.p8),
              _PickerOptionTile(
                icon: Icons.camera_alt_outlined,
                iconBg: colors.skySoftBg,
                iconColor: colors.skyText,
                title: AppStrings.takePhotoCameraLabel,
                subtitle: 'Capture a fresh photo directly with your camera',
                onTap: () => Navigator.of(sheetContext).pop('camera'),
              ),
              const SizedBox(height: AppSizes.p8),
              _PickerOptionTile(
                icon: Icons.link_rounded,
                iconBg: colors.amberSoftBg,
                iconColor: colors.amberText,
                title: AppStrings.pasteImageUrlLabel,
                subtitle: 'Use a direct HTTPS image link',
                onTap: () => Navigator.of(sheetContext).pop('url'),
              ),
              if (hasCurrentImage) ...[
                const SizedBox(height: AppSizes.p8),
                _PickerOptionTile(
                  icon: Icons.delete_outline_rounded,
                  iconBg: colors.roseSoftBg,
                  iconColor: AppColors.error,
                  title: AppStrings.removeImageLabel,
                  titleColor: AppColors.error,
                  subtitle: 'Clear current photo',
                  onTap: () => Navigator.of(sheetContext).pop('remove'),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );

  if (action == null || !context.mounted) return null;

  if (action == 'remove') {
    return const PickedImageData(removed: true);
  }

  if (action == 'url') {
    final submittedUrl = await showDialog<String>(
      context: context,
      builder: (_) => _PasteImageUrlDialog(initialUrl: currentUrl ?? ''),
    );
    if (submittedUrl != null &&
        (submittedUrl.startsWith('http://') ||
            submittedUrl.startsWith('https://'))) {
      return PickedImageData(externalUrl: submittedUrl);
    }
    return null;
  }

  try {
    final isCamera = action == 'camera';
    final picked = await picker.pickImage(
      source: isCamera ? ImageSource.camera : ImageSource.gallery,
      preferredCameraDevice: CameraDevice.rear,
      requestFullMetadata: false,
      maxWidth: maxWidth,
      maxHeight: maxWidth,
      imageQuality: 85,
    );
    if (picked == null) return null;

    final bytes = await picked.readAsBytes();
    if (bytes.length > maxBytes) {
      if (context.mounted) {
        AppSnackBar.showError(context, AppStrings.imageTooLargeError);
      }
      return null;
    }

    final safeName = picked.name.trim().isNotEmpty
        ? picked.name.trim()
        : 'photo_${DateTime.now().millisecondsSinceEpoch}.jpg';

    return PickedImageData(bytes: bytes, fileName: safeName);
  } on MissingPluginException {
    if (context.mounted) {
      AppSnackBar.showError(
        context,
        'Image picker needs a full restart (stop & run flutter run).',
      );
    }
    return null;
  } on UnimplementedError catch (e) {
    if (context.mounted) {
      AppSnackBar.showError(
        context,
        e.message ??
            'Camera is not available on this device. Choose from Gallery instead.',
      );
    }
    return null;
  } on PlatformException catch (e) {
    if (context.mounted) {
      final code = e.code.toLowerCase();
      String message;
      if (code.contains('camera_access_denied') ||
          code.contains('photo_access_denied') ||
          code.contains('permission')) {
        message =
            'Camera/Gallery permission denied. Please enable permission in device Settings.';
      } else if (code == 'no_available_camera') {
        message =
            'No camera hardware found on this device/emulator. Use Gallery instead.';
      } else if (code == 'channel-error') {
        message =
            'Stop the app completely and run `flutter run` once to load native camera/gallery support.';
      } else {
        message = e.message ?? 'Could not pick image. Please try again.';
      }
      AppSnackBar.showError(context, message);
    }
    return null;
  } catch (e) {
    if (context.mounted) {
      AppSnackBar.showError(context, e.toString());
    }
    return null;
  }
}

class _PickerOptionTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Color? titleColor;
  final VoidCallback onTap;

  const _PickerOptionTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.titleColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Material(
      color: colors.surfaceSubtle,
      borderRadius: BorderRadius.circular(AppSizes.radius12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radius12),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.p12,
            vertical: AppSizes.p10,
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(AppSizes.radius8),
                ),
                child: Icon(icon, size: AppSizes.iconSmall, color: iconColor),
              ),
              const SizedBox(width: AppSizes.p12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: AppSizes.fontSmall,
                        fontWeight: FontWeight.w700,
                        color: titleColor ?? colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: AppSizes.fontMicro,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: AppSizes.iconSmall,
                color: colors.textHint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PasteImageUrlDialog extends StatefulWidget {
  final String initialUrl;

  const _PasteImageUrlDialog({required this.initialUrl});

  @override
  State<_PasteImageUrlDialog> createState() => _PasteImageUrlDialogState();
}

class _PasteImageUrlDialogState extends State<_PasteImageUrlDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialUrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dColors = context.colors;
    return AlertDialog(
      backgroundColor: dColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radius16),
      ),
      title: Text(
        AppStrings.pasteImageUrlLabel,
        style: TextStyle(
          fontSize: AppSizes.fontBody,
          fontWeight: FontWeight.w800,
          color: dColors.textPrimary,
        ),
      ),
      content: TextField(
        controller: _ctrl,
        keyboardType: TextInputType.url,
        decoration: InputDecoration(
          hintText: 'https://images.unsplash.com/...',
          filled: true,
          fillColor: dColors.surfaceSubtle,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.radius12),
            borderSide: BorderSide(color: dColors.border),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AppStrings.cancelButtonLabel),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(_ctrl.text.trim()),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
          ),
          child: Text(AppStrings.saveProfileButton),
        ),
      ],
    );
  }
}
