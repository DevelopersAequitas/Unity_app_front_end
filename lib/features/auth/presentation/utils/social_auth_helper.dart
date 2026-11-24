import 'package:flutter/material.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/models/user_model.dart';

class SocialAuthUser {
  final String provider; // 'google', 'facebook', 'linkedin'
  final String providerUserId;
  final String email;
  final String firstName;
  final String lastName;
  final String? photoUrl;
  final String? token;
  final String? serverAuthCode;

  const SocialAuthUser({
    required this.provider,
    required this.providerUserId,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.photoUrl,
    this.token,
    this.serverAuthCode,
  });

  String get fullName => '$firstName $lastName'.trim();

  Map<String, dynamic> toJson() => {
        'provider': provider,
        'provider_user_id': providerUserId,
        'email': email,
        'first_name': firstName,
        'last_name': lastName,
        'photo_url': photoUrl,
      };
}

class SocialAuthResult {
  final bool isSuccess;
  final bool isExistingUser;
  final bool isCancelled;
  final UserModel? user;
  final String? sessionToken;
  final SocialAuthUser? socialUser;
  final String? errorMessage;

  const SocialAuthResult({
    required this.isSuccess,
    this.isExistingUser = false,
    this.isCancelled = false,
    this.user,
    this.sessionToken,
    this.socialUser,
    this.errorMessage,
  });

  factory SocialAuthResult.successExisting({
    required UserModel user,
    required String token,
  }) =>
      SocialAuthResult(
        isSuccess: true,
        isExistingUser: true,
        user: user,
        sessionToken: token,
      );

  factory SocialAuthResult.successNew(SocialAuthUser socialUser) =>
      SocialAuthResult(
        isSuccess: true,
        isExistingUser: false,
        socialUser: socialUser,
      );

  factory SocialAuthResult.cancelled() => const SocialAuthResult(
        isSuccess: false,
        isCancelled: true,
      );

  factory SocialAuthResult.failure(String message) => SocialAuthResult(
        isSuccess: false,
        errorMessage: message,
      );
}

class SocialAuthHelper {
  SocialAuthHelper._();

