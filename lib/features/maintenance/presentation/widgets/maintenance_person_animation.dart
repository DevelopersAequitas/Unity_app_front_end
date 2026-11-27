import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:unity_app/core/theme/app_color.dart';

/// A 60fps custom-animated illustration of a person/engineer actively doing
/// maintenance at a workstation with animated rotating gears, typing hands, and sparks.
class MaintenancePersonAnimation extends StatefulWidget {
  final double size;

  const MaintenancePersonAnimation({super.key, this.size = 220});

  @override
  State<MaintenancePersonAnimation> createState() =>
      _MaintenancePersonAnimationState();
}

class _MaintenancePersonAnimationState extends State<MaintenancePersonAnimation>
    with TickerProviderStateMixin {
  late final AnimationController _continuousController;
  late final AnimationController _typingController;
  late final AnimationController _floatController;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();

    // Rotates gears and drives particle cycles (8 seconds loop)
    _continuousController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    // Fast typing & small movements (700ms loop)
    _typingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);

    // Gentle floating for character & laptop (2.6 seconds loop)
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);

    // Glowing aura expansion (1.8 seconds loop)
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _continuousController.dispose();
    _typingController.dispose();
    _floatController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;

    return SizedBox(
      width: s,
      height: s,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 1. Ambient Pulsing Radial Aura
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, _) {
              final scale = 0.88 + (_pulseController.value * 0.12);
              final opacity = 0.12 + (_pulseController.value * 0.08);

              return Transform.scale(
                scale: scale,
                child: Container(
                  width: s * 0.90,
                  height: s * 0.90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColor.primaryBlue.withValues(alpha: opacity),
                        AppColor.primaryPink.withValues(alpha: opacity * 0.65),
                        Colors.transparent,
                      ],
                      stops: const [0.25, 0.65, 1.0],
                    ),
                  ),
                ),
              );
            },
          ),

          // 2. Meshing Rotating Gears Background
          AnimatedBuilder(
            animation: _continuousController,
            builder: (context, _) {
              final angle = _continuousController.value * 2 * math.pi;
              return CustomPaint(
                size: Size(s, s),
                painter: _GearsAndParticlesPainter(
                  angle: angle,
                  pulse: _pulseController.value,
                ),
              );
            },
          ),

          // 3. Central Animated Character & Laptop
          AnimatedBuilder(
            animation: Listenable.merge([_floatController, _typingController]),
            builder: (context, _) {
              final floatY = math.sin(_floatController.value * math.pi) * 3.5;
              final typingOffset = _typingController.value * 2.0;

              return Transform.translate(
                offset: Offset(0, floatY),
                child: CustomPaint(
                  size: Size(s * 0.80, s * 0.80),
                  painter: _EngineerCharacterPainter(
                    typingOffset: typingOffset,
                    headBob: math.sin(_typingController.value * math.pi * 2) * 1.5,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Draws rotating mechanical gears and floating sparkle particles
class _GearsAndParticlesPainter extends CustomPainter {
  final double angle;
  final double pulse;

  _GearsAndParticlesPainter({required this.angle, required this.pulse});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Large Blue Gear (Top-Right)
    final gear1Center = Offset(center.dx + size.width * 0.28, center.dy - size.height * 0.26);
    _drawGear(
      canvas: canvas,
      center: gear1Center,
      radius: size.width * 0.16,
      teeth: 10,
      toothDepth: size.width * 0.03,
      rotation: angle,
      color: AppColor.primaryBlue.withValues(alpha: 0.16),
      holeRadius: size.width * 0.06,
    );

    // Smaller Pink Gear meshing (Top-Center-Right)
    final gear2Center = Offset(center.dx + size.width * 0.08, center.dy - size.height * 0.35);
    _drawGear(
      canvas: canvas,
      center: gear2Center,
      radius: size.width * 0.11,
      teeth: 7,
      toothDepth: size.width * 0.024,
      rotation: -angle * 1.4,
      color: AppColor.primaryPink.withValues(alpha: 0.16),
      holeRadius: size.width * 0.04,
    );

    // Ambient floating sparkle dots
    final paintDot = Paint()..style = PaintingStyle.fill;
    final particles = [
      Offset(center.dx - size.width * 0.34, center.dy - size.height * 0.10),
      Offset(center.dx - size.width * 0.26, center.dy + size.height * 0.25),
      Offset(center.dx + size.width * 0.32, center.dy + size.height * 0.12),
      Offset(center.dx + size.width * 0.22, center.dy + size.height * 0.32),
      Offset(center.dx - size.width * 0.15, center.dy - size.height * 0.32),
    ];

    for (int i = 0; i < particles.length; i++) {
      final p = particles[i];
      final osc = math.sin(angle + (i * 1.3)) * 0.5 + 0.5;
      final radius = 2.2 + (osc * 2.2);
      paintDot.color = (i.isEven ? AppColor.primaryBlue : AppColor.primaryPink)
          .withValues(alpha: 0.22 + (osc * 0.42));
      canvas.drawCircle(p, radius, paintDot);
    }
  }

  void _drawGear({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required int teeth,
    required double toothDepth,
    required double rotation,
    required Color color,
    required double holeRadius,
  }) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    final angleStep = (2 * math.pi) / teeth;
    final halfStep = angleStep / 2;
    final quarterStep = angleStep / 4;

    for (int i = 0; i < teeth; i++) {
      final curAngle = rotation + (i * angleStep);

      // Outer tooth corners
      final rOuter = radius + toothDepth;
      final a1 = curAngle - quarterStep;
      final a2 = curAngle + quarterStep;

      // Inner root corners
      final rInner = radius;
      final a3 = curAngle + halfStep - quarterStep;
      final a4 = curAngle + halfStep + quarterStep;

      if (i == 0) {
        path.moveTo(center.dx + rInner * math.cos(a1), center.dy + rInner * math.sin(a1));
      }

      path.lineTo(center.dx + rOuter * math.cos(a1), center.dy + rOuter * math.sin(a1));
      path.lineTo(center.dx + rOuter * math.cos(a2), center.dy + rOuter * math.sin(a2));
      path.lineTo(center.dx + rInner * math.cos(a3), center.dy + rInner * math.sin(a3));
      path.lineTo(center.dx + rInner * math.cos(a4), center.dy + rInner * math.sin(a4));
    }
    path.close();

    // Central hole cutout
    final holePath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: holeRadius));
    final gearWithHole = Path.combine(PathOperation.difference, path, holePath);

    canvas.drawPath(gearWithHole, paint);
  }

  @override
  bool shouldRepaint(covariant _GearsAndParticlesPainter oldDelegate) {
    return oldDelegate.angle != angle || oldDelegate.pulse != pulse;
  }
}

/// Custom painter for the engineer character sitting at desk with glowing laptop & tools
class _EngineerCharacterPainter extends CustomPainter {
  final double typingOffset;
  final double headBob;

  _EngineerCharacterPainter({
    required this.typingOffset,
    required this.headBob,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // 1. Desk Base Surface
    final deskY = cy + size.height * 0.22;
    final deskPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFE2E8F0),
          Color(0xFFCBD5E1),
          Color(0xFF94A3B8),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(cx - size.width * 0.42, deskY, size.width * 0.84, 9));

    final deskRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - size.width * 0.42, deskY, size.width * 0.84, 9),
      const Radius.circular(5),
    );
    canvas.drawRRect(deskRRect, deskPaint);

    // Desk shadow underneath
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.05)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, deskY + 11), width: size.width * 0.72, height: 10),
      shadowPaint,
    );

    // 2. Character Torso & Hoodie
    final torsoTop = cy + headBob - 10;
    final bodyPaint = Paint()
      ..shader = AppColor.brandGradient.createShader(
        Rect.fromLTWH(cx - 34, torsoTop, 68, 58),
      );

    final torsoPath = Path()
      ..moveTo(cx - 23, torsoTop)
      ..lineTo(cx + 23, torsoTop)
      ..lineTo(cx + 32, deskY)
      ..lineTo(cx - 32, deskY)
      ..close();
    canvas.drawPath(torsoPath, bodyPaint);

    // Hoodie collar accent
    final collarPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, torsoTop + 2), width: 20, height: 15),
      0,
      math.pi,
      false,
      collarPaint,
    );

    // 3. Character Head & Hair
    final headCenter = Offset(cx, cy - size.height * 0.16 + headBob);
    final skinPaint = Paint()..color = const Color(0xFFFCD34D); // Warm friendly tone
    canvas.drawCircle(headCenter, 21, skinPaint);

    // Hair / Cap (Stylish dark Navy/Blue)
    final hairPaint = Paint()..color = const Color(0xFF0F172A);
    final hairPath = Path()
      ..addArc(
        Rect.fromCircle(center: headCenter, radius: 22),
        math.pi * 0.8,
        math.pi * 1.4,
      )
      ..lineTo(headCenter.dx + 22, headCenter.dy - 6)
      ..quadraticBezierTo(
        headCenter.dx,
        headCenter.dy - 11,
        headCenter.dx - 22,
        headCenter.dy - 6,
      )
      ..close();
    canvas.drawPath(hairPath, hairPaint);

    // Glasses
    final glassesPaint = Paint()
      ..color = AppColor.primaryBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    // Left lens
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(headCenter.dx - 13, headCenter.dy - 2, 10, 8),
        const Radius.circular(3),
      ),
      glassesPaint,
    );
    // Right lens
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(headCenter.dx + 3, headCenter.dy - 2, 10, 8),
        const Radius.circular(3),
      ),
      glassesPaint,
    );
    // Bridge
    canvas.drawLine(
      Offset(headCenter.dx - 3, headCenter.dy + 2),
      Offset(headCenter.dx + 3, headCenter.dy + 2),
      glassesPaint,
    );

    // Gentle smile
    final smilePaint = Paint()
      ..color = const Color(0xFF78350F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(headCenter.dx, headCenter.dy + 10), width: 9, height: 5),
      0.1,
      math.pi - 0.2,
      false,
      smilePaint,
    );

    // 4. Laptop Base & Screen Glow
    final laptopY = deskY - 4;
    final laptopBaseRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - 34, laptopY, 68, 5.5),
      const Radius.circular(3),
    );
    canvas.drawRRect(
      laptopBaseRect,
      Paint()..color = const Color(0xFF334155),
    );

    // Laptop Open Screen (Slanted backward)
    final screenPath = Path()
      ..moveTo(cx - 30, laptopY)
      ..lineTo(cx - 26, laptopY - 38)
      ..lineTo(cx + 26, laptopY - 38)
      ..lineTo(cx + 30, laptopY)
      ..close();

    // Dark screen bezel
    canvas.drawPath(screenPath, Paint()..color = const Color(0xFF1E293B));

    // Glowing display inside screen
    final innerScreenPath = Path()
      ..moveTo(cx - 27, laptopY - 2)
      ..lineTo(cx - 24, laptopY - 36)
      ..lineTo(cx + 24, laptopY - 36)
      ..lineTo(cx + 27, laptopY - 2)
      ..close();

    final screenGlowPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF38BDF8),
          Color(0xFF818CF8),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(cx - 28, laptopY - 38, 56, 38));
    canvas.drawPath(innerScreenPath, screenGlowPaint);

    // Animated Code lines on laptop screen
    final codePaint1 = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    final codePaint2 = Paint()
      ..color = const Color(0xFFFDE047)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    final codePaint3 = Paint()
      ..color = const Color(0xFF4ADE80)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(cx - 18, laptopY - 28), Offset(cx - 4, laptopY - 28), codePaint1);
    canvas.drawLine(Offset(cx - 18, laptopY - 22), Offset(cx + 10, laptopY - 22), codePaint2);
    canvas.drawLine(Offset(cx - 18, laptopY - 15), Offset(cx - 6, laptopY - 15), codePaint3);
    canvas.drawLine(Offset(cx - 18, laptopY - 8), Offset(cx + 8, laptopY - 8), codePaint1);

    // 5. Typing Arms and Hands (Active tapping)
    final armPaint = Paint()
      ..color = AppColor.primaryBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.5
      ..strokeCap = StrokeCap.round;

    final handPaint = Paint()..color = const Color(0xFFFCD34D);

    // Left arm & hand
    final leftHandY = laptopY - 2 - typingOffset;
    final leftArmPath = Path()
      ..moveTo(cx - 23, torsoTop + 14)
      ..quadraticBezierTo(cx - 36, cy + 10, cx - 17, leftHandY);
    canvas.drawPath(leftArmPath, armPaint);
    canvas.drawCircle(Offset(cx - 17, leftHandY), 4.8, handPaint);

    // Right arm & hand (Alternating tap)
    final rightHandY = laptopY - 2 - (2.0 - typingOffset);
    final rightArmPath = Path()
      ..moveTo(cx + 23, torsoTop + 14)
      ..quadraticBezierTo(cx + 36, cy + 10, cx + 17, rightHandY);
    canvas.drawPath(rightArmPath, armPaint);
    canvas.drawCircle(Offset(cx + 17, rightHandY), 4.8, handPaint);

    // 6. Floating Animated Wrench on Side (Doing system maintenance)
    _drawFloatingWrench(canvas, cx + size.width * 0.28, cy + headBob * 1.2);
  }

  void _drawFloatingWrench(Canvas canvas, double x, double y) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(-math.pi / 5 + (typingOffset * 0.12));

    final wrenchBodyPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF94A3B8),
          Color(0xFF64748B),
          Color(0xFF475569),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(const Rect.fromLTWH(-5, -22, 10, 44));

    // Wrench handle
    final handleRRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-3.5, -13, 7, 28),
      const Radius.circular(3.5),
    );
    canvas.drawRRect(handleRRect, wrenchBodyPaint);

    // Wrench C-head
    final headPath = Path()
      ..addOval(const Rect.fromLTWH(-11, -24, 22, 18))
      ..close();
    final notch = Path()
      ..addRect(const Rect.fromLTWH(-4.5, -28, 9, 13))
      ..close();
    final wrenchHead = Path.combine(PathOperation.difference, headPath, notch);
    canvas.drawPath(wrenchHead, wrenchBodyPaint);

    // Sparkle star at wrench tip
    final sparkPaint = Paint()
      ..color = const Color(0xFFFBBF24)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(const Offset(5, -24), 2.2, sparkPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _EngineerCharacterPainter oldDelegate) {
    return oldDelegate.typingOffset != typingOffset || oldDelegate.headBob != headBob;
  }
}
