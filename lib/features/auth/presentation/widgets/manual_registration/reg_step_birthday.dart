import 'package:flutter/material.dart';
import '../../../../../core/theme/app_color.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/app_date_picker_dialog.dart';
import '../../../../../core/widgets/pressable_scale.dart';
import '../../../../../core/widgets/primary_pill_button.dart';

class RegStepBirthday extends StatelessWidget {
  final String? selectedDob;
  final ValueChanged<String> onDateSelected;
  final VoidCallback onNext;
  final bool isLoading;

  const RegStepBirthday({
    super.key,
    required this.selectedDob,
    required this.onDateSelected,
    required this.onNext,
    this.isLoading = false,
  });

  DateTime? get _parsedDate {
    if (selectedDob == null || selectedDob!.isEmpty) return null;
    try {
      return DateTime.parse(selectedDob!);
    } catch (_) {
      return null;
    }
  }

  int? get _age {
    final date = _parsedDate;
    if (date == null) return null;
    final now = DateTime.now();
    int age = now.year - date.year;
    if (now.month < date.month ||
        (now.month == date.month && now.day < date.day)) {
      age--;
    }
    return age;
  }

  String get _formattedDisplayDate {
    final date = _parsedDate;
    if (date == null) return 'Select date of birth';
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await AppDatePickerDialog.show(
      context,
      title: 'Select Date of Birth',
      initialDate: _parsedDate ?? DateTime(now.year - 24, 1, 1),
      firstDate: DateTime(1930),
      lastDate: DateTime(now.year - 18, now.month, now.day),
    );

    if (picked != null) {
      final formatted =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      onDateSelected(formatted);
    }
  }

  void _showWhyBirthdayDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColor.darkSurface : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Why we ask for your birthday',
          style: AppTypography.titleMedium.copyWith(
            fontWeight: FontWeight.w500,
            color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary,
          ),
        ),
        content: Text(
          'Your birth date is never displayed on your public profile. We only use it to verify age eligibility and share a celebration post on timeline on your special day!',
          style: AppTypography.bodySmall.copyWith(
            color: isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final textSecondary = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(
          'Are you 18+?',
          style: AppTypography.titleLarge.copyWith(
            color: textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(
            text:
                'Choose your date of birth. This will not be shown on your profile. ',
            style: AppTypography.bodySmall.copyWith(
              color: textSecondary,
              fontWeight: FontWeight.w400,
              height: 1.45,
            ),
            children: [
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: GestureDetector(
                  onTap: () => _showWhyBirthdayDialog(context),
                  child: Text(
                    'Why do I need to provide my birthday?',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColor.primaryBlue,
                      fontWeight: FontWeight.w500,
                      height: 1.45,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        PressableScale(
          onPressed: () => _pickDate(context),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: isDark ? AppColor.darkSurface : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? AppColor.darkBorder : const Color(0xFFE2E8F0),
                width: 1.2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _age != null ? 'Birthday ($_age years old)' : 'Birthday',
                  style: AppTypography.bodySmall.copyWith(
                    color: textSecondary,
                    fontWeight: FontWeight.w400,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formattedDisplayDate,
                  style: AppTypography.bodyLarge.copyWith(
                    color: _parsedDate != null ? textPrimary : textSecondary,
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
        const Spacer(),
        PrimaryPillButton(
          label: 'Next',
          isLoading: isLoading,
          onPressed: onNext,
          showArrow: true,
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
