import 'dart:math' as math;
import 'package:flutter/widgets.dart';

/// Extension on [BuildContext] to retrieve safe bottom padding that accounts for
/// hardware/virtual system navigation bars (e.g. Android 3-button navigation, gesture pill)
/// as well as the soft keyboard (viewInsets).
extension AppInsetsExtension on BuildContext {
  /// The true bottom window inset for the system navigation bar (3-button or gesture bar).
  /// Uses the maximum of `padding.bottom` and `viewPadding.bottom` so that it is never 0
  /// even when an ancestor widget (like Scaffold) has consumed `padding.bottom`.
  double get safeBottomInset {
    final media = MediaQuery.of(this);
    return math.max(media.padding.bottom, media.viewPadding.bottom);
  }

  /// Safe bottom padding for bottom sheets, modals, and persistent bottom buttons.
  /// Combines keyboard height (`viewInsets.bottom`) and system navigation bar (`safeBottomInset`)
  /// plus [additional] padding (default 16.0).
  ///
  /// When keyboard is up: `viewInsets.bottom + additional`.
  /// When keyboard is down: `safeBottomInset + additional`.
  double safeBottomWithKeyboard([double additional = 16.0]) {
    final media = MediaQuery.of(this);
    final sysBottom = math.max(media.padding.bottom, media.viewPadding.bottom);
    return math.max(media.viewInsets.bottom, sysBottom) + additional;
  }
}
