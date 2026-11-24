import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A lightweight, tactile micro-interaction wrapper widget.
/// Uses [Listener] to reliably capture pointer events and animate scale/opacity
/// regardless of whether the child is a custom container or a framework button.
class PressableScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final double pressedScale;
  final Duration duration;
  final bool enableHaptics;

  const PressableScale({
    super.key,
    required this.child,
    this.onPressed,
    this.pressedScale = 0.96,
    this.duration = const Duration(milliseconds: 110),
    this.enableHaptics = true,
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _isPressed = false;

  void _onPointerDown(PointerDownEvent _) {
    if (widget.onPressed == null) return;
    if (widget.enableHaptics) {
      HapticFeedback.lightImpact();
    }
    setState(() => _isPressed = true);
  }

  void _onPointerUp(PointerUpEvent _) {
    if (_isPressed) {
      setState(() => _isPressed = false);
    }
  }

  void _onPointerCancel(PointerCancelEvent _) {
    if (_isPressed) {
      setState(() => _isPressed = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.onPressed != null;

    return AnimatedScale(
      scale: _isPressed ? widget.pressedScale : 1.0,
      duration: widget.duration,
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: _isPressed ? 0.92 : 1.0,
        duration: widget.duration,
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: isEnabled ? _onPointerDown : null,
          onPointerUp: _onPointerUp,
          onPointerCancel: _onPointerCancel,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onPressed,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
