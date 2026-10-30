import 'package:flutter/material.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/deep_link_service.dart';
import '../../../../core/services/push_notification_service.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/globe_background.dart';
import '../../../../core/widgets/peers_logo.dart';
import '../../../../core/widgets/primary_pill_button.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../utils/linkedin_auth_helper.dart';
import '../widgets/linkedin_sign_in_button.dart';
import '../widgets/welcome_content.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _isLinkedInLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      PushNotificationService.instance.onAppReadyForNavigation();
      DeepLinkService.instance.onAppReadyForNavigation();
    });
  }

  void _onLinkedInPressed() {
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
    return Scaffold(
      backgroundColor: AppColor.lightBackground,
      body: ResponsiveContainer(
        child: Stack(
          children: [
            const Positioned.fill(child: GlobeBackground(bottomOffset: 70)),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                height: constraints.maxHeight < 680 ? 16 : 28,
                              ),
                              const PeersLogo(iconSize: 58, showText: false),
                              const SizedBox(height: 8),
                              const WelcomeContent(),
                              const Spacer(),
                              Padding(
                                padding: EdgeInsets.only(
                                  top: 16,
                                  bottom: constraints.maxHeight < 680 ? 16 : 24,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // 1. Log In Button
                                    PrimaryPillButton(
                                      label: 'Log In',
                                      onPressed: () => Navigator.of(
                                        context,
                                      ).pushNamed(AppRoutes.login),
                                      showArrow: true,
                                    ),
                                    const SizedBox(height: 10),

                                    // 2. Create Account Button
                                    SizedBox(
                                      width: double.infinity,
                                      height: 48,
                                      child: OutlinedButton(
                                        onPressed: () => Navigator.of(
                                          context,
                                        ).pushNamed(AppRoutes.register),
                                        style: OutlinedButton.styleFrom(
                                          side: const BorderSide(
                                            color: AppColor.primaryBlue,
                                            width: 1.5,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              28,
                                            ),
                                          ),
                                          backgroundColor: Colors.white
                                              .withValues(alpha: 0.9),
                                        ),
                                        child: const Text(
                                          'Create Account',
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: AppColor.primaryBlue,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),

                                    // Subtle Divider
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Divider(
                                            color: Colors.grey.withValues(
                                              alpha: 0.35,
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                          ),
                                          child: Text(
                                            'or',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey.shade600,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Divider(
                                            color: Colors.grey.withValues(
                                              alpha: 0.35,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),

                                    // 3. Continue as LinkedIn Button
                                    LinkedInSignInButton(
                                      isLoading: _isLinkedInLoading,
                                      label: 'Sign Up With LinkedIn',
                                      onPressed: _onLinkedInPressed,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
