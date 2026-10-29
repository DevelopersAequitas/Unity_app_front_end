import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';

import '../utils/home_tour_helper.dart';

/// Standard Bottom Navigation Bar for Home Screen with Animated Logo Center Button.
class HomeBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int>? onItemSelected;
  final VoidCallback? onCenterTap;
  final VoidCallback? onCreateTap;
  final Key? centerButtonKey;
  final Key? peersKey;
  final Key? circlesKey;
  final Key? shortsKey;

  const HomeBottomNavBar({
    super.key,
    this.selectedIndex = 0,
    this.onItemSelected,
    this.onCenterTap,
    this.onCreateTap,
    this.centerButtonKey,
    this.peersKey,
    this.circlesKey,
    this.shortsKey,
  });

  @override
  Widget build(BuildContext context) {
    final isShorts = selectedIndex == 4;
    final isDark = Theme.of(context).brightness == Brightness.dark || isShorts;

    // Shorts has pure black background. Regular tabs use white or dark surface.
    final bgColor = isShorts
        ? Colors.black
        : (isDark ? const Color(0xFF121826) : Colors.white);

    final borderColor = isShorts
        ? Colors.white12
        : (isDark
              ? Colors.white.withValues(alpha: 0.10)
              : const Color(0x15000000));

    final activeColor = AppColor.primaryBlue;

    // Unselected items: Pure black in light mode, pure white in Shorts, white70 in dark mode
    final inactiveColor = isShorts
        ? Colors.white
        : (isDark ? Colors.white70 : Colors.black);

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(top: BorderSide(color: borderColor, width: 0.8)),
        boxShadow: isShorts
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, -3),
                ),
              ],
      ),
      padding: EdgeInsets.zero,
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _NavItem(
              selectedSvg: 'assets/icons-svg/home-filled.svg',
              unselectedSvg: 'assets/icons-svg/home.svg',
              label: 'Home',
              isSelected: selectedIndex == 0,
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              isShorts: isShorts,
              onTap: () => onItemSelected?.call(0),
            ),
            _NavItem(
              selectedIcon: Icons.people_rounded,
              unselectedIcon: Icons.people_outline_rounded,
              label: 'Peers',
              isSelected: selectedIndex == 1,
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              isShorts: isShorts,
              onTap: () => onItemSelected?.call(1),
              showcaseKey: peersKey is GlobalKey ? peersKey as GlobalKey : null,
              showcaseTitle: 'Peers & Network',
              showcaseDescription:
                  'Connect with verified industry professionals and colleagues in your domain.',
            ),
            _CenterNavButton(
              showcaseKey: centerButtonKey is GlobalKey
                  ? centerButtonKey as GlobalKey
                  : null,
              onTap: onCenterTap ?? onCreateTap,
              isShorts: isShorts,
            ),
            _NavItem(
              selectedIcon: Icons.bubble_chart_rounded,
              unselectedIcon: Icons.bubble_chart_outlined,
              label: 'Circles',
              isSelected: selectedIndex == 3,
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              isShorts: isShorts,
              onTap: () => onItemSelected?.call(3),
              showcaseKey:
                  circlesKey is GlobalKey ? circlesKey as GlobalKey : null,
              showcaseTitle: 'Circles & Communities',
              showcaseDescription:
                  'Join niche industry circles, collaborate on topics, and share insights.',
            ),
            _NavItem(
              selectedIcon: Icons.play_circle_filled_rounded,
              unselectedIcon: Icons.play_circle_outline_rounded,
              label: 'Shorts',
              isSelected: selectedIndex == 4,
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              isShorts: isShorts,
              onTap: () => onItemSelected?.call(4),
              showcaseKey:
                  shortsKey is GlobalKey ? shortsKey as GlobalKey : null,
              showcaseTitle: 'Shorts & Video Pitches',
              showcaseDescription:
                  'Watch quick video pitches, project highlights, and member introductions.',
            ),
          ],
        ),
      ),
    );
  }
}

class _CenterNavButton extends StatefulWidget {
  final VoidCallback? onTap;
  final bool isShorts;
  final GlobalKey? showcaseKey;

  const _CenterNavButton({
    this.onTap,
    this.isShorts = false,
    this.showcaseKey,
  });

  @override
  State<_CenterNavButton> createState() => _CenterNavButtonState();
}

