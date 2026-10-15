import 'package:flutter/material.dart';
import '../services/shorebird_update_service.dart';
import 'shorebird_update_banner.dart';

/// A global wrapper that displays a non-intrusive floating banner at the top
/// when a Shorebird update has been downloaded and is ready to apply.
class ShorebirdUpdateOverlay extends StatefulWidget {
  final Widget child;

  const ShorebirdUpdateOverlay({super.key, required this.child});

  @override
  State<ShorebirdUpdateOverlay> createState() => _ShorebirdUpdateOverlayState();
}

class _ShorebirdUpdateOverlayState extends State<ShorebirdUpdateOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;

  bool _isDismissedForSession = false;

  @override
  void initState() {
    super.initState();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, -1), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _animController,
        curve: Curves.easeInOut,
        reverseCurve: Curves.easeInOut,
      ),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeInOut,
    );

    ShorebirdUpdateService.instance.stateNotifier.addListener(_onStateChanged);
    _checkInitialState();
  }

  void _checkInitialState() {
    final state = ShorebirdUpdateService.instance.currentState;
    if ((state.isRestartRequired || state.isDownloading) && !_isDismissedForSession) {
      _animController.forward();
    }
  }

  void _onStateChanged() {
    if (!mounted) return;
    final state = ShorebirdUpdateService.instance.currentState;

    if (state.isRestartRequired || state.isDownloading) {
      if (!_isDismissedForSession) {
        _animController.forward();
      }
    } else {
      _isDismissedForSession = false;
      _animController.reverse();
    }
  }

  @override
  void dispose() {
    ShorebirdUpdateService.instance.stateNotifier.removeListener(
      _onStateChanged,
    );
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: ValueListenableBuilder<ShorebirdState>(
            valueListenable: ShorebirdUpdateService.instance.stateNotifier,
            builder: (context, state, _) {
              if (_isDismissedForSession ||
                  (!state.isRestartRequired && !state.isDownloading)) {
                return const SizedBox.shrink();
              }

              return SlideTransition(
                position: _slideAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Material(
                    color: Colors.transparent,
                    child: ShorebirdUpdateBanner(
                      state: state,
                      onDismiss: () {
                        setState(() {
                          _isDismissedForSession = true;
                        });
                        _animController.reverse();
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
