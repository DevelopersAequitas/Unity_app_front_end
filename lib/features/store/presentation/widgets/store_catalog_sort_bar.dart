import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../bloc/store_catalog/store_catalog_bloc.dart';
import '../bloc/store_catalog/store_catalog_event.dart';
import '../bloc/store_catalog/store_catalog_state.dart';
import 'store_sort_filter_sheet.dart';

class StoreCatalogSortBar extends StatelessWidget {
  const StoreCatalogSortBar({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;

    return BlocBuilder<StoreCatalogBloc, StoreCatalogState>(
      builder: (context, catState) {
        if (catState.products.isEmpty && catState.status != StoreCatalogStatus.loading) {
          return const SizedBox.shrink();
        }

        final sortLabel = catState.sort == 'price_asc'
            ? 'Coins: Low to High'
            : (catState.sort == 'price_desc'
                ? 'Coins: High to Low'
                : (catState.sort == 'popular' ? 'Most Popular' : null));

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${catState.products.length} Products',
                style: TextStyle(fontSize: 12, color: textSec, fontWeight: FontWeight.w400),
              ),
              Container(
                decoration: BoxDecoration(
                  color: (sortLabel != null ? AppColor.primaryPink : textSec).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: (sortLabel != null ? AppColor.primaryPink : border).withValues(alpha: 0.6)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.horizontal(
                        left: const Radius.circular(8),
                        right: Radius.circular(sortLabel != null ? 0 : 8),
                      ),
                      onTap: () => StoreSortFilterSheet.show(
                        context,
                        currentSort: catState.sort,
                        onSortSelected: (s) => context.read<StoreCatalogBloc>().add(StoreCatalogFilterChanged(sort: s)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.tune_rounded, size: 14, color: sortLabel != null ? AppColor.primaryPink : textPri),
                            const SizedBox(width: 5),
                            Text(
                              sortLabel ?? 'Sort',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                color: sortLabel != null ? AppColor.primaryPink : textPri,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (sortLabel != null) ...[
                      Container(width: 1, height: 16, color: AppColor.primaryPink.withValues(alpha: 0.3)),
                      InkWell(
                        borderRadius: const BorderRadius.horizontal(right: Radius.circular(8)),
                        onTap: () {
                          context.read<StoreCatalogBloc>().add(const StoreCatalogFilterChanged(sort: null, clearSort: true));
                        },
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 7, vertical: 5),
                          child: Icon(Icons.close_rounded, size: 14, color: AppColor.primaryPink),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