class _CenterNavButtonState extends State<_CenterNavButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _rotationAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(
      begin: 0.92,
      end: 1.06,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _rotationAnimation = Tween<double>(
      begin: -0.04,
      end: 0.04,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark || widget.isShorts;

    Widget buttonContent = Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColor.brandGradient,
        boxShadow: [
          BoxShadow(
            color: AppColor.primaryBlue.withValues(
              alpha: widget.isShorts ? 0.50 : 0.40,
            ),
            blurRadius: 12,
            spreadRadius: 0.5,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: AppColor.primaryPink.withValues(
              alpha: widget.isShorts ? 0.35 : 0.25,
            ),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(2.5),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
        ),
        child: Center(
          child: Image.asset(
            'assets/images/icon-bg.png',
            width: 40,
            height: 40,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );

    Widget button = GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 52,
        height: 52,
        child: Center(
          child: AnimatedScale(
            scale: _isPressed ? 0.88 : 1.0,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: RotationTransition(
                turns: _rotationAnimation,
                child: buttonContent,
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.showcaseKey != null) {
      button = HomeTourHelper.buildShowcase(
        key: widget.showcaseKey!,
        title: 'Impact & Highlights',
        description:
            'Explore community impact, leadership recognition, and inspiring highlights.',
        targetShapeBorder: const CircleBorder(),
        targetPadding: const EdgeInsets.all(6),
        child: button,
      );
    }

    return Transform.translate(
      offset: const Offset(0, -18),
      child: button,
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData? selectedIcon;
  final IconData? unselectedIcon;
  final String? selectedSvg;
  final String? unselectedSvg;
  final String label;
  final bool isSelected;
  final Color activeColor;
  final Color inactiveColor;
  final bool isShorts;
  final VoidCallback onTap;
  final GlobalKey? showcaseKey;
  final String? showcaseTitle;
  final String? showcaseDescription;

  const _NavItem({
    this.selectedIcon,
    this.unselectedIcon,
    this.selectedSvg,
    this.unselectedSvg,
    required this.label,
    required this.isSelected,
    required this.activeColor,
    required this.inactiveColor,
    this.isShorts = false,
    required this.onTap,
    this.showcaseKey,
    this.showcaseTitle,
    this.showcaseDescription,
  });

  Widget _buildIcon(Color color) {
    if (selectedSvg != null && unselectedSvg != null) {
      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        switchInCurve: Curves.easeOutBack,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) {
          return ScaleTransition(
            scale: animation,
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        child: isSelected
            ? ShaderMask(
                key: const ValueKey('selected_gradient_svg'),
                shaderCallback: (bounds) =>
                    AppColor.brandGradient.createShader(bounds),
                blendMode: BlendMode.srcIn,
                child: SvgPicture.asset(
                  selectedSvg!,
                  width: 22,
                  height: 22,
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                ),
              )
            : SvgPicture.asset(
                unselectedSvg!,
                key: const ValueKey('unselected_svg'),
                width: 22,
                height: 22,
                colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
              ),
      );
    }

    return AnimatedScale(
      scale: isSelected ? 1.15 : 1.0,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutBack,
      child: isSelected
          ? ShaderMask(
              shaderCallback: (bounds) =>
                  AppColor.brandGradient.createShader(bounds),
              blendMode: BlendMode.srcIn,
              child: Icon(
                selectedIcon ?? Icons.circle,
                size: 22,
                color: Colors.white,
              ),
            )
          : Icon(
              unselectedIcon ?? Icons.circle_outlined,
              size: 22,
              color: color,
            ),
    );
  }

  Widget _buildLabel(Color color) {
    if (isSelected) {
      return ShaderMask(
        shaderCallback: (bounds) => AppColor.brandGradient.createShader(bounds),
        blendMode: BlendMode.srcIn,
        child: Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: Colors.white,
            fontSize: 10,
            height: 1.1,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return Text(
      label,
      style: AppTypography.labelSmall.copyWith(
        color: color,
        fontSize: 10,
        height: 1.1,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? activeColor : inactiveColor;
    Widget navWidget = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: SizedBox(
          width: 58,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildIcon(color),
              const SizedBox(height: 3),
              _buildLabel(color),
            ],
          ),
        ),
      ),
    );

    if (showcaseKey != null) {
      navWidget = HomeTourHelper.buildShowcase(
        key: showcaseKey!,
        title: showcaseTitle ?? '',
        description: showcaseDescription ?? '',
        borderRadius: BorderRadius.circular(12),
        targetPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        child: navWidget,
      );
    }

    return navWidget;
  }
}
