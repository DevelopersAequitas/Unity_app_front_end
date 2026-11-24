import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:unity_app/core/models/country_entity.dart';
import '../../../../../core/theme/app_color.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/primary_pill_button.dart';
import '../country_code_sheet.dart';

class RegStepMobile extends StatelessWidget {
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final String countryCode;
  final ValueChanged<String> onCountryCodeChanged;
  final VoidCallback onNext;

  const RegStepMobile({
    super.key,
    required this.phoneController,
    required this.emailController,
    required this.countryCode,
    required this.onCountryCodeChanged,
    required this.onNext,
  });

  Future<void> _pickCountry(BuildContext context) async {
    final selected = await CountryCodeSheet.show(context, countryCode);
    if (selected != null) {
      onCountryCodeChanged(selected.dialCode);
    }
  }

  String _getFlag(String code) {
    try {
      final found = CountryCodeSheet.fallbackCountries.firstWhere(
        (c) => c.dialCode == code,
        orElse: () =>
            const CountryEntity(name: '', code: '', dialCode: '', flag: '🌐'),
      );
      return found.flag.isNotEmpty ? found.flag : '🌐';
    } catch (_) {
      return '🌐';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(
          "What's your mobile number?",
          style: AppTypography.titleLarge.copyWith(
            color: textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'We will send a quick WhatsApp confirmation code to verify your phone.',
          style: AppTypography.bodySmall.copyWith(
            color: textSecondary,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 24),
        // Email field
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: isDark ? AppColor.darkSurface : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? AppColor.darkBorder : const Color(0xFFE2E8F0),
            ),
          ),
          child: TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: 'Email address',
              icon: Icon(Icons.mail_outline_rounded, size: 20),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Mobile number with country code
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: isDark ? AppColor.darkSurface : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? AppColor.darkBorder : const Color(0xFFE2E8F0),
            ),
          ),
          child: Row(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _pickCountry(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _getFlag(countryCode),
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        countryCode,
                        style: AppTypography.bodyMedium.copyWith(
                          fontWeight: FontWeight.w500,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                height: 20,
                width: 1,
                color: isDark ? AppColor.darkBorder : const Color(0xFFCBD5E1),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(15),
                  ],
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Mobile number',
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.verified_user_outlined,
              size: 16,
              color: AppColor.success,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'By tapping Next, you agree to receive official verification messages via WhatsApp and SMS.',
                style: AppTypography.bodySmall.copyWith(
                  color: textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
        const Spacer(),
        PrimaryPillButton(
          label: 'Next',
          onPressed: onNext,
          showArrow: true,
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
