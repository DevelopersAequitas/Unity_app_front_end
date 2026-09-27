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
        // Dark Dim Background with Cutout
        ColorFiltered(
          colorFilter: ColorFilter.mode(
            Colors.black.withValues(alpha: 0.65),
            BlendMode.srcOut,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: Colors.black,
                  backgroundBlendMode: BlendMode.dstOut,
                ),
              ),
              Center(
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Corner Frame Brackets
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            children: [
              _buildCorner(top: 0, left: 0, isTop: true, isLeft: true),
              _buildCorner(top: 0, right: 0, isTop: true, isLeft: false),
              _buildCorner(bottom: 0, left: 0, isTop: false, isLeft: true),
              _buildCorner(bottom: 0, right: 0, isTop: false, isLeft: false),
            ],
          ),
        ),

        // Animated Laser Beam Line
        SizedBox(
          width: size - 24,
          height: size - 24,
          child: AnimatedBuilder(
            animation: _laserAnimation,
            builder: (context, child) {
              return Align(
                alignment: Alignment(0, (_laserAnimation.value * 2) - 1),
                child: Container(
                  height: 2.5,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColor.primaryBlue.withValues(alpha: 0.0),
                        AppColor.primaryBlue,
                        AppColor.primaryPink,
                        AppColor.primaryPink.withValues(alpha: 0.0),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColor.primaryBlue.withValues(alpha: 0.6),
                        blurRadius: 6,
                        spreadRadius: 1,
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