  static const String _webClientId =
      '1064828045029-99r9vtr9bi68mn054gege8vup25s0t0j.apps.googleusercontent.com';

  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId: _webClientId,
    scopes: ['email', 'profile'],
  );

  static Future<SocialAuthResult> signInWithGoogle(BuildContext context) async {
    try {
      // 1. Reset any stale cached session to ensure fresh ID token with serverClientId
      try {
        await _googleSignIn.signOut();
      } catch (_) {}

      // 2. Trigger Google client-side interactive sign-in
      final account = await _googleSignIn.signIn();
      if (account == null) {
        return SocialAuthResult.cancelled();
      }

      final auth = await account.authentication;
      final idToken = auth.idToken;
      final accessToken = auth.accessToken;
      final serverAuthCode = auth.serverAuthCode;

      debugPrint(
          '[SocialAuthHelper] 🔑 idToken: ${idToken != null && idToken.isNotEmpty ? "FOUND (${idToken.substring(0, idToken.length > 20 ? 20 : idToken.length)}...)" : "NULL"}');
      debugPrint(
          '[SocialAuthHelper] 🔑 accessToken: ${accessToken != null && accessToken.isNotEmpty ? "FOUND" : "NULL"}');

      final tokenToUse = (idToken != null && idToken.isNotEmpty)
          ? idToken
          : (accessToken ?? '');

      if (tokenToUse.isEmpty) {
        return SocialAuthResult.failure(
          'Google authentication failed: missing token credential.',
        );
      }

      final nameParts = (account.displayName ?? '').trim().split(' ');
      final firstName = nameParts.isNotEmpty ? nameParts.first : 'User';
      final lastName =
          nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

      final socialUser = SocialAuthUser(
        provider: 'google',
        providerUserId: account.id,
        email: account.email,
        firstName: firstName,
        lastName: lastName,
        photoUrl: account.photoUrl,
        token: tokenToUse,
        serverAuthCode: serverAuthCode,
      );

      // 2. Validate token on PHP backend
      final remoteDataSource =
          AuthRemoteDataSourceImpl(dioClient: DioClient());
      try {
        final authResponse = await remoteDataSource.loginWithGoogle(
          idToken: tokenToUse,
          accessToken: accessToken,
          serverAuthCode: serverAuthCode,
          email: account.email,
          name: account.displayName,
          photoUrl: account.photoUrl,
        );

        if (authResponse.user != null &&
            authResponse.token != null &&
            authResponse.token!.isNotEmpty) {
          final hasPhone = authResponse.user!.phone != null &&
              authResponse.user!.phone!.isNotEmpty;
          if (hasPhone) {
            return SocialAuthResult.successExisting(
              user: authResponse.user!,
              token: authResponse.token!,
            );
          } else {
            final suWithToken = SocialAuthUser(
              provider: 'google',
              providerUserId: authResponse.user?.id ?? account.id,
              email: account.email,
              firstName: firstName,
              lastName: lastName,
              photoUrl: account.photoUrl,
              token: authResponse.token,
              serverAuthCode: serverAuthCode,
            );
            return SocialAuthResult(
              isSuccess: true,
              isExistingUser: false,
              user: authResponse.user,
              sessionToken: authResponse.token,
              socialUser: suWithToken,
            );
          }
        }
      } catch (e) {
        debugPrint(
            '[SocialAuthHelper] Google login returned new user or error: $e');
      }

      return SocialAuthResult.successNew(socialUser);
    } catch (e) {
      debugPrint('[SocialAuthHelper] Google sign in exception: $e');
      return SocialAuthResult.failure(
        'Google sign-in was interrupted. Please try again.',
      );
    }
  }

  static Future<SocialAuthResult> signInWithFacebook(
      BuildContext context) async {
    try {
      // 1. Trigger Facebook client-side sign-in
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: ['public_profile', 'email'],
      );

      if (result.status == LoginStatus.cancelled) {
        return SocialAuthResult.cancelled();
      }

      if (result.status != LoginStatus.success ||
          result.accessToken == null) {
        return SocialAuthResult.failure(
          result.message ?? 'Facebook sign-in failed.',
        );
      }

      final accessToken = result.accessToken!.tokenString;

      // Fetch user profile data via Graph API
      final userData = await FacebookAuth.instance.getUserData(
        fields: "id,name,email,picture.width(200)",
      );

      final fbUserId = userData['id']?.toString() ?? '';
      final fullName = (userData['name'] as String?)?.trim() ?? 'User';
      final email = (userData['email'] as String?)?.trim() ?? '';
      final nameParts = fullName.split(' ');
      final firstName = nameParts.isNotEmpty ? nameParts.first : fullName;
      final lastName =
          nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';
      String? photoUrl;
      try {
        final pic = userData['picture'];
        if (pic is Map && pic['data'] is Map) {
          photoUrl = pic['data']['url'] as String?;
        }
      } catch (_) {}

      final socialUser = SocialAuthUser(
        provider: 'facebook',
        providerUserId: fbUserId,
        email: email,
        firstName: firstName,
        lastName: lastName,
        photoUrl: photoUrl,
        token: accessToken,
      );

      // 2. Validate token on PHP backend
      final remoteDataSource =
          AuthRemoteDataSourceImpl(dioClient: DioClient());
      try {
        final authResponse = await remoteDataSource.loginWithFacebook(
          accessToken: accessToken,
          facebookId: fbUserId,
          email: email,
          name: fullName,
          photoUrl: photoUrl,
        );

        if (authResponse.user != null &&
            authResponse.token != null &&
            authResponse.token!.isNotEmpty) {
          return SocialAuthResult.successExisting(
            user: authResponse.user!,
            token: authResponse.token!,
          );
        }
      } catch (e) {
        debugPrint(
            '[SocialAuthHelper] Facebook login returned new user or error: $e');
      }

      return SocialAuthResult.successNew(socialUser);
    } catch (e) {
      debugPrint('[SocialAuthHelper] Facebook sign in exception: $e');
      return SocialAuthResult.failure(
        'Facebook sign-in was interrupted. Please try again.',
      );
    }
  }
}
