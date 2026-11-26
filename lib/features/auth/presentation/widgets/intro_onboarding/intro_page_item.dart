import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_color.dart';
import '../../../../../core/theme/app_typography.dart';

class IntroPageItem extends StatelessWidget {
  final String imageAsset;
  final String title;
  final String description;

  const IntroPageItem({
    super.key,
    required this.imageAsset,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final textSecondary = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),
          // Illustration / App Asset
          Container(
            height: 240,
            constraints: const BoxConstraints(maxHeight: 260),
            child: imageAsset.endsWith('.svg')
                ? SvgPicture.asset(
                    imageAsset,
                    fit: BoxFit.contain,
                    placeholderBuilder: (_) => const Icon(
                      Icons.hub_outlined,
                      size: 100,
                      color: AppColor.primaryBlue,
                    ),
                  )
                : Image.asset(
                    imageAsset,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.hub_outlined,
                      size: 100,
                      color: AppColor.primaryBlue,
                    ),
                  ),
          ),
          const SizedBox(height: 32),
          // Heading
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.displayMedium.copyWith(
              color: textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          // Description
          Text(
            description,
            textAlign: TextAlign.center,
            style: AppTypography.bodyLarge.copyWith(
              color: textSecondary,
              fontWeight: FontWeight.w400,
              height: 1.5,
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
