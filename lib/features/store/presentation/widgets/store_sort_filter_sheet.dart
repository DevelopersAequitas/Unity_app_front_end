import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';

class StoreSortFilterSheet extends StatelessWidget {
  final String? currentSort;
  final ValueChanged<String?> onSortSelected;

  const StoreSortFilterSheet({
    super.key,
    required this.currentSort,
    required this.onSortSelected,
  });

  static Future<void> show(
    BuildContext context, {
    required String? currentSort,
    required ValueChanged<String?> onSortSelected,
  }) =>
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (_) => StoreSortFilterSheet(
          currentSort: currentSort,
          onSortSelected: onSortSelected,
        ),
      );

  static const List<(String, String, String, IconData)> _options = [
    ('popular', 'Most Popular', 'Featured & trending peer merchandise', Icons.auto_awesome_rounded),
    ('price_asc', 'Coins: Low to High', 'Best coin redemption values first', Icons.trending_up_rounded),
    ('price_desc', 'Coins: High to Low', 'Premium and executive items first', Icons.trending_down_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(color: border, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Sort Products', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: textPri)),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: Icon(Icons.close_rounded, size: 20, color: textSec),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._options.map((opt) {
            final (key, title, subtitle, icon) = opt;
            final isSelected = currentSort == key;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: isSelected ? primaryColor.withValues(alpha: isDark ? 0.16 : 0.08) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isSelected ? primaryColor.withValues(alpha: 0.6) : border),
              ),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: (isSelected ? primaryColor : textSec).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 18, color: isSelected ? primaryColor : textSec),
                ),
                title: Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: textPri)),
                subtitle: Text(subtitle, style: TextStyle(fontSize: 11.5, color: textSec, fontWeight: FontWeight.w400)),
                trailing: isSelected
                    ? Icon(Icons.check_circle_rounded, color: primaryColor, size: 20)
                    : Icon(Icons.circle_outlined, color: textSec.withValues(alpha: 0.4), size: 18),
                onTap: () {
                  Navigator.of(context).pop();
                  onSortSelected(key);
                },
              ),
            );
          }),
        ],
      ),
    );
  }
}
