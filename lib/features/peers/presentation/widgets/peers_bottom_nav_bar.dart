import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../../core/constants/app_environment.dart';
import '../../../../core/theme/app_color.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';

/// Authentic Liquid Glass Bottom Navigation Bar for Peers Directory (Dev Accounts)
/// with fallback to standard Bottom Navigation Bar for regular production users.
class PeersBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int>? onItemSelected;
  final VoidCallback? onSearchTap;
  final VoidCallback? onSortTap;

  const PeersBottomNavBar({
    super.key,
    this.selectedIndex = 0,
    this.onItemSelected,
    this.onSearchTap,
    this.onSortTap,
  });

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStandardNavItem(
              index: 0,
              label: 'All',
              icon: const Icon(Icons.people_outline_rounded, size: 20),
              activeIcon: _gradientIcon(
                const Icon(Icons.people_rounded, size: 20, color: Colors.white),
              ),
            ),
            _buildStandardNavItem(
              index: 1,
              label: 'Connections',
              icon: const Icon(Icons.link_rounded, size: 20),
              activeIcon: _gradientIcon(
                const Icon(Icons.link_rounded, size: 20, color: Colors.white),
              ),
            ),
            _buildStandardNavItem(
              index: 2,
              label: 'Requests',
              icon: const Icon(Icons.person_add_outlined, size: 20),
              activeIcon: _gradientIcon(
                const Icon(Icons.person_add_rounded, size: 20, color: Colors.white),
              ),
            ),
            _buildStandardNavItem(
              index: 3,
              label: 'Matches',
              icon: const Icon(Icons.auto_awesome_outlined, size: 20),
              activeIcon: _gradientIcon(
                const Icon(Icons.auto_awesome_rounded, size: 20, color: Colors.white),
              ),
            ),
            _buildStandardNavItem(
              index: 4,
              label: 'Near Me',
              icon: const Icon(Icons.location_on_outlined, size: 20),
              activeIcon: _gradientIcon(
                const Icon(Icons.location_on_rounded, size: 20, color: Colors.white),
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
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            isSelected ? activeIcon : icon,
            const SizedBox(height: 2),
            isSelected
                ? Text(
                    label,
                    style: TextStyle(
                      fontSize: 9.0,
                      fontWeight: FontWeight.w700,
                      foreground: Paint()
                        ..shader = AppColor.brandGradient.createShader(
                          const Rect.fromLTWH(0, 0, 70, 20),
                        ),
                    ),
                  )
                : Text(
                    label,
                    style: const TextStyle(
                      fontSize: 9.0,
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
        selectedIndex: selectedIndex,
        onTabSelected: (index) => onItemSelected?.call(index),
        barHeight: 60,
        horizontalPadding: 12,
        verticalPadding: 16,
        iconSize: 20,
        labelFontSize: 9.0,
        iconLabelSpacing: 2,
        tabPadding: const EdgeInsets.symmetric(horizontal: 1),
        showIndicator: true,
        textStyle: TextStyle(
          decoration: TextDecoration.none,
          fontSize: 9.0,
          fontWeight: FontWeight.w600,
          color: unselectedPrimary,
        ),
        selectedLabelStyle: TextStyle(
          decoration: TextDecoration.none,
          fontSize: 9.0,
          fontWeight: FontWeight.w700,
          foreground: Paint()
            ..shader = AppColor.brandGradient.createShader(
              const Rect.fromLTWH(0, 0, 70, 20),
            ),
        ),
        unselectedLabelStyle: TextStyle(
          decoration: TextDecoration.none,
          fontSize: 9.0,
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
          blur: 1.5,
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
        tabs: [
          GlassTab(
            icon: const Icon(Icons.people_outline_rounded),
            activeIcon: _gradientIcon(
              const Icon(Icons.people_rounded, color: Colors.white),
            ),
            label: 'All',
          ),
          GlassTab(
            icon: const Icon(Icons.link_rounded),
            activeIcon: _gradientIcon(
              const Icon(Icons.link_rounded, color: Colors.white),
            ),
            label: 'Connections',
          ),
          GlassTab(
            icon: const Icon(Icons.person_add_outlined),
            activeIcon: _gradientIcon(
              const Icon(Icons.person_add_rounded, color: Colors.white),
            ),
            label: 'Requests',
          ),
          GlassTab(
            icon: const Icon(Icons.auto_awesome_outlined),
            activeIcon: _gradientIcon(
              const Icon(Icons.auto_awesome_rounded, color: Colors.white),
            ),
            label: 'Matches',
          ),
          GlassTab(
            icon: const Icon(Icons.location_on_outlined),
            activeIcon: _gradientIcon(
              const Icon(Icons.location_on_rounded, color: Colors.white),
            ),
            label: 'Near Me',
          ),
        ],
      ),
    );
  }
}
