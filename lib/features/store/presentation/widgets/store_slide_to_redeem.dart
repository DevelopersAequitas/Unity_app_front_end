import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'store_coin_celebration.dart';

/// CRED-Style "Slide to Redeem" interactive slider for store checkout.
/// Features progressive haptic feedback ticks, an authentic 3D coin knob,
/// smooth spring snap-back physics, and audio celebration on confirmation.
/// Built with 100% responsive constraints to prevent RenderFlex overflows on any screen size.
class StoreSlideToRedeem extends StatefulWidget {
  final int totalCoins;
  final bool isEnabled;
  final bool isLoading;
  final VoidCallback onConfirmed;
  final String? disabledMessage;
  final VoidCallback? onDisabledTap;
  final String? label;

  const StoreSlideToRedeem({
    super.key,
    required this.totalCoins,
    required this.isEnabled,
    required this.onConfirmed,
    this.isLoading = false,
    this.disabledMessage,
    this.onDisabledTap,
    this.label,
  });

  @override
  State<StoreSlideToRedeem> createState() => _StoreSlideToRedeemState();
}

class _StoreSlideToRedeemState extends State<StoreSlideToRedeem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _resetController;
  late Animation<double> _resetAnimation;

  double _dragX = 0.0;
  bool _isLocked = false;
  int _lastMilestone = 0;

  static const double _trackHeight = 56.0;
  static const double _knobSize = 46.0;
  static const double _trackPadding = 5.0;

  @override
  void initState() {
    super.initState();
    _resetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
  }

  @override
  void didUpdateWidget(covariant StoreSlideToRedeem oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If loading finished or failed, reset the slider if it was locked
    if (oldWidget.isLoading && !widget.isLoading && _isLocked) {
      _resetSlider();
    }
  }

  @override
  void dispose() {
    _resetController.dispose();
    super.dispose();
  }

  void _resetSlider() {
    _resetAnimation = Tween<double>(begin: _dragX, end: 0.0).animate(
      CurvedAnimation(parent: _resetController, curve: Curves.easeOutBack),
    )..addListener(() {
        setState(() {
          _dragX = _resetAnimation.value;
        });
      });
    _resetController.forward(from: 0.0).then((_) {
      if (mounted) {
        setState(() {
          _isLocked = false;
          _lastMilestone = 0;
        });
      }
    });
  }

  void _onDragUpdate(DragUpdateDetails details, double maxDrag) {
    if (!widget.isEnabled || widget.isLoading || _isLocked) return;

    setState(() {
      _dragX = (_dragX + details.delta.dx).clamp(0.0, maxDrag);
    });

    final progress = maxDrag > 0 ? _dragX / maxDrag : 0.0;

    // Progressive Haptic Feedback (CRED signature feel at 25%, 50%, 75%)
    if (progress >= 0.75 && _lastMilestone < 3) {
      _lastMilestone = 3;
      HapticFeedback.selectionClick();
    } else if (progress >= 0.50 && progress < 0.75 && _lastMilestone < 2) {
      _lastMilestone = 2;
      HapticFeedback.selectionClick();
    } else if (progress >= 0.25 && progress < 0.50 && _lastMilestone < 1) {
      _lastMilestone = 1;
      HapticFeedback.selectionClick();
    } else if (progress < 0.25) {
      _lastMilestone = 0;
    }

    // Lock-in at 88% threshold
    if (progress >= 0.88 && !_isLocked) {
      _isLocked = true;
      _dragX = maxDrag;
      StoreCelebrationAudio.playCoinClink();
      HapticFeedback.heavyImpact();
      widget.onConfirmed();
    }
  }

  void _onDragEnd(DragEndDetails details, double maxDrag) {
    if (!widget.isEnabled || widget.isLoading) return;
    if (!_isLocked) {
      _resetSlider();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!widget.isEnabled) {
      return InkWell(
        onTap: widget.onDisabledTap,
        borderRadius: BorderRadius.circular(_trackHeight / 2),
        child: Container(
          height: _trackHeight,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E222D) : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(_trackHeight / 2),
            border: Border.all(
              color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 18,
                color: Color(0xFFF59E0B),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  widget.disabledMessage ?? 'Insufficient Unity Coins',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFF59E0B),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final maxDrag = (totalWidth - _knobSize - (_trackPadding * 2)).clamp(0.0, totalWidth);
        final progress = maxDrag > 0 ? (_dragX / maxDrag).clamp(0.0, 1.0) : 0.0;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragUpdate: (details) =>
              _onDragUpdate(details, maxDrag),
          onHorizontalDragEnd: (details) =>
              _onDragEnd(details, maxDrag),
          child: Container(
            height: _trackHeight,
            width: totalWidth,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [
                        const Color(0xFF0F172A),
                        const Color(0xFF1E1B4B),
                      ]
                    : [
                        const Color(0xFF0F172A),
                        const Color(0xFF1E293B),
                      ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(_trackHeight / 2),
              border: Border.all(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.20),
                  blurRadius: 14,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                // 1. Progress Fill Trail behind the knob
                if (progress > 0)
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: (_dragX + _knobSize + _trackPadding).clamp(0.0, totalWidth),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF10B981).withValues(alpha: 0.35),
                            const Color(0xFFF59E0B).withValues(alpha: 0.40),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(_trackHeight / 2),
                      ),
                    ),
                  ),

                // 2. Track Prompt Text (Fades out as knob advances)
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Center(
                      child: Opacity(
                        opacity: (1.0 - (progress * 1.6)).clamp(0.0, 1.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                widget.label ?? 'Slide to Redeem (${widget.totalCoins} Coins)',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  letterSpacing: 0.2,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.keyboard_double_arrow_right_rounded,
                              size: 18,
                              color: Color(0xFFFBBF24),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // 3. Sliding Golden Knob
                Positioned(
                  left: _trackPadding + _dragX,
                  child: Container(
                    width: _knobSize,
                    height: _knobSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFFDE68A),
                          Color(0xFFF59E0B),
                          Color(0xFFD97706),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.8),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFF59E0B).withValues(
                            alpha: 0.50,
                          ),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: widget.isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : _isLocked
                              ? const Icon(
                                  Icons.check_rounded,
                                  color: Colors.white,
                                  size: 24,
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Image.asset(
                                      'assets/images/coin.png',
                                      width: 20,
                                      height: 20,
                                    ),
                                    const SizedBox(width: 1),
                                    const Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 11,
                                      color: Color(0xFF78350F),
                                    ),
                                  ],
                                ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
