import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';

import '../../../../core/utils/app_image_picker_helper.dart';

class PostAskAttachmentPicker extends StatelessWidget {
  final File? selectedImage;
  final ValueChanged<File?> onImageSelected;
  final bool isUploading;

  const PostAskAttachmentPicker({
    super.key,
    required this.selectedImage,
    required this.onImageSelected,
    this.isUploading = false,
  });

  Future<void> _pickAttachment(BuildContext context) async {
    try {
      final picked = await AppImagePickerHelper.pickBusinessDealPhoto(
        context,
        sheetTitle: 'Select Ask Attachment',
        sheetSubtitle: 'Choose a photo from camera or gallery',
      );
      if (picked != null) {
        onImageSelected(File(picked.path));
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (selectedImage != null) {
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isDark ? AppColor.darkBorder : AppColor.lightBorder),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(selectedImage!, width: 56, height: 56, fit: BoxFit.cover),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Attachment Selected', style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w500)),
                  const SizedBox(height: 2),
                  Text(
                    '${(selectedImage!.lengthSync() / 1024).toStringAsFixed(1)} KB',
                    style: AppTypography.bodySmall.copyWith(
                      color: isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close_rounded, color: AppColor.error, size: 20),
              onPressed: () => onImageSelected(null),
            ),
          ],
        ),
      );
    }

    return InkWell(
      onTap: isUploading ? null : () => _pickAttachment(context),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
            style: BorderStyle.solid,
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.attach_file_rounded, color: AppColor.primaryBlue, size: 20),
            const SizedBox(width: 8),
            Text(
              'Attach Document / Image (Optional)',
              style: AppTypography.bodySmall.copyWith(
                color: isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary,
                fontWeight: FontWeight.w400,
              ),
            ),
            const Spacer(),
            const Icon(Icons.add_photo_alternate_outlined, color: AppColor.primaryBlue, size: 18),
          ],
        ),
      ),
    );
  }
}
