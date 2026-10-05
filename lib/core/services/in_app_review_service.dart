import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';

/// Service for prompting Google Play In-App Review (Android) and StoreKit Rating (iOS)
/// directly inside the app without navigating away to an external browser or store page.
class InAppReviewService {
  static final InAppReview _inAppReview = InAppReview.instance;

  /// Requests the native in-app review bottom sheet / dialog.
  /// 
  /// On Android: Prompts the native Google Play In-App Review bottom sheet.
  /// On iOS: Prompts Apple's SKStoreReviewController dialog.
  static Future<void> requestReview({bool fallbackToStoreListing = false}) async {
    try {
      final isAvailable = await _inAppReview.isAvailable();
      if (isAvailable) {
        debugPrint('[InAppReviewService] Requesting native in-app review...');
        await _inAppReview.requestReview();
      } else if (fallbackToStoreListing) {
        debugPrint('[InAppReviewService] In-app review unavailable; opening store listing...');
        await _inAppReview.openStoreListing();
      } else {
        debugPrint('[InAppReviewService] In-app review is not available on this device/environment.');
      }
    } catch (e, stack) {
      debugPrint('[InAppReviewService] Error requesting in-app review: $e\n$stack');
      if (fallbackToStoreListing) {
        try {
          await _inAppReview.openStoreListing();
        } catch (_) {}
      }
    }
  }

  /// Explicitly open the store listing page (Play Store / App Store)
  static Future<void> openStoreListing() async {
    try {
      await _inAppReview.openStoreListing();
    } catch (e) {
      debugPrint('[InAppReviewService] Error opening store listing: $e');
    }
  }
}
