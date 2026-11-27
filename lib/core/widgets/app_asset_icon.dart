import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/app_color.dart';

/// Unified widget to render either 2D vector SVGs or bitmap images with smooth fallbacks.
class AppAssetIcon extends StatelessWidget {
  final String assetPath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final IconData? fallbackIcon;
  final Color? fallbackColor;
  final double? fallbackSize;
  final Widget? fallbackWidget;

  const AppAssetIcon({
    super.key,
    required this.assetPath,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.fallbackIcon,
    this.fallbackColor,
    this.fallbackSize,
    this.fallbackWidget,
  });

  @override
  Widget build(BuildContext context) {
    final cleanPath = assetPath.trim();
    if (cleanPath.isEmpty) {
      return _buildFallback();
    }

    if (cleanPath.toLowerCase().endsWith('.svg')) {
      return SvgPicture.asset(
        cleanPath,
        width: width,
        height: height,
        fit: fit,
        placeholderBuilder: (_) => _buildFallback(),
      );
    }

    return Image.asset(
      cleanPath,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => _buildFallback(),
    );
  }

  Widget _buildFallback() {
    if (fallbackWidget != null) return fallbackWidget!;
    if (fallbackIcon != null) {
      return Icon(
        fallbackIcon,
        size: fallbackSize ?? (width != null ? width! * 0.75 : 24),
        color: fallbackColor ?? AppColor.primaryBlue,
      );
    }
    return SizedBox(width: width, height: height);
  }
}
