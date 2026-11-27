import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../cache/app_cache_keys.dart';
import '../cache/hive_cache_store.dart';
import '../constants/app_environment.dart';
import 'deep_link_service.dart';

class DeferredReferralService {
  DeferredReferralService._();
  static final DeferredReferralService instance = DeferredReferralService._();

  static const MethodChannel _androidChannel =
      MethodChannel('com.peers.peersunity/install_referrer');

  /// Runs on app startup to retrieve and apply deferred install referrer on Android / iOS
  Future<void> checkAndApplyDeferredReferral() async {
    try {
      // 1. Skip if user is already logged in
      final token = await HiveCacheStore().get<String>(
        AppCacheBoxes.authBox,
        AppCacheKeys.authToken,
      );
      if (token != null && token.trim().isNotEmpty) return;

      // 2. If a referral code was already queued or cached, keep it active
      final existingCode = await HiveCacheStore().get<String>(
        AppCacheBoxes.authBox,
        'pending_referral_code',
      );
      if (existingCode != null && existingCode.trim().isNotEmpty) {
        DeepLinkService.instance.queueReferralCode(existingCode);
        return;
      }

      // 3. Skip if deferred referral check was already completed in a prior launch
      final hasChecked = await HiveCacheStore().get<bool>(
        AppCacheBoxes.authBox,
        'deferred_referral_checked',
      );
      if (hasChecked == true) return;

      String? foundCode;

      // A. Android: Check Google Play Install Referrer
      if (!kIsWeb && Platform.isAndroid) {
        try {
          final String? rawReferrer =
              await _androidChannel.invokeMethod<String>('getInstallReferrer');
          if (rawReferrer != null && rawReferrer.trim().isNotEmpty) {
            debugPrint('[DeferredReferral] Raw Android Install Referrer: $rawReferrer');
            foundCode = extractReferralCode(rawReferrer);
          }
        } catch (e) {
          debugPrint('[DeferredReferral] Error fetching Android install referrer: $e');
        }
      }

      // B. iOS: Check Clipboard
      if (!kIsWeb && Platform.isIOS && (foundCode == null || foundCode.isEmpty)) {
        foundCode = await checkClipboardReferral();
      }

      if (foundCode != null && foundCode.trim().isNotEmpty) {
        final cleanCode = foundCode.trim().toUpperCase();
        debugPrint('[DeferredReferral] 🎯 Found deferred referral code: $cleanCode');
        DeepLinkService.instance.queueReferralCode(cleanCode);
        await HiveCacheStore().set(
          AppCacheBoxes.authBox,
          'pending_referral_code',
          cleanCode,
        );
      }

      await HiveCacheStore().set(
        AppCacheBoxes.authBox,
        'deferred_referral_checked',
        true,
      );
    } catch (e) {
      debugPrint('[DeferredReferral] Error in checkAndApplyDeferredReferral: $e');
    }
  }

  /// Checks clipboard for referral code or invitation link (particularly useful on iOS)
  Future<String?> checkClipboardReferral() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      final text = data?.text?.trim();
      if (text != null && text.isNotEmpty) {
        return extractReferralCode(text);
      }
    } catch (e) {
      debugPrint('[DeferredReferral] Error checking clipboard: $e');
    }
    return null;
  }

  /// Extracts a referral code from a raw install referrer string, URL, or plain text
  static String? extractReferralCode(String raw) {
    if (raw.trim().isEmpty) return null;

    final decoded = Uri.decodeComponent(raw).trim();
    if (decoded.isEmpty) return null;

    // 1. Query parameters (e.g. ref=CHIRA61609 or utm_source=...&ref=CHIRA61609)
    if (decoded.contains('ref=') || decoded.contains('code=')) {
      final uriString = decoded.startsWith('http://') ||
              decoded.startsWith('https://') ||
              decoded.startsWith('peersunity://')
          ? decoded
          : '${AppEnvironment.deepLinkBaseUrl}/?$decoded';

      final uri = Uri.tryParse(uriString);
      if (uri != null) {
        final code = uri.queryParameters['ref'] ?? uri.queryParameters['code'];
        if (code != null && code.trim().isNotEmpty) {
          return code.trim().toUpperCase();
        }
      }
    }

    // 2. Path-based links (e.g. https://peersglobal.com/app/register/CHIRA61609)
    if (decoded.startsWith('http://') ||
        decoded.startsWith('https://') ||
        decoded.startsWith('peersunity://')) {
      final uri = Uri.tryParse(decoded);
      if (uri != null) {
        final code = uri.queryParameters['ref'] ?? uri.queryParameters['code'];
        if (code != null && code.trim().isNotEmpty) {
          return code.trim().toUpperCase();
        }
        final segments = DeepLinkService.normalizeDeepLinkSegments(uri);
        if (segments.isNotEmpty) {
          final first = segments.first.toLowerCase();
          if ((first == 'register' || first == 'invite' || first == 'join') &&
              segments.length > 1) {
            final code = segments[1].trim();
            if (code.isNotEmpty) return code.toUpperCase();
          }
        }
      }
    }

    // 3. Plain referral code (e.g. "CHIRA61609")
    // Peers referral codes are 4-15 alphanumeric characters without special symbols
    final cleanAlphaNum = decoded.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
    if (cleanAlphaNum == decoded && decoded.length >= 4 && decoded.length <= 15) {
      return decoded.toUpperCase();
    }

    return null;
  }
}
