import 'package:flutter/material.dart';

/// Screen background for the QR feature featuring a soft, light
/// top-left to bottom-right Blue to Pink/Red gradient.
class LiquidGlassBackground extends StatelessWidget {
  final Widget child;

  const LiquidGlassBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [
                  Color(0xFF0B1120),
                  Color(0xFF171738),
                  Color(0xFF261024),
                ]
              : const [
                  Color(0xFFEBF3FF), // Soft airy sky blue
                  Color(0xFFF3E8FF), // Soft airy lavender
                  Color(0xFFFFEDF0), // Soft airy blush pink
                ],
        ),
      ),
      child: child,
    );
  }
}




