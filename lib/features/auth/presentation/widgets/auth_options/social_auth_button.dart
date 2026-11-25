import 'package:flutter/material.dart';
import '../../../../../core/theme/app_color.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/pressable_scale.dart';

class SocialAuthButton extends StatelessWidget {
  final String label;
  final Widget icon;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? textColor;
  final BorderSide? border;

  const SocialAuthButton({
    super.key,
    required this.label,
    required this.icon,
    this.onPressed,
    this.isLoading = false,
    this.backgroundColor,
    this.textColor,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    // Facebook option temporarily commented out / disabled
    if (label.toLowerCase().contains('facebook')) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultBg = isDark ? AppColor.darkSurface : Colors.white;
    final defaultText =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final defaultBorder = BorderSide(
      color: isDark ? AppColor.darkBorder : const Color(0xFFE2E8F0),
      width: 1.2,
    );

    return PressableScale(
      onPressed: isLoading ? null : onPressed,
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            backgroundColor: backgroundColor ?? defaultBg,
            side: border ?? defaultBorder,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(26),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColor.primaryBlue),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(width: 24, height: 24, child: Center(child: icon)),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        label,
                        style: AppTypography.titleMedium.copyWith(
                          fontSize: 16,
                          color: textColor ?? defaultText,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
