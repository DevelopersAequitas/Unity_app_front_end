import 'package:flutter/material.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';

class BuildCircleChipsRow extends StatelessWidget {
  final String title;
  final List<String> options;
  final List<String> labels;
  final String selectedValue;
  final ValueChanged<String> onChanged;

  const BuildCircleChipsRow({
    super.key,
    required this.title,
    required this.options,
    required this.labels,
    required this.selectedValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.labelMedium.copyWith(
            color: AppColor.lightTextSecondary,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: List.generate(options.length, (index) {
            final val = options[index];
            final lbl = labels[index];
            final isSelected = selectedValue == val;

            return ChoiceChip(
              label: Text(lbl),
              selected: isSelected,
              showCheckmark: true,
              checkmarkColor: AppColor.primaryPink,
              onSelected: (_) => onChanged(val),
              selectedColor: AppColor.badgePinkBg,
              side: BorderSide(
                color: isSelected ? AppColor.primaryPink : AppColor.lightBorder,
              ),
              labelStyle: AppTypography.bodySmall.copyWith(
                color: isSelected
                    ? AppColor.primaryPink
                    : AppColor.lightTextPrimary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                fontSize: 12,
              ),
            );
          }),
        ),
      ],
    );
  }
}
