import 'package:flutter_test/flutter_test.dart';
import 'package:unity_app/app/app_config.dart';
import 'package:unity_app/app/configs/peers_global_config.dart';
import 'package:unity_app/core/constants/api_endpoints.dart';
import 'package:unity_app/core/constants/app_environment.dart';
import 'package:unity_app/core/services/deep_link_service.dart';
import 'package:unity_app/core/services/deferred_referral_service.dart';
import 'package:unity_app/core/utils/invite_share_helper.dart';

void main() {
  group('API domain & base URL configuration', () {
    test('uses updated production and development base URLs', () {
      expect(
        AppEnvironment.defaultProdBaseUrl,
        'https://unity.peersglobal.com/api/v1',
      );
      expect(
        AppEnvironment.defaultDevBaseUrl,
        'https://dev.unity.peersglobal.com/api/v1',
      );
      expect(AppEnvironment.defaultProdDomain, 'unity.peersglobal.com');
      expect(AppEnvironment.defaultDevDomain, 'dev.unity.peersglobal.com');

      expect(peersGlobalProdConfig.appDomain, 'unity.peersglobal.com');
      expect(
        peersGlobalProdConfig.prodBaseUrl,
        'https://unity.peersglobal.com/api/v1',
      );
      expect(
        peersGlobalProdConfig.devBaseUrl,
        'https://dev.unity.peersglobal.com/api/v1',
      );

      expect(peersGlobalDevConfig.appDomain, 'dev.unity.peersglobal.com');
      expect(
        peersGlobalDevConfig.devBaseUrl,
        'https://dev.unity.peersglobal.com/api/v1',
      );
      expect(
        peersGlobalDevConfig.prodBaseUrl,
        'https://unity.peersglobal.com/api/v1',
      );

      expect(AppConfig.defaultProdConfig.appDomain, 'unity.peersglobal.com');
      expect(
        AppConfig.defaultProdConfig.prodBaseUrl,
        'https://unity.peersglobal.com/api/v1',
      );
      expect(
        AppConfig.defaultProdConfig.devBaseUrl,
        'https://dev.unity.peersglobal.com/api/v1',
      );
    });

    test('appleCallbackUrl follows active ApiEndpoints.baseUrl', () {
      expect(ApiEndpoints.appleCallbackUrl, endsWith('/api/v1/auth/apple/callback'));
      expect(
        ApiEndpoints.appleCallbackUrl,
        anyOf(
          'https://unity.peersglobal.com/api/v1/auth/apple/callback',
          'https://dev.unity.peersglobal.com/api/v1/auth/apple/callback',
        ),
      );
    });
  });

  group('Deep link & share URL configuration (peersglobal.com/app)', () {
    test('builds outbound deep links on https://peersglobal.com/app', () {
      expect(AppEnvironment.deepLinkHost, 'peersglobal.com');
      expect(AppEnvironment.deepLinkPathPrefix, '/app');
      expect(AppEnvironment.deepLinkBaseUrl, 'https://peersglobal.com/app');

      expect(
        AppEnvironment.getPeerProfileDeepLink('42'),
        'https://peersglobal.com/app/share?type=peer_profile&id=42',
      );
      expect(
        AppEnvironment.getPostDeepLink('99'),
        'https://peersglobal.com/app/share?type=post&id=99',
      );
      expect(
        AppEnvironment.getEventDeepLink('15', refCode: 'CHIRA13046'),
        'https://peersglobal.com/app/share?type=event&id=15&ref=CHIRA13046',
      );
      expect(
        AppEnvironment.getRegisterDeepLink('CHIRA13046'),
        'https://peersglobal.com/app/register?ref=CHIRA13046',
      );
      expect(
        AppEnvironment.getRegisterDeepLink(''),
        'https://peersglobal.com/app/register',
      );
      expect(
        AppEnvironment.joinCircleDeepLink,
        'https://peersglobal.com/app/share?type=join_circle',
      );
      expect(
        AppEnvironment.becomeLeaderDeepLink,
        'https://peersglobal.com/app/share?type=become_leader',
      );

      expect(
        InviteShareHelper.registrationBaseUrl,
        'https://peersglobal.com/app/register',
      );
      expect(
        InviteShareHelper.getReferralUrl('CHIRA13046'),
        'https://peersglobal.com/app/register?ref=CHIRA13046',
      );
    });

    test('DeepLinkService.normalizeDeepLinkSegments strips leading /app', () {
      expect(
        DeepLinkService.normalizeDeepLinkSegments(
          Uri.parse('https://peersglobal.com/app/share?type=post&id=42'),
        ),
        ['share'],
      );
      expect(
        DeepLinkService.normalizeDeepLinkSegments(
          Uri.parse('https://peersglobal.com/app/register/CODE123'),
        ),
        ['register', 'CODE123'],
      );
      expect(
        DeepLinkService.normalizeDeepLinkSegments(
          Uri.parse('https://peersglobal.com/app/post/99'),
        ),
        ['post', '99'],
      );
      expect(
        DeepLinkService.normalizeDeepLinkSegments(
          Uri.parse('https://peersglobal.com/app'),
        ),
        isEmpty,
      );
    });

    test('DeferredReferralService.extractReferralCode parses /app links and legacy links', () {
      expect(
        DeferredReferralService.extractReferralCode(
          'https://peersglobal.com/app/register?ref=CHIRA61609',
        ),
        'CHIRA61609',
      );
      expect(
        DeferredReferralService.extractReferralCode(
          'https://peersglobal.com/app/register/CHIRA61609',
        ),
        'CHIRA61609',
      );
      expect(
        DeferredReferralService.extractReferralCode(
          'https://peersglobal.com/app/invite/ABC1234',
        ),
        'ABC1234',
      );
      expect(
        DeferredReferralService.extractReferralCode('ref=CHIRA61609'),
        'CHIRA61609',
      );
      expect(
        DeferredReferralService.extractReferralCode(
          'https://peersunity.com/register/CHIRA61609',
        ),
        'CHIRA61609',
      );
    });
  });
}
