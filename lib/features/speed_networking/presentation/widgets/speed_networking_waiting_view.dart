import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../app/app_config.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/responsive_container.dart';

class SpeedNetworkingWaitingView extends StatefulWidget {
  final int attendeesCount;
  final String message;
  final VoidCallback onLeave;
  final VoidCallback? onOpenBlockedPeers;

  const SpeedNetworkingWaitingView({
    super.key,
    required this.attendeesCount,
    required this.message,
    required this.onLeave,
    this.onOpenBlockedPeers,
  });

  @override
  State<SpeedNetworkingWaitingView> createState() =>
      _SpeedNetworkingWaitingViewState();
}

class _SpeedNetworkingWaitingViewState extends State<SpeedNetworkingWaitingView>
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
        // Clean signature app background gradient without any muddy red wash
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
                      // Live Red Indicator
                      AnimatedBuilder(
                        animation: _breathController,
                        builder: (context, _) {
                          return Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColor.primaryPink,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColor.primaryPink.withValues(
                                    alpha:
                                        0.4 + (_breathController.value * 0.5),
                                  ),
                                  blurRadius: 4 + (_breathController.value * 6),
                                  spreadRadius:
                                      1 + (_breathController.value * 2),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      ShaderMask(
                        shaderCallback: (bounds) =>
                            AppColor.brandGradient.createShader(bounds),
                        child: const Text(
                          'PEERS GLOBAL • SPEED COLLABORATION',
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

                // Animated Peers Global Radar & Logo Section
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
                            child: Container(
                              width: 92,
                              height: 92,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColor.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColor.primaryPink.withValues(
                                      alpha:
                                          0.35 +
                                          (_breathController.value * 0.2),
                                    ),
                                    blurRadius:
                                        20 + (_breathController.value * 10),
                                    spreadRadius: 2,
                                    offset: const Offset(0, 4),
                                  ),
                                  BoxShadow(
                                    color: AppColor.primaryBlue.withValues(
                                      alpha: 0.25,
                                    ),
                                    blurRadius: 15,
                                    spreadRadius: -2,
                                  ),
                                ],
                              ),
                              child: Image.asset(logoPath, fit: BoxFit.contain),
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
                  'Finding Your Next Match',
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
                        : 'Looking for an available peer in this session...',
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

                // Active Attendees Counter Pill with clean contrast
                if (widget.attendeesCount > 0)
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
                          Icons.groups_rounded,
                          color: AppColor.primaryPink,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${widget.attendeesCount} peers active in session',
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

                // Micro Tip Card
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
                          Icons.tips_and_updates_rounded,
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
                              'Quick Tip for Founders',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Give a 30-second elevator pitch, discuss synergies, and exchange details before time runs out!',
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

                const SizedBox(height: 32),

                if (widget.onOpenBlockedPeers != null) ...[
                  TextButton.icon(
                    onPressed: widget.onOpenBlockedPeers,
                    icon: const Icon(
                      Icons.block_outlined,
                      size: 18,
                      color: AppColor.error,
                    ),
                    label: Text(
                      'Blocked Peers',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],

                // Leave Waiting Room Button (High Contrast, Solid Surface, No Blending)
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: widget.onLeave,
                    borderRadius: BorderRadius.circular(28),
                    child: Container(
                      width: 230,
                      height: 48,
                      decoration: BoxDecoration(
                        color: isDark ? AppColor.darkSurface : AppColor.white,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF3B4354)
                              : const Color(0xFFCBD5E1),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: isDark ? 0.35 : 0.08,
                            ),
                            blurRadius: 12,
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
                              color: AppColor.primaryPink.withValues(
                                alpha: 0.14,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.logout_rounded,
                                color: AppColor.primaryPink,
                                size: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Leave Waiting Room',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: textPrimary,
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
