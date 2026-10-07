import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../../core/constants/app_environment.dart';
import '../../../../core/theme/app_color.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';

/// Authentic Liquid Glass Bottom Navigation Bar for Home Screen (Dev Accounts)
/// with fallback to standard Bottom Navigation Bar for regular production users.
class HomeBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int>? onItemSelected;
  final VoidCallback? onCreateTap;

  const HomeBottomNavBar({
    super.key,
    this.selectedIndex = 0,
    this.onItemSelected,
    this.onCreateTap,
  });

  int _mapNavIndexToTabIndex(int navIndex) {
    switch (navIndex) {
      case 0:
        return 0;
      case 1:
        return 1;
      case 3:
        return 2;
      case 4:
        return 3;
      default:
        return 0;
    }
  }

  int _mapTabIndexToNavIndex(int tabIndex) {
    switch (tabIndex) {
      case 0:
        return 0;
      case 1:
        return 1;
      case 2:
        return 3;
      case 3:
        return 4;
      default:
        return 0;
    }
  }

  Widget _gradientIcon(Widget icon) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => AppColor.brandGradient.createShader(
        Rect.fromLTWH(0, 0, bounds.width, bounds.height),
      ),
      child: icon,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isShorts = selectedIndex == 4;
    final isDark = Theme.of(context).brightness == Brightness.dark || isShorts;
    final unselectedPrimary =
        isDark ? const Color(0xFF60A5FA) : const Color(0xFF1D4ED8);

    final profile = context.watch<ProfileBloc>().state.profile;
    final authUser = context.watch<AuthBloc>().state.user;
    final isDev = AppEnvironment.isDevAccount(
      email: profile?.email ?? authUser?.email,
      phone: profile?.phone ?? profile?.secondaryMobile ?? authUser?.phone,
    );

    if (!isDev) {
      return _buildStandardBottomNav(context, isDark, unselectedPrimary);
    }

    return _buildLiquidGlassBottomNav(context, isDark, unselectedPrimary);
  }

  Widget _buildStandardBottomNav(
    BuildContext context,
    bool isDark,
    Color unselectedPrimary,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF121826) : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.10)
                : const Color(0x15000000),
            width: 1.0,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.30 : 0.06),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStandardNavItem(
              index: 0,
              label: 'Home',
              icon: SvgPicture.asset(
                'assets/icons-svg/home.svg',
                width: 22,
                height: 22,
                colorFilter:
                    ColorFilter.mode(unselectedPrimary, BlendMode.srcIn),
              ),
              activeIcon: _gradientIcon(
                SvgPicture.asset(
                  'assets/icons-svg/home-filled.svg',
                  width: 22,
                  height: 22,
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            _buildStandardNavItem(
              index: 1,
              label: 'Peers',
              icon: const Icon(Icons.people_outline_rounded, size: 22),
              activeIcon: _gradientIcon(
                const Icon(Icons.people_rounded, size: 22, color: Colors.white),
              ),
            ),
            if (onCreateTap != null)
              GestureDetector(
                onTap: onCreateTap,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColor.brandGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColor.primaryBlue.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ),
              ),
            _buildStandardNavItem(
              index: 3,
              label: 'Circles',
              icon: const Icon(Icons.bubble_chart_outlined, size: 22),
              activeIcon: _gradientIcon(
                const Icon(
                  Icons.bubble_chart_rounded,
                  size: 22,
                  color: Colors.white,
                ),
              ),
            ),
            _buildStandardNavItem(
              index: 4,
              label: 'Shorts',
              icon: const Icon(Icons.play_circle_outline_rounded, size: 22),
              activeIcon: _gradientIcon(
                const Icon(
                  Icons.play_circle_filled_rounded,
                  size: 22,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStandardNavItem({
    required int index,
    required String label,
    required Widget icon,
    required Widget activeIcon,
  }) {
    final isSelected = selectedIndex == index;
    return GestureDetector(
      onTap: () => onItemSelected?.call(index),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            isSelected ? activeIcon : icon,
            const SizedBox(height: 3),
            isSelected
                ? Text(
                    label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      foreground: Paint()
                        ..shader = AppColor.brandGradient.createShader(
                          const Rect.fromLTWH(0, 0, 80, 20),
                        ),
                    ),
                  )
                : Text(
                    label,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiquidGlassBottomNav(
    BuildContext context,
    bool isDark,
    Color unselectedPrimary,
  ) {

    return Material(
      type: MaterialType.transparency,
      child: GlassTabBar.bottom(
        selectedIndex: _mapNavIndexToTabIndex(selectedIndex),
        onTabSelected: (tabIdx) {
          final navIdx = _mapTabIndexToNavIndex(tabIdx);
          onItemSelected?.call(navIdx);
        },
        barHeight: 60,
        horizontalPadding: 14,
        verticalPadding: 16,
        iconSize: 22,
        labelFontSize: 10,
        iconLabelSpacing: 3,
        tabPadding: const EdgeInsets.symmetric(horizontal: 4),
        showIndicator: true,
        textStyle: TextStyle(
          decoration: TextDecoration.none,
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: unselectedPrimary,
        ),
        selectedLabelStyle: TextStyle(
          decoration: TextDecoration.none,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          foreground: Paint()
            ..shader = AppColor.brandGradient.createShader(
              const Rect.fromLTWH(0, 0, 80, 20),
            ),
        ),
        unselectedLabelStyle: TextStyle(
          decoration: TextDecoration.none,
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: unselectedPrimary,
        ),
        maskingQuality: MaskingQuality.high,
        magnification: 1.15,
        indicatorPinchStrength: 0.45,
        indicatorColor: isDark
            ? const Color(0x20FFFFFF)
            : const Color(0x30FFFFFF),
        selectedIconColor: AppColor.primaryBlue,
        selectedLabelColor: AppColor.primaryBlue,
        unselectedIconColor: unselectedPrimary,
        unselectedLabelColor: unselectedPrimary,
        settings: LiquidGlassSettings(
          thickness: 24,
          blur: 1.2,
          refractiveIndex: 1.33,
          bodyMode: GlassBodyMode.clear,
          fresnelStrength: 0.65,
          ambientStrength: 0.25,
          specularSharpness: GlassSpecularSharpness.sharp,
          glassColor: isDark
              ? const Color(0x12FFFFFF)
              : const Color(0x22FFFFFF),
        ),
        indicatorSettings: const LiquidGlassSettings(
          thickness: 20,
          blur: 6,
          refractiveIndex: 1.33,
          bodyMode: GlassBodyMode.clear,
          specularSharpness: GlassSpecularSharpness.sharp,
        ),
        extraButton: onCreateTap != null
            ? GlassTabBarExtraButton(
                icon: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColor.brandGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColor.primaryBlue.withValues(alpha: 0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
                label: 'Create',
                size: 60,
                onTap: onCreateTap!,
              )
            : null,
        tabs: [
          GlassTab(
            icon: SvgPicture.asset(
              'assets/icons-svg/home.svg',
              width: 22,
              height: 22,
              colorFilter: ColorFilter.mode(unselectedPrimary, BlendMode.srcIn),
            ),
            activeIcon: _gradientIcon(
              SvgPicture.asset(
                'assets/icons-svg/home-filled.svg',
                width: 22,
                height: 22,
                colorFilter: const ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
              ),
            ),
            label: 'Home',
          ),
          GlassTab(
            icon: const Icon(Icons.people_outline_rounded),
            activeIcon: _gradientIcon(
              const Icon(Icons.people_rounded, color: Colors.white),
            ),
            label: 'Peers',
          ),
          GlassTab(
            icon: const Icon(Icons.bubble_chart_outlined),
            activeIcon: _gradientIcon(
              const Icon(Icons.bubble_chart_rounded, color: Colors.white),
            ),
            label: 'Circles',
          ),
          GlassTab(
            icon: const Icon(Icons.play_circle_outline_rounded),
            activeIcon: _gradientIcon(
              const Icon(Icons.play_circle_filled_rounded, color: Colors.white),
            ),
            label: 'Shorts',
          ),
        ],
      ),
    );
  }
}
