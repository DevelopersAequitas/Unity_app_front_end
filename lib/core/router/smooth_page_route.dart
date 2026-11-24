import 'package:flutter/material.dart';

enum SmoothTransitionType { fade, fadeScale, slideFade }

/// A smooth, high-performance page route transition builder.
class SmoothPageRoute<T> extends PageRouteBuilder<T> {
  final SmoothTransitionType transitionType;

  SmoothPageRoute({
    required WidgetBuilder builder,
    super.settings,
    this.transitionType = SmoothTransitionType.slideFade,
    Duration duration = const Duration(milliseconds: 320),
    Duration reverseDuration = const Duration(milliseconds: 260),
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionDuration: duration,
          reverseTransitionDuration: reverseDuration,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            switch (transitionType) {
              case SmoothTransitionType.fade:
                return FadeTransition(
                  opacity: CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeInOutCubic,
                  ),
                  child: child,
                );

              case SmoothTransitionType.fadeScale:
                final curved = CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                );
                final scale =
                    Tween<double>(begin: 0.97, end: 1.0).animate(curved);
                return FadeTransition(
                  opacity: curved,
                  child: ScaleTransition(scale: scale, child: child),
                );

              case SmoothTransitionType.slideFade:
                final curved = CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                  reverseCurve: Curves.easeInCubic,
                );
                final slide = Tween<Offset>(
                  begin: const Offset(0.06, 0.0),
                  end: Offset.zero,
                ).animate(curved);
                return FadeTransition(
                  opacity: curved,
                  child: SlideTransition(
                    position: slide,
                    child: child,
                  ),
                );
            }
          },
        );

  factory SmoothPageRoute.fade({
    required WidgetBuilder builder,
    RouteSettings? settings,
    Duration duration = const Duration(milliseconds: 360),
  }) {
    return SmoothPageRoute(
      builder: builder,
      settings: settings,
      transitionType: SmoothTransitionType.fadeScale,
      duration: duration,
    );
  }

  factory SmoothPageRoute.slideFade({
    required WidgetBuilder builder,
    RouteSettings? settings,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return SmoothPageRoute(
      builder: builder,
      settings: settings,
      transitionType: SmoothTransitionType.slideFade,
      duration: duration,
    );
  }
}
