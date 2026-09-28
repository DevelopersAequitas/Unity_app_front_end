import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';

/// A compressed header row for the Notifications screen showing:
/// - Quick filter pills (All / Unread with badge count)
/// - Compact "Mark all read" action button
class NotificationsHeaderBar extends StatelessWidget {
  final int unreadCount;
  final String activeFilter;
  final ValueChanged<String> onFilterChanged;
  final VoidCallback onMarkAllRead;

  const NotificationsHeaderBar({
    super.key,
    required this.unreadCount,
    required this.activeFilter,
    required this.onFilterChanged,
    required this.onMarkAllRead,
  });

  @override
  Widget build(BuildContext context) {
   
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Filter pills (All / Unread)
          // Container(
          //   padding: const EdgeInsets.all(3),
          //   decoration: BoxDecoration(
          //     color: isDark
          //         ? AppColor.darkSurfaceSubtle
          //         : AppColor.lightSurfaceMuted,
          //     borderRadius: BorderRadius.circular(10),
          //   ),
          //   child: Row(
          //     mainAxisSize: MainAxisSize.min,
          //     children: [
          //       _FilterPill(
          //         label: 'All',
          //         isActive: activeFilter == 'all',
          //         onTap: () => onFilterChanged('all'),
          //       ),
          //       const SizedBox(width: 2),
          //       _FilterPill(
          //         label: 'Unread',
          //         count: unreadCount,
          //         isActive: activeFilter == 'unread',
          //         onTap: () => onFilterChanged('unread'),
          //       ),
          //     ],
          //   ),
          // ),

          // Mark all read button
          _CompactMarkAllReadButton(
            isEnabled: unreadCount > 0,
            onTap: onMarkAllRead,
          ),
        ],
      ),
    );
  }
}

class _CompactMarkAllReadButton extends StatelessWidget {
  final bool isEnabled;
  final VoidCallback onTap;

  const _CompactMarkAllReadButton({
    required this.isEnabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isEnabled
        ? AppColor.primaryBlue
        : (isDark ? AppColor.darkTextDisabled : AppColor.lightTextDisabled);

    return InkWell(
      onTap: isEnabled ? onTap : null,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.done_all_rounded, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              'Mark all read',
              style: AppTypography.labelSmall.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
