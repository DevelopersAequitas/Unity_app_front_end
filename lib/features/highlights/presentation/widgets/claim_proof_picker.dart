import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';

import '../../../../core/utils/app_image_picker_helper.dart';

class ClaimProofPicker extends StatelessWidget {
  final File? selectedFile;
  final bool isUploading;
  final ValueChanged<File?> onFileSelected;

  const ClaimProofPicker({
    super.key,
    required this.selectedFile,
    required this.onFileSelected,
    this.isUploading = false,
  });

  Future<void> _pickProof(BuildContext context) async {
    try {
      final picked = await AppImagePickerHelper.pickBusinessDealPhoto(
        context,
        sheetTitle: 'Select Proof Photo',
        sheetSubtitle: 'Choose a photo from camera or gallery',
      );
      if (picked != null) {
        onFileSelected(File(picked.path));
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (selectedFile != null) {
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
              child: Image.file(selectedFile!, width: 48, height: 48, fit: BoxFit.cover),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                selectedFile!.path.split(RegExp(r'[/\\]')).last,
                style: AppTypography.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close_rounded, size: 18),
              onPressed: isUploading ? null : () => onFileSelected(null),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      );
    }

    return InkWell(
      onTap: isUploading ? null : () => _pickProof(context),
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.attach_file_rounded, size: 18, color: AppColor.primaryBlue),
            const SizedBox(width: 8),
            Text(
              'Attach Proof (Optional Image)',
              style: AppTypography.bodySmall.copyWith(
                color: AppColor.primaryBlue,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
