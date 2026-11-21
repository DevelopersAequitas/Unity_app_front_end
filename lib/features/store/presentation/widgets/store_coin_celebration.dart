import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Audio and haptic feedback helper for Peers Store actions.
class StoreCelebrationAudio {
  static AudioPlayer? _player;

  /// Play a crisp metallic coin clink + haptic tick on Add to Cart / Increment
  static Future<void> playCoinClink() async {
    try {
      HapticFeedback.mediumImpact();
      _player ??= AudioPlayer();
      await _player!.stop();
      await _player!.play(
        AssetSource('sounds/peers_woodblock.wav'),
        volume: 0.65,
      );
    } catch (_) {
      HapticFeedback.selectionClick();
    }
  }

  /// Play celebration sound + heavy haptic pulse on Order Confirmed
  static Future<void> playSuccessFanfare() async {
    try {
      HapticFeedback.heavyImpact();
      _player ??= AudioPlayer();
      await _player!.stop();
      await _player!.play(
        AssetSource('sounds/peers_woodblock.wav'),
        volume: 1.0,
      );
    } catch (_) {
      HapticFeedback.heavyImpact();
    }
  }
}

/// Floating Micro-Burst of Golden Coins & Sparkles right at the button tap point.
class StoreCoinBurstOverlay {
  static void show(
    BuildContext context, {
    Offset? position,
    GlobalKey? widgetKey,
  }) {
    Offset origin = position ?? const Offset(200, 400);

    if (widgetKey != null) {
      final renderBox =
          widgetKey.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox != null && renderBox.hasSize) {
        final boxPos = renderBox.localToGlobal(Offset.zero);
        origin = Offset(
          boxPos.dx + renderBox.size.width / 2,
          boxPos.dy + renderBox.size.height / 2,
        );
      }
    }

    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    StoreCelebrationAudio.playCoinClink();

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _CoinBurstParticleField(
        origin: origin,
        onComplete: () {
          try {
            entry.remove();
          } catch (_) {}
        },
      ),
    );

    overlay.insert(entry);
  }
}

class _CoinParticle {
  final double angle;
  final double distance;
  final double size;
  final double rotation;
  final int type; // 0 = Coin, 1 = Gold Star, 2 = Sparkle Dot

  const _CoinParticle({
    required this.angle,
    required this.distance,
    required this.size,
    required this.rotation,
    required this.type,
  });
}

class _CoinBurstParticleField extends StatefulWidget {
  final Offset origin;
  final VoidCallback onComplete;

  const _CoinBurstParticleField({
    required this.origin,
    required this.onComplete,
  });

  @override
  State<_CoinBurstParticleField> createState() =>
      _CoinBurstParticleFieldState();
}

