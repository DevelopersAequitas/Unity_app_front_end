import 'package:flutter/material.dart';
import '../../../../../core/theme/app_color.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../../../core/widgets/primary_pill_button.dart';

class OnboardingCompanyStep extends StatefulWidget {
  final TextEditingController companyController;
  final TextEditingController designationController;
  final VoidCallback onNext;

  const OnboardingCompanyStep({
    super.key,
    required this.companyController,
    required this.designationController,
    required this.onNext,
  });

  @override
  State<OnboardingCompanyStep> createState() => _OnboardingCompanyStepState();
}

class _OnboardingCompanyStepState extends State<OnboardingCompanyStep> {
  static const List<String> _designationOptions = [
    'Founder',
    'Co-Founder',
    'CEO',
    'Director',
    'Managing Director',
    'Partner',
    'Proprietor',
    'Consultant',
    'President',
    'Manager',
  ];

  @override
  void initState() {
    super.initState();
    widget.companyController.addListener(_onTextChanged);
    widget.designationController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.companyController.removeListener(_onTextChanged);
    widget.designationController.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  void _selectDesignation(String option) {
    if (widget.designationController.text.trim().toLowerCase() ==
        option.toLowerCase()) {
      widget.designationController.clear();
    } else {
      widget.designationController.text = option;
      widget.designationController.selection = TextSelection.fromPosition(
        TextPosition(offset: option.length),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    final hasCompany = widget.companyController.text.trim().isNotEmpty;
    final currentDesignation =
        widget.designationController.text.trim().toLowerCase();

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                Text(
                  "What's your company name?",
                  style: AppTypography.titleLarge.copyWith(
                    color: textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tell us about your business or enterprise to help peers find you.',
                  style: AppTypography.bodySmall.copyWith(
                    color: textSecondary,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 24),
                AppTextField(
                  controller: widget.companyController,
                  hintText: 'Company or Business name',
                  textInputAction: hasCompany
                      ? TextInputAction.next
                      : TextInputAction.done,
                ),
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 250),
                  crossFadeState: hasCompany
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  firstChild: const SizedBox(width: double.infinity),
                  secondChild: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      Text(
                        'Your Designation',
                        style: AppTypography.labelLarge.copyWith(
                          color: textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Select from popular roles or type your own.',
                        style: AppTypography.bodySmall.copyWith(
                          color: textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 10),
                      AppTextField(
                        controller: widget.designationController,
                        hintText: 'Your designation (e.g. Founder, CEO, Director)',
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => widget.onNext(),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _designationOptions.map((opt) {
                          final isSelected =
                              currentDesignation == opt.toLowerCase();
                          return InkWell(
                            onTap: () => _selectDesignation(opt),
                            borderRadius: BorderRadius.circular(20),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColor.primaryBlue
                                    : (isDark
                                        ? AppColor.darkSurface
                                        : AppColor.lightSurfaceSubtle),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColor.primaryBlue
                                      : (isDark
                                          ? AppColor.darkBorder
                                          : AppColor.lightBorder),
                                  width: 1.2,
                                ),
                              ),
                              child: Text(
                                opt,
                                style: AppTypography.bodySmall.copyWith(
                                  color: isSelected
                                      ? Colors.white
                                      : (isDark
                                          ? AppColor.darkTextPrimary
                                          : AppColor.lightTextPrimary),
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        PrimaryPillButton(
          label: 'Next',
          onPressed: widget.onNext,
          showArrow: true,
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
