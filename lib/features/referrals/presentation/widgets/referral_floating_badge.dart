import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../screens/polaroid_refer_and_earn_screen.dart';

/// Floating 3D "Refer & Earn" Badge shown on Frame 00:00.
/// Displays the 3D rotating rosette badge with "REFER AND EARN" text and gold coin emblem.
class ReferralFloatingBadge extends StatefulWidget {
  final String? referralCode;
  final String? shareUrl;
  final String? userImageUrl;
  final String? userName;
  final VoidCallback? onTap;
  final double size;

  const ReferralFloatingBadge({
    super.key,
    this.referralCode,
    this.shareUrl,
    this.userImageUrl,
    this.userName,
    this.onTap,
    this.size = 80.0,
  });

  @override
  State<ReferralFloatingBadge> createState() => _ReferralFloatingBadgeState();
}

class _ReferralFloatingBadgeState extends State<ReferralFloatingBadge>
    with TickerProviderStateMixin {
  late final AnimationController _rotationController;
  late final AnimationController _floatController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // 1. Continuous smooth 360-degree rotation so "REFER AND EARN" text spins
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    // 2. Subtle organic breathing/pulse float animation
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.96, end: 1.04).animate(
      CurvedAnimation(
        parent: _floatController,
        curve: Curves.easeInOutSine,
      ),
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.onTap != null) {
      widget.onTap!();
      return;
    }

    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            PolaroidReferAndEarnScreen(
          referralCode: widget.referralCode,
          shareUrl: widget.shareUrl,
          userImageUrl: widget.userImageUrl,
          userName: widget.userName,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.92, end: 1.0).animate(
                CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                ),
              ),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: Listenable.merge([_rotationController, _floatController]),
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Transform.rotate(
              angle: _rotationController.value * 2 * math.pi,
              child: child,
            ),
          );
        },
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 18,
                spreadRadius: 2,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Image.asset(
            'assets/images/refer_and_earn_badge.png',
            width: widget.size,
            height: widget.size,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => _buildFallbackBadge(),
          ),
        ),
      ),
    );
  }

  Widget _buildFallbackBadge() {
    final s = widget.size * 0.9;
    return Container(
      width: s,
      height: s,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [
            Color(0xFF9DE800),
            Color(0xFF86D900),
            Color(0xFF67A800),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Circular Arc Text
          const Positioned(
            top: 8,
            child: Text(
              "REFER & EARN",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 8.5,
                letterSpacing: 0.8,
              ),
            ),
          ),
          // Coin Icon
          Container(
            width: 36,
            height: 36,
            margin: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                colors: [
                  Color(0xFFFFDF00),
                  Color(0xFFE5A600),
                  Color(0xFFB87800),
                ],
              ),
              border: Border.all(
                color: const Color(0xFFFFF275),
                width: 1.5,
              ),
            ),
            child: const Center(
              child: Text(
                "🪙",
                style: TextStyle(fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