class _CoinBurstParticleFieldState extends State<_CoinBurstParticleField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_CoinParticle> _particles;

  @override
  void initState() {
    super.initState();
    final random = math.Random();
    _particles = List.generate(8, (i) {
      // Fan out mostly upwards between -145 deg and -35 deg
      final angle = -math.pi * (0.20 + 0.60 * (i / 7.0)) +
          (random.nextDouble() - 0.5) * 0.25;
      final dist = 38.0 + random.nextDouble() * 32.0;
      final size = 12.0 + random.nextDouble() * 7.0;
      final rotation = (random.nextDouble() - 0.5) * 2.5 * math.pi;
      final type = i % 3; // mix of coins, stars, dots
      return _CoinParticle(
        angle: angle,
        distance: dist,
        size: size,
        rotation: rotation,
        type: type,
      );
    });

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _controller.forward().then((_) => widget.onComplete());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          final easeProgress = Curves.easeOutCubic.transform(t);
          final opacity = (1.0 - Curves.easeIn.transform(t)).clamp(0.0, 1.0);

          return Stack(
            children: [
              ..._particles.map((p) {
                final currentDist = p.distance * easeProgress;
                // Add gentle gravity drop towards end of trajectory
                final gravity = 20.0 * (t * t);
                final dx = widget.origin.dx +
                    math.cos(p.angle) * currentDist -
                    (p.size / 2);
                final dy = widget.origin.dy +
                    math.sin(p.angle) * currentDist +
                    gravity -
                    (p.size / 2);

                return Positioned(
                  left: dx,
                  top: dy,
                  child: Opacity(
                    opacity: opacity,
                    child: Transform.rotate(
                      angle: p.rotation * t,
                      child: _buildParticleWidget(p),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }

  Widget _buildParticleWidget(_CoinParticle p) {
    if (p.type == 0) {
      // 🪙 Authentic Mini Unity Coin
      return Image.asset(
        'assets/images/coin.png',
        width: p.size,
        height: p.size,
      );
    } else if (p.type == 1) {
      // ✦ Golden Sparkle Star
      return Icon(
        Icons.auto_awesome_rounded,
        size: p.size,
        color: const Color(0xFFFBBF24),
      );
    } else {
      // ● Glowing Amber Bead
      return Container(
        width: p.size * 0.7,
        height: p.size * 0.7,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFF59E0B),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.6),
              blurRadius: 4,
            ),
          ],
        ),
      );
    }
  }
}

/// Full screen confetti and golden coin shower for the Order Success screen.
class StoreConfettiCelebrationView extends StatefulWidget {
  const StoreConfettiCelebrationView({super.key});

  @override
  State<StoreConfettiCelebrationView> createState() =>
      _StoreConfettiCelebrationViewState();
}

class _StoreConfettiCelebrationViewState
    extends State<StoreConfettiCelebrationView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_ConfettiItem> _items;

  @override
  void initState() {
    super.initState();
    StoreCelebrationAudio.playSuccessFanfare();

    final random = math.Random();
    _items = List.generate(42, (i) {
      final startX = random.nextDouble();
      final speed = 0.65 + random.nextDouble() * 0.70;
      final size = 11.0 + random.nextDouble() * 9.0;
      final isCoin = i % 3 == 0;
      final color = [
        const Color(0xFFFBBF24), // Gold
        const Color(0xFF10B981), // Emerald
        const Color(0xFF1D4ED8), // Peers Blue
        const Color(0xFFE11D48), // Crimson Pink
      ][i % 4];
      final driftPhase = random.nextDouble() * 2 * math.pi;

      return _ConfettiItem(
        startX: startX,
        speed: speed,
        size: size,
        isCoin: isCoin,
        color: color,
        driftPhase: driftPhase,
      );
    });

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          final opacity = t > 0.75
              ? (1.0 - ((t - 0.75) / 0.25)).clamp(0.0, 1.0)
              : 1.0;

          if (t >= 1.0) return const SizedBox.shrink();

          return Stack(
            children: [
              ..._items.map((item) {
                final yProgress = (t * item.speed * 1.3).clamp(0.0, 1.2);
                final top = yProgress * (size.height + 40) - 20;
                final drift = math.sin(t * 5 + item.driftPhase) * 24.0;
                final left = item.startX * size.width + drift;

                return Positioned(
                  left: left,
                  top: top,
                  child: Opacity(
                    opacity: opacity,
                    child: Transform.rotate(
                      angle: t * 4 * math.pi + item.driftPhase,
                      child: item.isCoin
                          ? Image.asset(
                              'assets/images/coin.png',
                              width: item.size,
                              height: item.size,
                            )
                          : Container(
                              width: item.size,
                              height: item.size * 0.45,
                              decoration: BoxDecoration(
                                color: item.color,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class _ConfettiItem {
  final double startX;
  final double speed;
  final double size;
  final bool isCoin;
  final Color color;
  final double driftPhase;

  const _ConfettiItem({
    required this.startX,
    required this.speed,
    required this.size,
    required this.isCoin,
    required this.color,
    required this.driftPhase,
  });
}
