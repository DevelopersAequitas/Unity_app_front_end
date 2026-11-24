import 'package:flutter/material.dart';
import '../../../../../core/theme/app_color.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../../../core/widgets/pressable_scale.dart';
import '../../../../../core/widgets/primary_pill_button.dart';
import '../../../domain/entities/category_item_entity.dart';

class OnboardingCategoryStep extends StatefulWidget {
  final List<CategoryItemEntity> categories;
  final dynamic selectedCategoryId;
  final ValueChanged<CategoryItemEntity> onCategorySelected;
  final VoidCallback onFinish;
  final VoidCallback onSkip;
  final bool isLoading;

  const OnboardingCategoryStep({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onCategorySelected,
    required this.onFinish,
    required this.onSkip,
    this.isLoading = false,
  });

  @override
  State<OnboardingCategoryStep> createState() => _OnboardingCategoryStepState();
}

class _OnboardingCategoryStepState extends State<OnboardingCategoryStep> {
  final _searchController = TextEditingController();
  String _search = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _search = _searchController.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CategoryItemEntity> get _filteredList {
    if (_search.isEmpty) return widget.categories;
    return widget.categories
        .where((c) => c.name.toLowerCase().contains(_search))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final items = _filteredList;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Business Category',
              style: AppTypography.titleLarge.copyWith(
                color: textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            PressableScale(
              onPressed: widget.onSkip,
              child: TextButton(
                onPressed: widget.onSkip,
                child: Text(
                  'Skip',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColor.primaryBlue,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Select your niche category or tap Skip to configure it later.',
          style: AppTypography.bodySmall.copyWith(
            color: textSecondary,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _searchController,
          hintText: 'Search categories...',
          prefixIcon: const Icon(Icons.search, size: 20),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: widget.isLoading
              ? const Center(child: CircularProgressIndicator())
              : items.isEmpty
                  ? Center(
                      child: Text(
                        'No subcategories found for this sector.',
                        style: AppTypography.bodyMedium.copyWith(
                          color: textSecondary,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final c = items[index];
                        final isSelected = widget.selectedCategoryId != null &&
                            widget.selectedCategoryId.toString() ==
                                c.id.toString();

                        return PressableScale(
                          onPressed: () => widget.onCategorySelected(c),
                          pressedScale: 0.98,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColor.primaryBlue.withValues(alpha: 0.08)
                                  : (isDark
                                      ? AppColor.darkSurface
                                      : Colors.white),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? AppColor.primaryBlue
                                    : (isDark
                                        ? AppColor.darkBorder
                                        : const Color(0xFFE2E8F0)),
                                width: isSelected ? 1.5 : 1.0,
                              ),
                            ),
                            child: ListTile(
                              dense: true,
                              title: Text(
                                c.name,
                                style: AppTypography.bodyMedium.copyWith(
                                  color: isSelected
                                      ? AppColor.primaryBlue
                                      : textPrimary,
                                  fontWeight: isSelected
                                      ? FontWeight.w500
                                      : FontWeight.w400,
                                ),
                              ),
                              trailing: isSelected
                                  ? const Icon(
                                      Icons.check_circle_rounded,
                                      color: AppColor.primaryBlue,
                                      size: 20,
                                    )
                                  : null,
                            ),
                          ),
                        );
                      },
                    ),
        ),
        const SizedBox(height: 8),
        PrimaryPillButton(
          label: 'Finish',
          onPressed: widget.onFinish,
          showArrow: true,
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
