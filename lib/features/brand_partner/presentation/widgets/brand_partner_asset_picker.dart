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
    final textSec = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Brand Creatives',
          style: AppTypography.titleMedium.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Upload your official logo and promotional showcase banner.',
          style: AppTypography.bodySmall.copyWith(color: textSec),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _AssetBox(
                label: 'Brand Logo',
                filePath: logoPath,
                icon: Icons.image_outlined,
                onTap: () async {
                  FocusScope.of(context).unfocus();
                  final file = await AppImagePickerHelper.pickProfilePhoto(
                    context,
                  );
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
                  FocusScope.of(context).unfocus();
                  final file = await AppImagePickerHelper.pickCoverPhoto(
                    context,
                  );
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

  const _AssetBox({
    required this.label,
    required this.filePath,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasFile = filePath != null && filePath!.isNotEmpty;
    final textSec = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    final border = hasFile
        ? const Color(0xFF10B981)
        : (isDark ? AppColor.darkBorder : AppColor.lightBorder);

    final bg = hasFile
        ? (isDark
              ? const Color(0xFF064E3B).withValues(alpha: 0.18)
              : const Color(0xFFF0FDF4))
        : (isDark ? AppColor.darkSurface : AppColor.lightSurface);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 84),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border, width: hasFile ? 1.2 : 1.0),
        ),
        child: hasFile
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: Color(0xFFDCFCE7),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: Color(0xFF16A34A),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          label,
                          style: AppTypography.labelSmall.copyWith(
                            color: isDark
                                ? AppColor.darkTextPrimary
                                : AppColor.lightTextPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 11.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Uploaded',
                        style: TextStyle(
                          color: Color(0xFF16A34A),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '• Change',
                        style: TextStyle(color: textSec, fontSize: 10),
                      ),
                    ],
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColor.primaryBlue.withValues(alpha: 0.12)
                          : const Color(0xFFEFF6FF),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      size: 15,
                      color: AppColor.primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    style: AppTypography.labelSmall.copyWith(
                      color: isDark
                          ? AppColor.darkTextPrimary
                          : AppColor.lightTextPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 1),
                  Text(
                    'Tap to upload',
                    style: AppTypography.labelSmall.copyWith(
                      color: textSec,
                      fontSize: 9.5,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
