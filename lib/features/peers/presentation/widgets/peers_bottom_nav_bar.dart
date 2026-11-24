import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';

/// Standard Bottom Navigation Bar for Peers Directory.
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

    return _buildStandardBottomNav(context, isDark, unselectedPrimary);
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
        minimum: EdgeInsets.only(
          bottom: MediaQuery.viewPaddingOf(context).bottom,
        ),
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
}
