import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../bloc/store_home/store_home_bloc.dart';

class StoreSearchSuggestionsBar extends StatelessWidget {
  final ValueChanged<String> onTagSelected;
  final List<String>? suggestions;

  const StoreSearchSuggestionsBar({
    super.key,
    required this.onTagSelected,
    this.suggestions,
  });

  static const List<String> defaultSuggestions = [
    'T-Shirt',
    'Polo',
    'Membership',
    'Classic',
    'Apparel',
    'Stationery',
  ];

  List<String> _resolveSuggestions(BuildContext context) {
    if (suggestions != null && suggestions!.isNotEmpty) {
      return suggestions!;
    }
    try {
      final homeState = context.watch<StoreHomeBloc>().state;
      final tags = <String>{};
      final prods = homeState.data?.featuredProducts ?? [];
      for (final p in prods) {
        final n = p.name.toLowerCase();
        if (n.contains('polo')) tags.add('Polo');
        if (n.contains('t-shirt') || n.contains('tee')) tags.add('T-Shirt');
        if (n.contains('membership')) tags.add('Membership');
        if (n.contains('classic')) tags.add('Classic');
      }
      final cats = homeState.data?.categories ?? [];
      for (final c in cats) {
        if (c.productsCount > 0) {
          final shortName = c.name.split('&').first.trim();
          if (shortName.isNotEmpty) tags.add(shortName);
        }
      }
      if (tags.isNotEmpty) return tags.take(6).toList();
    } catch (_) {}
    return defaultSuggestions;
  }

  @override
  Widget build(BuildContext context) {
    final list = _resolveSuggestions(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.trending_up_rounded, size: 14, color: primaryColor),
              const SizedBox(width: 5),
              Text('Suggested Searches', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: textSec)),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 30,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final tag = list[i];
                return InkWell(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onTagSelected(tag);
                  },
                  borderRadius: BorderRadius.circular(15),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_rounded, size: 12, color: primaryColor),
                        const SizedBox(width: 4),
                        Text(tag, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: textPri)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
