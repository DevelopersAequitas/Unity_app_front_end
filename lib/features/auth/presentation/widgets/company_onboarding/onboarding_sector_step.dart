import 'package:flutter/material.dart';
import '../../../../../core/theme/app_color.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../../../core/widgets/pressable_scale.dart';
import '../../../../../core/widgets/primary_pill_button.dart';
import '../../../domain/entities/category_item_entity.dart';

class OnboardingSectorStep extends StatefulWidget {
  final List<CategoryItemEntity> sectors;
  final dynamic selectedSectorId;
  final ValueChanged<CategoryItemEntity> onSectorSelected;
  final VoidCallback onNext;
  final bool isLoading;

  const OnboardingSectorStep({
    super.key,
    required this.sectors,
    required this.selectedSectorId,
    required this.onSectorSelected,
    required this.onNext,
    this.isLoading = false,
  });

  @override
  State<OnboardingSectorStep> createState() => _OnboardingSectorStepState();
}

class _OnboardingSectorStepState extends State<OnboardingSectorStep> {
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
    if (_search.isEmpty) return widget.sectors;
    return widget.sectors
        .where((s) => s.name.toLowerCase().contains(_search))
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
        Text(
          'Choose your Sector',
          style: AppTypography.titleLarge.copyWith(
            color: textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Select from the 18 official Peers Global industry sectors.',
          style: AppTypography.bodySmall.copyWith(
            color: textSecondary,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _searchController,
          hintText: 'Search sectors...',
          prefixIcon: const Icon(Icons.search, size: 20),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: widget.isLoading
              ? const Center(child: CircularProgressIndicator())
              : items.isEmpty
                  ? Center(
                      child: Text(
                        'No sectors found.',
                        style: AppTypography.bodyMedium.copyWith(
                          color: textSecondary,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final s = items[index];
                        final isSelected = widget.selectedSectorId != null &&
                            widget.selectedSectorId.toString() ==
                                s.id.toString();

                        return PressableScale(
                          onPressed: () => widget.onSectorSelected(s),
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
                                s.name,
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
          label: 'Next',
          onPressed: widget.selectedSectorId != null ? widget.onNext : null,
          showArrow: true,
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
