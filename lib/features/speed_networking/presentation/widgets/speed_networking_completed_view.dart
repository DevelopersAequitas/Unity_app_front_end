import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../app/app_config.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/responsive_container.dart';

class SpeedNetworkingCompletedView extends StatefulWidget {
  final String message;
  final int roundsCompleted;
  final VoidCallback onExit;

  const SpeedNetworkingCompletedView({
    super.key,
    required this.message,
    required this.roundsCompleted,
    required this.onExit,
  });

  @override
  State<SpeedNetworkingCompletedView> createState() =>
      _SpeedNetworkingCompletedViewState();
}

class _SpeedNetworkingCompletedViewState
    extends State<SpeedNetworkingCompletedView>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _rotateController;
  late final AnimationController _breathController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();

    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();

    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotateController.dispose();
    _breathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final textSecondary = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    final logoPath = AppConfig.isInitialized
        ? AppConfig.current.logoPath
        : 'assets/logo/peers_global_logo.png';

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: isDark ? AppColor.darkBgGradient : AppColor.lightBgGradient,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: ResponsiveContainer(
            maxWidth: 520,
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 12),

                // Peers Global Branded Header Tag
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColor.darkSurface : AppColor.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark
                          ? AppColor.darkBorder
                          : AppColor.lightBorder,
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.2 : 0.04,
                        ),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Pulsing Success Indicator
                      AnimatedBuilder(
                        animation: _breathController,
                        builder: (context, _) {
                          return Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AppColor.brandGradient,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColor.primaryPink.withValues(
                                    alpha:
                                        0.35 + (_breathController.value * 0.4),
                                  ),
                                  blurRadius: 6 + (_breathController.value * 4),
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.check_rounded,
                                size: 10,
                                color: Colors.white,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      ShaderMask(
                        shaderCallback: (bounds) =>
                            AppColor.brandGradient.createShader(bounds),
                        child: const Text(
                          'PEERS GLOBAL • SESSION COMPLETED',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColor.white,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 38),

                // Animated Celebratory Badge Section
                SizedBox(
                  width: 220,
                  height: 220,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer Pulsing Ripple Waves
                      ...List.generate(3, (index) {
                        return AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, _) {
                            final waveOffset = index * 0.333;
                            final progress =
                                (_pulseController.value + waveOffset) % 1.0;
                            final size = 90.0 + (progress * 125.0);
                            final opacity =
                                (1.0 - progress).clamp(0.0, 1.0) * 0.45;

                            return Container(
                              width: size,
                              height: size,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color:
                                      (index % 2 == 0
                                              ? AppColor.primaryPink
                                              : AppColor.primaryBlue)
                                          .withValues(alpha: opacity),
                                  width: 1.5,
                                ),
                                gradient: RadialGradient(
                                  colors: [
                                    (index % 2 == 0
                                            ? AppColor.primaryPink
                                            : AppColor.primaryBlue)
                                        .withValues(alpha: opacity * 0.3),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      }),

                      // Rotating Gradient Ring
                      AnimatedBuilder(
                        animation: _rotateController,
                        builder: (context, _) {
                          return Transform.rotate(
                            angle: _rotateController.value * 2 * math.pi,
                            child: Container(
                              width: 106,
                              height: 106,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: SweepGradient(
                                  colors: [
                                    AppColor.primaryPink,
                                    AppColor.primaryBlue,
                                    AppColor.primaryPink.withValues(alpha: 0.1),
                                    Colors.transparent,
                                    AppColor.primaryPink,
                                  ],
                                  stops: const [0.0, 0.4, 0.7, 0.85, 1.0],
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      // Central White Badge with Peers Global Logo & Breathing Scale
                      AnimatedBuilder(
                        animation: _breathController,
                        builder: (context, _) {
                          final scale = 0.97 + (_breathController.value * 0.06);
                          return Transform.scale(
                            scale: scale,
                            child: SizedBox(
                              width: 96,
                              height: 96,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    width: 92,
                                    height: 92,
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColor.white,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColor.primaryPink
                                              .withValues(
                                                alpha:
                                                    0.35 +
                                                    (_breathController.value *
                                                        0.2),
                                              ),
                                          blurRadius:
                                              20 +
                                              (_breathController.value * 10),
                                          spreadRadius: 2,
                                          offset: const Offset(0, 4),
                                        ),
                                        BoxShadow(
                                          color: AppColor.primaryBlue
                                              .withValues(alpha: 0.25),
                                          blurRadius: 15,
                                          spreadRadius: -2,
                                        ),
                                      ],
                                    ),
                                    child: Image.asset(
                                      logoPath,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  // Success Check Badge Overlay
                                  Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: AppColor.brandGradient,
                                        border: Border.all(
                                          color: AppColor.white,
                                          width: 2.5,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColor.primaryPink
                                                .withValues(alpha: 0.4),
                                            blurRadius: 6,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: const Center(
                                        child: Icon(
                                          Icons.check_rounded,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // Title
                Text(
                  'Session Completed!',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: textPrimary,
                    letterSpacing: -0.3,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 10),

                // Dynamic Status Message from backend
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    widget.message.isNotEmpty
                        ? widget.message
                        : 'All speed networking rounds have concluded. Great conversations and connections made!',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: textSecondary,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                const SizedBox(height: 20),

                // Connections Counter Pill
                if (widget.roundsCompleted > 0) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? AppColor.darkSurface : AppColor.white,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: isDark
                            ? AppColor.darkBorder
                            : AppColor.lightBorder,
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark ? 0.2 : 0.04,
                          ),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.handshake_rounded,
                          color: AppColor.primaryPink,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${widget.roundsCompleted} ${widget.roundsCompleted == 1 ? "peer connection" : "peer connections"} made',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                ] else
                  const SizedBox(height: 10),

                // Next Steps Tip Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark ? AppColor.darkSurface : AppColor.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark
                          ? AppColor.darkBorder
                          : AppColor.lightBorder,
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.15 : 0.03,
                        ),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColor.primaryPink.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.rocket_launch_rounded,
                          color: AppColor.primaryPink,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Next Steps with Your Peers',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Keep the momentum going! Head to P2P Meetings to schedule a dedicated 1-to-1 follow-up with your new peers.',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: textSecondary,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 36),

                // Exit to Home Button (Branded Gradient Primary Action)
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: widget.onExit,
                    borderRadius: BorderRadius.circular(28),
                    child: Container(
                      width: 230,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: AppColor.brandGradient,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: AppColor.primaryPink.withValues(alpha: 0.35),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.home_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'Exit to Home',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
