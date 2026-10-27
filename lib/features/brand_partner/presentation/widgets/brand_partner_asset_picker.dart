import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/app_image_picker_helper.dart';

class BrandPartnerAssetPicker extends StatelessWidget {
  final String? logoPath;
  final String? bannerPath;
  final ValueChanged<String> onLogoPicked;
  final ValueChanged<String> onBannerPicked;

  const BrandPartnerAssetPicker({
    super.key,
    required this.logoPath,
    required this.bannerPath,
    required this.onLogoPicked,
    required this.onBannerPicked,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Brand Creatives', style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Text('Upload your official logo and promotional showcase banner.', style: AppTypography.bodySmall.copyWith(color: textSec)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _AssetBox(
                label: 'Brand Logo',
                filePath: logoPath,
                icon: Icons.image_outlined,
                onTap: () async {
                  final file = await AppImagePickerHelper.pickProfilePhoto(context);
                  if (file != null) onLogoPicked(file.path);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _AssetBox(
                label: 'Cover Banner',
                filePath: bannerPath,
                icon: Icons.aspect_ratio_outlined,
                onTap: () async {
                  final file = await AppImagePickerHelper.pickCoverPhoto(context);
                  if (file != null) onBannerPicked(file.path);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _AssetBox extends StatelessWidget {
  final String label;
  final String? filePath;
  final IconData icon;
  final VoidCallback onTap;

  const _AssetBox({required this.label, required this.filePath, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasFile = filePath != null && filePath!.isNotEmpty;
    final border = hasFile ? AppColor.primaryBlue : (isDark ? AppColor.darkBorder : AppColor.lightBorder);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 80,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border, width: hasFile ? 1.5 : 1.0),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(hasFile ? Icons.check_circle_outline : icon, size: 24, color: hasFile ? AppColor.primaryBlue : AppColor.primaryPink),
            const SizedBox(height: 4),
            Text(
              hasFile ? 'Selected' : label,
              style: AppTypography.labelSmall.copyWith(
                color: hasFile ? AppColor.primaryBlue : (isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
