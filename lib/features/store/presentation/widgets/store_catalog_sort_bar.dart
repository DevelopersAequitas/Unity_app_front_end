import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../bloc/store_catalog/store_catalog_bloc.dart';
import '../bloc/store_catalog/store_catalog_event.dart';
import '../bloc/store_catalog/store_catalog_state.dart';
import '../bloc/store_home/store_home_bloc.dart';
import 'store_sort_filter_sheet.dart';

/// Clean, unified quick-filter bar for the Peers Store catalog.
/// Starts with an [All] chip. Active chips include an integrated [✕] cross to dismiss.
class StoreCatalogSortBar extends StatelessWidget {
  const StoreCatalogSortBar({super.key});

  static String _formatNumber(num value) {
    final parts = value.toString().split('.');
    parts[0] = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
    return parts.join('.');
  }

  Widget _buildChip({
    required bool isDark,
    required Color primaryColor,
    required Color border,
    required Color textPri,
    required Color textSec,
    required bool isSelected,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    VoidCallback? onClear,
    Widget? trailingWidget,
  }) {
    final activeBg = primaryColor.withValues(alpha: isDark ? 0.20 : 0.08);
    final activeBorder = primaryColor.withValues(alpha: isDark ? 0.70 : 0.90);
    final activeText = isDark ? const Color(0xFF93C5FD) : primaryColor;

    final inactiveBg = isDark ? const Color(0xFF1E222D) : Colors.white;
    final inactiveBorder = border;
    final inactiveText = textPri;
    final inactiveIcon = textSec;

    return Center(
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: isSelected ? activeBg : inactiveBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? activeBorder : inactiveBorder,
              width: isSelected ? 1.2 : 0.8,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: primaryColor.withValues(alpha: isDark ? 0.25 : 0.12),
                      blurRadius: 6,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSelected ? Icons.check_circle_rounded : icon,
                size: 13.5,
                color: isSelected ? activeText : inactiveIcon,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? activeText : inactiveText,
                  letterSpacing: -0.1,
                ),
              ),
              if (isSelected && onClear != null) ...[
                const SizedBox(width: 5),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onClear();
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Icon(
                      Icons.close_rounded,
                      size: 13,
                      color: activeText,
                    ),
                  ),
                ),
              ] else if (trailingWidget != null) ...[
                const SizedBox(width: 3),
                trailingWidget,
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPri =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSec =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return BlocBuilder<StoreCatalogBloc, StoreCatalogState>(
      builder: (context, catState) {
        final homeState = context.watch<StoreHomeBloc>().state;
        final balance = homeState.data?.wallet?.balance ??
            homeState.data?.config.coinBalance ??
            0;

        final isAffordableActive = catState.maxCoins != null &&
            (balance > 0 ? catState.maxCoins == balance : catState.maxCoins == 500);
        final isUnder100Active = catState.maxCoins == 100;
        final isUnder500Active = catState.maxCoins == 500 && !isAffordableActive;

        final hasActiveFilter = isAffordableActive ||
            isUnder100Active ||
            isUnder500Active ||
            (catState.sort != null && catState.sort!.isNotEmpty);

        final isAllActive = !hasActiveFilter;

        final sortLabel = catState.sort == 'price_asc'
            ? 'Coins: Low to High'
            : (catState.sort == 'price_desc'
                ? 'Coins: High to Low'
                : (catState.sort == 'popular' ? 'Most Popular' : null));

        final totalCount = catState.products.length;

        return SizedBox(
          height: 38,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            children: [
              // Chip 0: [All] / [All (X)]
              _buildChip(
                isDark: isDark,
                primaryColor: primaryColor,
                border: border,
                textPri: textPri,
                textSec: textSec,
                isSelected: isAllActive,
                icon: Icons.grid_view_rounded,
                label: isAllActive ? 'All ($totalCount)' : 'All',
                onTap: () {
                  if (!isAllActive) {
                    context.read<StoreCatalogBloc>().add(
                          const StoreCatalogFilterChanged(
                            clearCoins: true,
                            clearSort: true,
                          ),
                        );
                  }
                },
              ),

              const SizedBox(width: 8),

              // 🎯 Chip 1: Affordable with My Coins
              _buildChip(
                isDark: isDark,
                primaryColor: primaryColor,
                border: border,
                textPri: textPri,
                textSec: textSec,
                isSelected: isAffordableActive,
                icon: Icons.monetization_on_outlined,
                label: isAffordableActive
                    ? (balance > 0
                        ? 'Within ${_formatNumber(balance)} Coins'
                        : 'Affordable Items')
                    : (balance > 0
                        ? 'Affordable (${_formatNumber(balance)} Coins)'
                        : 'Affordable with Coins'),
                onTap: () {
                  final targetCoins = balance > 0 ? balance : 500;
                  if (isAffordableActive) {
                    context.read<StoreCatalogBloc>().add(
                          const StoreCatalogFilterChanged(clearCoins: true),
                        );
                  } else {
                    context.read<StoreCatalogBloc>().add(
                          StoreCatalogFilterChanged(maxCoins: targetCoins),
                        );
                  }
                },
                onClear: isAffordableActive
                    ? () {
                        context.read<StoreCatalogBloc>().add(
                              const StoreCatalogFilterChanged(clearCoins: true),
                            );
                      }
                    : null,
              ),

              const SizedBox(width: 8),

              // ⚡ Chip 2: Under 100 Coins
              _buildChip(
                isDark: isDark,
                primaryColor: primaryColor,
                border: border,
                textPri: textPri,
                textSec: textSec,
                isSelected: isUnder100Active,
                icon: Icons.bolt_rounded,
                label: 'Under 100 Coins',
                onTap: () {
                  if (isUnder100Active) {
                    context.read<StoreCatalogBloc>().add(
                          const StoreCatalogFilterChanged(clearCoins: true),
                        );
                  } else {
                    context.read<StoreCatalogBloc>().add(
                          const StoreCatalogFilterChanged(maxCoins: 100),
                        );
                  }
                },
                onClear: isUnder100Active
                    ? () {
                        context.read<StoreCatalogBloc>().add(
                              const StoreCatalogFilterChanged(clearCoins: true),
                            );
                      }
                    : null,
              ),

              const SizedBox(width: 8),

              // 🔥 Chip 3: Under 500 Coins
              if (balance != 500) ...[
                _buildChip(
                  isDark: isDark,
                  primaryColor: primaryColor,
                  border: border,
                  textPri: textPri,
                  textSec: textSec,
                  isSelected: isUnder500Active,
                  icon: Icons.local_fire_department_outlined,
                  label: 'Under 500 Coins',
                  onTap: () {
                    if (isUnder500Active) {
                      context.read<StoreCatalogBloc>().add(
                            const StoreCatalogFilterChanged(clearCoins: true),
                          );
                    } else {
                      context.read<StoreCatalogBloc>().add(
                            const StoreCatalogFilterChanged(maxCoins: 500),
                          );
                    }
                  },
                  onClear: isUnder500Active
                      ? () {
                          context.read<StoreCatalogBloc>().add(
                                const StoreCatalogFilterChanged(clearCoins: true),
                              );
                        }
                      : null,
                ),
                const SizedBox(width: 8),
              ],

              // ↕ Chip 4: Sort
              _buildChip(
                isDark: isDark,
                primaryColor: primaryColor,
                border: border,
                textPri: textPri,
                textSec: textSec,
                isSelected: sortLabel != null,
                icon: Icons.tune_rounded,
                label: sortLabel ?? 'Sort',
                trailingWidget: sortLabel == null
                    ? Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 14,
                        color: textSec,
                      )
                    : null,
                onTap: () {
                  StoreSortFilterSheet.show(
                    context,
                    currentSort: catState.sort,
                    onSortSelected: (s) => context
                        .read<StoreCatalogBloc>()
                        .add(StoreCatalogFilterChanged(sort: s)),
                  );
                },
                onClear: sortLabel != null
                    ? () {
                        context.read<StoreCatalogBloc>().add(
                              const StoreCatalogFilterChanged(
                                sort: null,
                                clearSort: true,
                              ),
                            );
                      }
                    : null,
              ),
            ],
          ),
        );
      },
    );
  }
}
