import 'package:flutter/material.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/auth_ambient_background.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../widgets/intro_onboarding/intro_nav_bar.dart';
import '../widgets/intro_onboarding/intro_page_item.dart';

class IntroOnboardingScreen extends StatefulWidget {
  const IntroOnboardingScreen({super.key});

  @override
  State<IntroOnboardingScreen> createState() => _IntroOnboardingScreenState();
}

class _IntroOnboardingScreenState extends State<IntroOnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<({String image, String title, String description})>
  _pages = [
    (
      image: 'assets/icons-svg/collaboration_2d.svg',
      title: 'Business Matchmaking & Asks',
      description:
          'Exchange verified requirements, collaborate on closed business deals, and unlock trusted opportunities across chapters.',
    ),
    (
      image: 'assets/icons-svg/speed_networking_2d.svg',
      title: 'Speed Networking & Circles',
      description:
          'Connect face-to-face in live virtual 1-on-1 networking rounds and collaborate within focused industry chapters.',
    ),
    (
      image: 'assets/icons-svg/impact_score_2d.svg',
      title: 'Track Impact & Recognition',
      description:
          'Quantify closed business revenue, earn Peers Coins, elevate your impact score, and gain community standing.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
    } else {
      _navigateToAuthOptions();
    }
  }

  void _navigateToAuthOptions() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.authOptions);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.lightBackground,
      body: AuthAmbientBackground(
        child: SafeArea(
          child: ResponsiveContainer(
            child: Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _pages.length,
                    onPageChanged: (idx) => setState(() => _currentPage = idx),
                    itemBuilder: (context, index) {
                      final item = _pages[index];
                      return IntroPageItem(
                        imageAsset: item.image,
                        title: item.title,
                        description: item.description,
                      );
                    },
                  ),
                ),
                IntroNavBar(
                  currentPage: _currentPage,
                  totalPages: _pages.length,
                  onNext: _onNext,
                  onSkip: _navigateToAuthOptions,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
