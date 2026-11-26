import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/cache/app_cache_keys.dart';
import '../../../../core/cache/hive_cache_store.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/auth_ambient_background.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../../data/datasources/auth_local_datasource.dart';
import '../../data/models/user_model.dart';
import '../utils/linkedin_auth_helper.dart';
import '../utils/social_auth_helper.dart';
import '../widgets/auth_options/auth_legal_footer.dart';
import '../widgets/auth_options/social_auth_button.dart';

class AuthOptionsScreen extends StatefulWidget {
  const AuthOptionsScreen({super.key});

  @override
  State<AuthOptionsScreen> createState() => _AuthOptionsScreenState();
}

class _AuthOptionsScreenState extends State<AuthOptionsScreen> {
  bool _isGoogleLoading = false;
  bool _isFacebookLoading = false;
  bool _isLinkedInLoading = false;

  bool get _isAnyLoading =>
      _isGoogleLoading || _isFacebookLoading || _isLinkedInLoading;

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isGoogleLoading = true);
    final result = await SocialAuthHelper.signInWithGoogle(context);
    if (!mounted) return;
    setState(() => _isGoogleLoading = false);

    if (result.isCancelled) return;
    if (!result.isSuccess) {
      AppSnackBar.showError(
        context,
        result.errorMessage ?? 'Google authentication failed.',
      );
      return;
    }

    if (result.isExistingUser && result.user != null) {
      final store = HiveCacheStore();
      await store.set(
        AppCacheBoxes.authBox,
        AppCacheKeys.authToken,
        result.sessionToken,
      );
      if (mounted) {
        context.read<AuthBloc>().add(const AuthCheckRequested());
        AppSnackBar.showSuccess(
          context,
          'Welcome back, ${result.user!.name ?? "Member"}!',
        );
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
      }
    } else if (result.socialUser != null) {
      final sessionToken = result.sessionToken ?? result.socialUser?.token;
      if (sessionToken != null && sessionToken.isNotEmpty) {
        final store = HiveCacheStore();
        final localDataSource = AuthLocalDataSourceImpl(cacheStore: store);
        final user = UserModel(
          id: result.socialUser!.providerUserId.isNotEmpty
              ? result.socialUser!.providerUserId
              : 'usr_${DateTime.now().millisecondsSinceEpoch}',
          email: result.socialUser!.email,
          name: result.socialUser!.fullName,
          avatarUrl: result.socialUser!.photoUrl,
        );
        await localDataSource.saveAuthData(user: user, token: sessionToken);
      }
      if (!mounted) return;
      Navigator.of(
        context,
      ).pushNamed(AppRoutes.socialRegistration, arguments: result.socialUser);
    }
  }

  Future<void> _handleFacebookSignIn() async {
    setState(() => _isFacebookLoading = true);
    final result = await SocialAuthHelper.signInWithFacebook(context);
    if (!mounted) return;
    setState(() => _isFacebookLoading = false);

    if (result.isCancelled) return;
    if (!result.isSuccess) {
      AppSnackBar.showError(
        context,
        result.errorMessage ?? 'Facebook authentication failed.',
      );
      return;
    }

    if (result.isExistingUser && result.user != null) {
      final store = HiveCacheStore();
      await store.set(
        AppCacheBoxes.authBox,
        AppCacheKeys.authToken,
        result.sessionToken,
      );
      if (mounted) {
        context.read<AuthBloc>().add(const AuthCheckRequested());
        AppSnackBar.showSuccess(
          context,
          'Welcome back, ${result.user!.name ?? "Member"}!',
        );
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
      }
    } else if (result.socialUser != null) {
      final sessionToken = result.sessionToken ?? result.socialUser?.token;
      if (sessionToken != null && sessionToken.isNotEmpty) {
        final store = HiveCacheStore();
        final localDataSource = AuthLocalDataSourceImpl(cacheStore: store);
        final user = UserModel(
          id: result.socialUser!.providerUserId.isNotEmpty
              ? result.socialUser!.providerUserId
              : 'usr_${DateTime.now().millisecondsSinceEpoch}',
          email: result.socialUser!.email,
          name: result.socialUser!.fullName,
          avatarUrl: result.socialUser!.photoUrl,
        );
        await localDataSource.saveAuthData(user: user, token: sessionToken);
      }
      if (!mounted) return;
      Navigator.of(
        context,
      ).pushNamed(AppRoutes.socialRegistration, arguments: result.socialUser);
    }
  }

  void _handleLinkedInSignIn() {
    LinkedInAuthHelper.start(
      context: context,
      onStartLoading: () {
        if (mounted) setState(() => _isLinkedInLoading = true);
      },
      onStopLoading: () {
        if (mounted) setState(() => _isLinkedInLoading = false);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: AuthAmbientBackground(
        child: SafeArea(
          child: ResponsiveContainer(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      PressableScale(
                        onPressed: () => Navigator.of(context).pop(),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_rounded, size: 22),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Image.asset(
                      'assets/logo/logo-full.png',
                      height: 44,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: Text(
                      "Let's get you started",
                      style: AppTypography.displayLarge.copyWith(
                        fontSize: 28,
                        height: 1.25,
                        color: isDark
                            ? AppColor.darkTextPrimary
                            : AppColor.lightTextPrimary,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const Spacer(),

                  // 1. Google (Commented out for Shorebird patch compatibility)
                  // SocialAuthButton(
                  //   label: 'Continue with Google',
                  //   icon: SvgPicture.asset(
                  //     'assets/icons-svg/google_logo.svg',
                  //     width: 22,
                  //     height: 22,
                  //   ),
                  //   isLoading: _isGoogleLoading,
                  //   onPressed: _isAnyLoading ? null : _handleGoogleSignIn,
                  // ),
                  // const SizedBox(height: 14),

                  // 2. Facebook (Commented out)
                  // SocialAuthButton(
                  //   label: 'Continue with Facebook',
                  //   icon: SvgPicture.asset(
                  //     'assets/icons-svg/facebook_logo.svg',
                  //     width: 24,
                  //     height: 24,
                  //   ),
                  //   isLoading: _isFacebookLoading,
                  //   onPressed: _isAnyLoading ? null : _handleFacebookSignIn,
                  // ),
                  // const SizedBox(height: 14),

                  // 3. LinkedIn
                  SocialAuthButton(
                    label: 'Continue with LinkedIn',
                    icon: SvgPicture.asset(
                      'assets/icons-svg/linkedin_logo.svg',
                      width: 22,
                      height: 22,
                    ),
                    isLoading: _isLinkedInLoading,
                    onPressed: _isAnyLoading ? null : _handleLinkedInSignIn,
                  ),
                  const SizedBox(height: 14),

                  // 4. Email
                  SocialAuthButton(
                    label: 'Continue with email',
                    icon: Icon(
                      Icons.mail_outline_rounded,
                      size: 23,
                      color: isDark ? Colors.white70 : AppColor.primaryBlue,
                    ),
                    onPressed: _isAnyLoading
                        ? null
                        : () => Navigator.of(
                            context,
                          ).pushNamed(AppRoutes.manualRegistration),
                  ),
                  const SizedBox(height: 24),

                  // Existing Account link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account? ',
                        style: AppTypography.bodyLarge.copyWith(
                          fontSize: 15,
                          color: isDark
                              ? AppColor.darkTextSecondary
                              : AppColor.lightTextSecondary,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      PressableScale(
                        onPressed: () =>
                            Navigator.of(context).pushNamed(AppRoutes.login),
                        child: Text(
                          'Log In',
                          style: AppTypography.bodyLarge.copyWith(
                            fontSize: 15,
                            color: AppColor.primaryBlue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const AuthLegalFooter(),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
