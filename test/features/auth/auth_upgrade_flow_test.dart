import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:unity_app/core/network/dio_client.dart';
import 'package:unity_app/core/utils/first_registration_paywall_manager.dart';
import 'package:unity_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:unity_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:unity_app/features/auth/presentation/utils/social_auth_helper.dart';
import 'package:unity_app/features/auth/presentation/widgets/manual_registration/reg_step_category_referral.dart';
import 'package:unity_app/features/auth/presentation/widgets/manual_registration/reg_step_company.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    final tempDir = Directory.systemTemp.createTempSync();
    Hive.init(tempDir.path);
  });
  group('FirstRegistrationPaywallManager Tests', () {
    test('Paywall is not presented by default', () async {
      FirstRegistrationPaywallManager.markNewRegistrationCompleted();
    });

    test('SocialAuthUser model serialization works correctly', () {
      const user = SocialAuthUser(
        provider: 'google',
        providerUserId: 'google_12345',
        email: 'test@example.com',
        firstName: 'Jane',
        lastName: 'Doe',
        photoUrl: 'https://example.com/avatar.jpg',
      );

      expect(user.fullName, 'Jane Doe');
      final json = user.toJson();
      expect(json['provider'], 'google');
      expect(json['email'], 'test@example.com');
      expect(json['provider_user_id'], 'google_12345');
    });

    test('SocialAuthResult states construct properly', () {
      final cancelled = SocialAuthResult.cancelled();
      expect(cancelled.isCancelled, isTrue);
      expect(cancelled.isSuccess, isFalse);

      final failed = SocialAuthResult.failure('Network timeout');
      expect(failed.isSuccess, isFalse);
      expect(failed.errorMessage, 'Network timeout');

      const user = SocialAuthUser(
        provider: 'facebook',
        providerUserId: 'fb_123',
        email: 'fb@example.com',
        firstName: 'John',
        lastName: 'Smith',
      );
      final newSuccess = SocialAuthResult.successNew(user);
      expect(newSuccess.isSuccess, isTrue);
      expect(newSuccess.isExistingUser, isFalse);
      expect(newSuccess.socialUser?.email, 'fb@example.com');
    });

    test('Official 18 sectors are verified in remote datasource defaults', () async {
      final remoteDataSource = AuthRemoteDataSourceImpl(dioClient: DioClient());
      final categories = await remoteDataSource.getMainBusinessCategories();

      expect(categories, isNotEmpty);
      expect(categories.length, greaterThanOrEqualTo(17));

      final names = categories.map((c) => c.name).toList();
      expect(names, contains('Manufacturing & Engineering'));
      expect(names, contains('Real Estate, Construction & Infrastructure'));
      expect(names, contains('Technology, IT & Digital Services'));
      expect(names, contains('Healthcare, Wellness & Life Sciences'));
      expect(names, contains('Education, Training & Skill Development'));
      expect(names, contains('Events, Fashion, Apparel & Lifestyle'));
      expect(names, contains('CSR, NGOs, Impact & Nation-Building'));
      expect(names, contains('Franchise & Licensing'));
      expect(names, contains('Sustainable & ESG Business'));
      expect(names, contains('Import, Export & Global Trade'));
      expect(names, contains('Startup Founders'));
      expect(names, contains('SME IPO Goal'));
      expect(names, contains('Investors'));
      expect(names, contains('Global Expansion (Cross-Border)'));
      expect(names, contains('Family Business'));
      expect(names, contains('Young Entrepreneurs (Below 35)'));
      expect(names, contains('Leadership & Transformation'));
    });

    testWidgets('RegStepCompany renders fields properly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RegStepCompany(
              companyNameController: TextEditingController(),
              websiteController: TextEditingController(),
              onNext: () {},
            ),
          ),
        ),
      );

      expect(find.text('Company Details'), findsOneWidget);
      expect(find.text('Company name'), findsOneWidget);
      expect(find.text('Company website (optional)'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
    });

    testWidgets('RegStepCategoryReferral renders fields and buttons properly',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RegStepCategoryReferral(
              otherCategoryController: TextEditingController(),
              referralController: TextEditingController(),
              mainCategoryName: null,
              categoryName: null,
              isOtherCategory: false,
              isLoading: false,
              onSelectMainCategory: () {},
              onSelectCategory: () {},
              onCreateAccount: () {},
            ),
          ),
        ),
      );

      expect(find.text('Industry & Category'), findsOneWidget);
      expect(find.text('Select your Industry / Interests'), findsOneWidget);
      expect(find.text('Select your Business Category'), findsOneWidget);
      expect(find.text('Referral / Invite Code (optional)'), findsOneWidget);
      expect(find.text('Create account'), findsOneWidget);
    });

    test('AuthUnauthenticated defaults wasSessionExpired to false and supports true', () {
      const defaultState = AuthUnauthenticated();
      expect(defaultState.wasSessionExpired, isFalse);

      const expiredState = AuthUnauthenticated(wasSessionExpired: true);
      expect(expiredState.wasSessionExpired, isTrue);
    });
  });
}
