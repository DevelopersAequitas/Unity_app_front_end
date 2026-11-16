import 'package:flutter/foundation.dart';
import '../../app/app_config.dart';

enum Flavor { dev, prod }

enum Product { peers }

class AppEnvironment {
  static Product get product => Product.peers;

  static Flavor flavor = Flavor.prod;

  static const List<String> devEmails = [
    'usera125@gmail.com',
    'hardik@gmail.com',
    'harsh@gmail.com',
    'urvashi@gmail.com',
    'dhruvil@gmail.com',
    'jay@gmail.com',
    'chirag@gmail.com',
    'mohit@gmail.com',
    'rahul@gmail.com',
    'vinit@gmail.com',
    'vinitchavda222@gmail.com',
    'malichirag1369@gmail.com',
    'malichirag9248@gmail.com',
    'malichirag@gmail.com',
    'dipak.aequitas@gmail.com',
    'harshchauhanwork26@gmail.com',
    'worktrushalijambukiya@gmail.com',
    'rp913018@gmail.com',
  ];

  static const List<String> devPasswordEmails = [
    'usera125@gmail.com',
    'hardik@gmail.com',
    'harsh@gmail.com',
    'urvashi@gmail.com',
    'dhruvil@gmail.com',
    'jay@gmail.com',
    'trushali@gmail.com',
    'chirag@gmail.com',
    'mohit@gmail.com',
    'rahul@gmail.com',
    'vinit@gmail.com',
    'dev1@gmail.com',
    'dev2@gmail.com',
    'dev3@gmail.com',
    'test@gmail.com',
    'test1@gmail.com',
    'tester@gmail.com',
    'tester1@gmail.com',
  ];

  static const List<String> devPhones = [
    '916353025164',
    '6353025164',
    '919904978744',
    '9904978744',
    '9724636800',
    '9537639248',
    '919537639248',
    '919724636800',
    '919265898194',
    '9265898194',
    '9824811401',
    '919824811401',
    '919537639248',
  ];

