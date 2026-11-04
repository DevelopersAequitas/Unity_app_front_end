import 'package:flutter/material.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';
import 'package:unity_app/features/circles/domain/entities/circle_category_entity.dart';
import 'build_circle_chips_row.dart';
import 'build_circle_picker_sheet.dart';

class BuildCircleDetailsSection extends StatelessWidget {
  final String circleType;
  final ValueChanged<String> onCircleTypeChanged;
  final TextEditingController circleNameController, cityController, descriptionController;
  final List<CircleCategoryEntity> categories;
  final CircleCategoryEntity? selectedCategory;
  final ValueChanged<CircleCategoryEntity?> onCategoryChanged;

  const BuildCircleDetailsSection({
    super.key,
    required this.circleType,
    required this.onCircleTypeChanged,
    required this.circleNameController,
    required this.cityController,
    required this.descriptionController,
    required this.categories,
    required this.selectedCategory,
    required this.onCategoryChanged,
  });

  List<CircleCategoryEntity> get _filteredCategories {
    if (categories.isEmpty) return const [];
    final active = categories.where((c) => c.isActive).toList();
    active.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    if (circleType == 'interest') {
      return active.length > 9 ? active.sublist(9) : active;
    }
    return active.length > 9 ? active.sublist(0, 9) : active;
  }

  InputDecoration _dec(String lbl, [String? hint]) => InputDecoration(
        labelText: lbl,
        hintText: hint,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColor.lightBorder)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColor.lightBorder)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide:
                const BorderSide(color: AppColor.primaryBlue, width: 1.5)),
      );

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredCategories;
    final currentVal =
        filtered.contains(selectedCategory) ? selectedCategory : null;
    final catLabel = circleType == 'interest'
        ? 'Select Interest Category *'
        : 'Select Industry Category *';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppColor.lightSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColor.lightBorder)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                    gradient: AppColor.brandGradient,
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 8),
            Text('1. Circle Basics',
                style: AppTypography.titleSmall
                    .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
          ]),
          const SizedBox(height: 14),
          BuildCircleChipsRow(
            title: 'Circle Type',
            options: const ['industry', 'interest'],
            labels: const ['Industry Circle', 'Interest Circle'],
            selectedValue: circleType,
            onChanged: onCircleTypeChanged,
          ),
          const SizedBox(height: 12),
          // Category Field
          FormField<CircleCategoryEntity>(
            key: ValueKey('$circleType-${currentVal?.id}'),
            validator: (_) =>
                currentVal == null ? 'Please select a category' : null,
            builder: (fieldState) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () async {
                    final chosen =
                        await BuildCirclePickerSheet.show<CircleCategoryEntity>(
                      context,
                      title: circleType == 'interest'
                          ? 'Select Interest Category'
                          : 'Select Industry Category',
                      items: filtered,
                      selectedItem: currentVal,
                      itemLabel: (c) => c.name,
                    );
                    if (chosen != null) {
                      onCategoryChanged(chosen);
                      fieldState.didChange(chosen);
                    }
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: InputDecorator(
                    decoration: _dec(catLabel).copyWith(
                        suffixIcon: const Icon(Icons.keyboard_arrow_down,
                            color: AppColor.lightTextSecondary)),
                    child: Text(
                      currentVal?.name ?? 'Choose Category',
                      style: currentVal != null
                          ? AppTypography.bodySmall
                              .copyWith(color: AppColor.lightTextPrimary)
                          : AppTypography.bodySmall
                              .copyWith(color: AppColor.lightTextSecondary),
                    ),
                  ),
                ),
                if (fieldState.hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, left: 12),
                    child: Text(fieldState.errorText!,
                        style: AppTypography.labelSmall
                            .copyWith(color: AppColor.error, fontSize: 11)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
              controller: cityController,
              decoration: _dec('City / District', 'e.g. Ahmedabad, Mumbai')),
          const SizedBox(height: 12),
          TextFormField(
            controller: circleNameController,
            maxLength: 200,
            autofillHints: null,
            decoration: _dec('Circle Name *', 'Enter circle name')
                .copyWith(counterText: ''),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Please enter a circle name'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
              controller: descriptionController,
              maxLines: 2,
              decoration: _dec('Vision / Description (Optional)',
                  'Describe the circle purpose')),
        ],
      ),
    );
  }
}
