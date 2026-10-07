import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';

class QrViewfinderOverlay extends StatefulWidget {
  final double cutOutSize;

  const QrViewfinderOverlay({super.key, this.cutOutSize = 260.0});

  @override
  State<QrViewfinderOverlay> createState() => _QrViewfinderOverlayState();
}

class _QrViewfinderOverlayState extends State<QrViewfinderOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _laserAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _laserAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.cutOutSize;

    return Stack(
      alignment: Alignment.center,
      children: [
        // Corner Frame Brackets
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            children: [
              _buildCorner(top: 10, left: 10, isTop: true, isLeft: true),
              _buildCorner(top: 10, right: 10, isTop: true, isLeft: false),
              _buildCorner(bottom: 10, left: 10, isTop: false, isLeft: true),
              _buildCorner(bottom: 10, right: 10, isTop: false, isLeft: false),
            ],
          ),
        ),

        // Animated Laser Beam Line
        SizedBox(
          width: size - 32,
          height: size - 32,
          child: AnimatedBuilder(
            animation: _laserAnimation,
            builder: (context, child) {
              return Align(
                alignment: Alignment(0, (_laserAnimation.value * 2) - 1),
                child: Container(
                  height: 3,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0x001D4ED8),
                        AppColor.primaryBlue,
                        AppColor.primaryPink,
                        Color(0x00E11D48),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColor.primaryPink.withValues(alpha: 0.75),
                        blurRadius: 8,
                        spreadRadius: 1.5,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }


  Widget _buildCorner({
    double? top,
    double? bottom,
    double? left,
    double? right,
    required bool isTop,
    required bool isLeft,
  }) {
    const length = 24.0;
    const thickness = 3.5;
    const radius = 12.0;

    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Container(
        width: length,
        height: length,
        decoration: BoxDecoration(
          border: Border(
            top: isTop
                ? const BorderSide(color: AppColor.primaryBlue, width: thickness)
                : BorderSide.none,
            bottom: !isTop
                ? const BorderSide(color: AppColor.primaryBlue, width: thickness)
                : BorderSide.none,
            left: isLeft
                ? const BorderSide(color: AppColor.primaryBlue, width: thickness)
                : BorderSide.none,
            right: !isLeft
                ? const BorderSide(color: AppColor.primaryBlue, width: thickness)
                : BorderSide.none,
          ),
          borderRadius: BorderRadius.only(
            topLeft: isTop && isLeft ? const Radius.circular(radius) : Radius.zero,
            topRight: isTop && !isLeft ? const Radius.circular(radius) : Radius.zero,
            bottomLeft: !isTop && isLeft ? const Radius.circular(radius) : Radius.zero,
            bottomRight: !isTop && !isLeft ? const Radius.circular(radius) : Radius.zero,
          ),
        ),
      ),
    );
  }
}
