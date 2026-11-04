import 'package:flutter/material.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';

class BuildCircleLeadershipSection extends StatelessWidget {
  final bool isSkipped;
  final ValueChanged<bool> onSkipChanged;
  final TextEditingController directorNameController;
  final TextEditingController directorPhoneController;
  final TextEditingController chair1NameController;
  final TextEditingController chair1PhoneController;
  final TextEditingController chair2NameController;
  final TextEditingController chair2PhoneController;
  final TextEditingController chair3NameController;
  final TextEditingController chair3PhoneController;

  const BuildCircleLeadershipSection({
    super.key,
    required this.isSkipped,
    required this.onSkipChanged,
    required this.directorNameController,
    required this.directorPhoneController,
    required this.chair1NameController,
    required this.chair1PhoneController,
    required this.chair2NameController,
    required this.chair2PhoneController,
    required this.chair3NameController,
    required this.chair3PhoneController,
  });

  InputDecoration _dec(String lbl, [String? hint]) => InputDecoration(
        labelText: lbl, hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColor.lightBorder)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColor.lightBorder)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColor.primaryBlue, width: 1.5)),
      );

  Widget _leaderField(String role, TextEditingController nameCtrl, TextEditingController phoneCtrl, String nHint, String pHint) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(controller: nameCtrl, decoration: _dec('$role Name', nHint)),
          const SizedBox(height: 10),
          TextFormField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: _dec('$role Phone', pHint)),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColor.lightSurface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColor.lightBorder)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(width: 4, height: 16, decoration: BoxDecoration(gradient: AppColor.brandGradient, borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 8),
                  Text('4. Leadership (Optional)', style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
                ],
              ),
              TextButton(
                onPressed: () => onSkipChanged(!isSkipped),
                style: TextButton.styleFrom(visualDensity: VisualDensity.compact, padding: EdgeInsets.zero),
                child: Text(isSkipped ? 'Add Team' : 'Skip', style: AppTypography.labelSmall.copyWith(color: AppColor.primaryBlue, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            isSkipped ? 'Leadership skipped. Circle Director and 3 Chairs will be named after approval.' : 'Circle Director and 3 Chairs lead the circle. If skipped, they are named after approval.',
            style: AppTypography.labelSmall.copyWith(color: AppColor.lightTextSecondary, fontSize: 11.5),
          ),
          if (isSkipped) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(color: AppColor.primaryBlue.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8)),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 16, color: AppColor.primaryBlue),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Optional: You can skip this step now and name your leaders after approval.', style: AppTypography.labelSmall.copyWith(color: AppColor.primaryBlue, fontSize: 11))),
                ],
              ),
            ),
          ] else ...[
            const SizedBox(height: 14),
            _leaderField('Circle Director', directorNameController, directorPhoneController, 'e.g. Ramesh Patel', 'e.g. 9825011111'),
            const SizedBox(height: 12),
            _leaderField('Chair 1', chair1NameController, chair1PhoneController, 'e.g. Pooja Shah', 'e.g. 9825022222'),
            const SizedBox(height: 12),
            _leaderField('Chair 2', chair2NameController, chair2PhoneController, 'e.g. Kunal Dave', 'e.g. 9825033333'),
            const SizedBox(height: 12),
            _leaderField('Chair 3', chair3NameController, chair3PhoneController, 'e.g. Amit Mehta', 'e.g. 9825044444'),
          ],
        ],
      ),
    );
  }
}