  static bool isDevEmail(String? email) {
    if (!kDebugMode || email == null) return false;
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty) return false;
    return devEmails.any((e) => e.trim().toLowerCase() == normalized) ||
        devPasswordEmails.any((e) => e.trim().toLowerCase() == normalized);
  }

  static bool isDevPasswordEmail(String? email) {
    if (!kDebugMode || email == null) return false;
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty) return false;
    return devPasswordEmails.any((e) => e.trim().toLowerCase() == normalized);
  }

  static bool isDevPhone(String? phone) {
    if (!kDebugMode || phone == null) return false;
    final digits = phone.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.isEmpty || digits.length < 10) return false;
    final phoneLast10 = digits.substring(digits.length - 10);
    return devPhones.any((p) {
      final pDigits = p.replaceAll(RegExp(r'[^\d]'), '');
      if (pDigits.isEmpty) return false;
      final pLast10 = pDigits.length >= 10
          ? pDigits.substring(pDigits.length - 10)
          : pDigits;
      return digits == pDigits || phoneLast10 == pLast10;
    });
  }

  /// Strictly checks if a user identifier (email or phone) or active environment belongs to a verified dev account.
  /// Only active in Debug mode (`kDebugMode`).
  static bool isDevAccount({String? email, String? phone}) {
    if (!kDebugMode) return false;
    if (flavor == Flavor.dev) return true;
    return isDevEmail(email) || isDevPhone(phone);
  }

  /// Strictly adjusts AppEnvironment flavor based on user identifier (email or phone).
  /// Dev base URL is ONLY enabled in Debug mode (`kDebugMode`) for listed dev emails/phones.
  /// Non-dev accounts in Debug mode and all Release builds strictly use Production base URL.
  static void adjustEnvironmentForIdentifier(String? identifier, {String? phone}) {
    if (!kDebugMode) {
      flavor = Flavor.prod;
      return;
    }

    final cleanIdentifier = identifier?.trim() ?? '';
    final cleanPhone = phone?.trim() ?? '';
    if (cleanIdentifier.isEmpty && cleanPhone.isEmpty) {
      flavor = Flavor.prod;
      return;
    }

    final matchesDev =
        isDevEmail(cleanIdentifier) ||
        isDevPhone(cleanIdentifier) ||
        isDevEmail(cleanPhone) ||
        isDevPhone(cleanPhone);

    final label = cleanIdentifier.isNotEmpty ? cleanIdentifier : cleanPhone;
    if (matchesDev) {
      flavor = Flavor.dev;
      debugPrint(
        '[AppEnvironment] ⚡ Dev account detected in Debug Mode ($label) -> Switched to DEV base URL: $baseUrl',
      );
    } else {
      flavor = Flavor.prod;
      debugPrint(
        '[AppEnvironment] 🌐 Production account ($label) -> Using PROD base URL: $baseUrl',
      );
    }
  }

  /// Resets environment back to default Production base URL.
  static void resetToDefault() {
    flavor = Flavor.prod;
    debugPrint(
      '[AppEnvironment] 🔄 Environment reset to default base URL: $baseUrl',
    );
  }

  static String get baseUrl {
    final isDev = kDebugMode && flavor == Flavor.dev;
    if (AppConfig.isInitialized) {
      return isDev
          ? AppConfig.current.devBaseUrl
          : AppConfig.current.prodBaseUrl;
    }
    return isDev
        ? 'https://dev.peersunity.com/api/v1'
        : 'https://peersunity.com/api/v1';
  }

  static String get packageName => AppConfig.isInitialized
      ? AppConfig.current.androidPackageName
      : 'com.peers.peersunity';

  static String get playStoreUrl =>
      'https://play.google.com/store/apps/details?id=$packageName';

  static String get appStoreUrl => AppConfig.isInitialized
      ? AppConfig.current.appStoreUrl
      : 'https://apps.apple.com/in/app/peers-global-unity/id6739198477';

  static String get appStoreId =>
      AppConfig.isInitialized ? AppConfig.current.appStoreId : '6739198477';

  static String get appName => AppConfig.isInitialized
      ? AppConfig.current.appName
      : 'Peers Global Unity';

  static String get appScheme =>
      AppConfig.isInitialized ? AppConfig.current.appScheme : 'peersunity';

  static String get appDomain {
    final isDev = kDebugMode && flavor == Flavor.dev;
    if (AppConfig.isInitialized) {
      if (isDev && AppConfig.current.appDomain == 'peersunity.com') {
        return 'dev.peersunity.com';
      }
      return AppConfig.current.appDomain;
    }
    return isDev ? 'dev.peersunity.com' : 'peersunity.com';
  }

  /// 1. Peer Profile Deep Link
  static String getPeerProfileDeepLink(String peerId) {
    return Uri.https(appDomain, '/share', {
      'type': 'peer_profile',
      'id': peerId,
    }).toString();
  }

  /// 2. Post / Recognition Deep Link
  static String getPostDeepLink(String postId) {
    return Uri.https(appDomain, '/share', {
      'type': 'post',
      'id': postId,
    }).toString();
  }

  /// 3. Circle Deep Link
  static String getCircleDeepLink(String circleId) {
    return Uri.https(appDomain, '/share', {
      'type': 'circle',
      'id': circleId,
    }).toString();
  }

  /// 4. Join Circle Deep Link
  static String get joinCircleDeepLink =>
      'https://$appDomain/share?type=join_circle';

  /// 5. Connections Deep Link
  static String get connectionsDeepLink =>
      'https://$appDomain/share?type=connections';

  /// 6. Requests Deep Link
  static String get requestsDeepLink =>
      'https://$appDomain/share?type=requests';

  /// 7. Referral / Register Deep Link
  static String getRegisterDeepLink(String refCode, {String? peerId}) {
    final cleanCode = refCode.trim();
    if (cleanCode.isNotEmpty) {
      return 'https://$appDomain/register?ref=$cleanCode';
    }
    if (peerId != null && peerId.trim().isNotEmpty) {
      return 'https://$appDomain/register?ref=${peerId.trim()}';
    }
    return 'https://$appDomain/register';
  }

  /// 8. Unified Invite Deep Link
  static String getInviteDeepLink({required String refCode, String? peerId}) {
    return getRegisterDeepLink(refCode, peerId: peerId);
  }

  /// 8. Custom Scheme deep link to navigate directly to the Join Circle/Chapter tab
  static String get joinCircleSchemeLink => '$appScheme://join_circle';

  /// 9. Universal deep link URL to navigate directly to an event pass / QR screen
  static String getEventQrDeepLink(
    String eventId, {
    String? occurrenceId,
    String? registrationId,
  }) {
    final queryParams = <String, String>{'type': 'event_qr', 'id': eventId};
    if (occurrenceId != null && occurrenceId.isNotEmpty) {
      queryParams['occurrence_id'] = occurrenceId;
    }
    if (registrationId != null && registrationId.isNotEmpty) {
      queryParams['registration_id'] = registrationId;
    }
    return Uri.https(appDomain, '/share', queryParams).toString();
  }

  /// Custom Scheme deep link to navigate directly to an event pass / QR screen
  static String getEventQrSchemeLink(
    String eventId, {
    String? occurrenceId,
    String? registrationId,
  }) {
    final query = <String, String>{
      'id': eventId,
      if (occurrenceId != null && occurrenceId.isNotEmpty)
        'occurrence_id': occurrenceId,
      if (registrationId != null && registrationId.isNotEmpty)
        'registration_id': registrationId,
    };
    return Uri(
      scheme: appScheme,
      host: 'event_qr',
      queryParameters: query,
    ).toString();
  }

  /// 10. Testimonial Deep Link
  static String getTestimonialDeepLink({
    String? testimonialId,
    String? peerId,
    String? tab,
  }) {
    final queryParams = <String, String>{
      'type': 'testimonial',
      if (testimonialId != null && testimonialId.isNotEmpty)
        'id': testimonialId,
      if (peerId != null && peerId.isNotEmpty) 'peer_id': peerId,
      if (tab != null && tab.isNotEmpty) 'tab': tab,
    };
    return Uri.https(appDomain, '/share', queryParams).toString();
  }

  /// 11. Business Deal Deep Link
  static String getBusinessDealDeepLink({
    String? dealId,
    String? peerId,
    String? tab,
  }) {
    final queryParams = <String, String>{
      'type': 'business_deal',
      if (dealId != null && dealId.isNotEmpty) 'id': dealId,
      if (peerId != null && peerId.isNotEmpty) 'peer_id': peerId,
      if (tab != null && tab.isNotEmpty) 'tab': tab,
    };
    return Uri.https(appDomain, '/share', queryParams).toString();
  }

  /// 12. Referral Deep Link
  static String getReferralDeepLink({
    String? referralId,
    String? peerId,
    String? tab,
  }) {
    final queryParams = <String, String>{
      'type': 'referral',
      if (referralId != null && referralId.isNotEmpty) 'id': referralId,
      if (peerId != null && peerId.isNotEmpty) 'peer_id': peerId,
      if (tab != null && tab.isNotEmpty) 'tab': tab,
    };
    return Uri.https(appDomain, '/share', queryParams).toString();
  }

  /// 13. Requirement Deep Link
  static String getRequirementDeepLink(String requirementId) {
    return Uri.https(appDomain, '/share', {
      'type': 'requirement',
      'id': requirementId,
    }).toString();
  }

  /// 14. Event Deep Link
  static String getEventDeepLink(
    String eventId, {
    String? occurrenceId,
    String? refCode,
  }) {
    final cleanEventId = eventId.trim();
    final cleanOccId = occurrenceId?.trim();
    final cleanRefCode = refCode?.trim();
    final effectiveId = cleanEventId.isNotEmpty
        ? cleanEventId
        : (cleanOccId != null && cleanOccId.isNotEmpty ? cleanOccId : '');

    final queryParams = <String, String>{
      'type': 'event',
      if (effectiveId.isNotEmpty) 'id': effectiveId,
      if (cleanOccId != null &&
          cleanOccId.isNotEmpty &&
          cleanOccId != effectiveId)
        'occurrence_id': cleanOccId,
      if (cleanRefCode != null && cleanRefCode.isNotEmpty) 'ref': cleanRefCode,
    };
    return Uri.https(appDomain, '/share', queryParams).toString();
  }

  /// 15. Ask / Open Asks Deep Link
  static String getAskDeepLink(String askId, {String? tab}) {
    final queryParams = <String, String>{
      'type': 'ask',
      'id': askId,
      if (tab != null && tab.isNotEmpty) 'tab': tab,
    };
    return Uri.https(appDomain, '/share', queryParams).toString();
  }

  /// 16. Shorts / Peer Intro Video Deep Link
  static String getShortsDeepLink({String? videoId, String? peerId}) {
    final queryParams = <String, String>{
      'type': 'intro',
      if (videoId != null && videoId.isNotEmpty) 'id': videoId,
      if (peerId != null && peerId.isNotEmpty) 'peer_id': peerId,
    };
    return Uri.https(appDomain, '/share', queryParams).toString();
  }

  /// 18. Become a Leader / Leadership Role Deep Link
  static String get becomeLeaderDeepLink =>
      'https://$appDomain/share?type=become_leader';

  /// Custom Scheme deep link to navigate directly to the Become a Leader screen
  static String get becomeLeaderSchemeLink => '$appScheme://become_leader';
}
