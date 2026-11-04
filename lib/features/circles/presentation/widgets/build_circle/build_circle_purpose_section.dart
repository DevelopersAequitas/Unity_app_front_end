import 'package:flutter/material.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';

class BuildCirclePurposeSection extends StatelessWidget {
  final TextEditingController whyCircleController;
  final TextEditingController idealMemberController;
  final TextEditingController problemSolvedController;

  const BuildCirclePurposeSection({
    super.key,
    required this.whyCircleController,
    required this.idealMemberController,
    required this.problemSolvedController,
  });

  InputDecoration _dec(String lbl, [String? hint]) => InputDecoration(
        labelText: lbl, hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColor.lightBorder)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColor.lightBorder)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColor.primaryBlue, width: 1.5)),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColor.lightSurface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColor.lightBorder)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(width: 4, height: 16, decoration: BoxDecoration(gradient: AppColor.brandGradient, borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 8),
            Text('Why this Circle & Purpose', style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
          ]),
          const SizedBox(height: 14),
          TextFormField(
            controller: whyCircleController, maxLines: 2,
            decoration: _dec('Why this Circle? *', 'e.g. Growing demand for networking among realty developers'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Please explain why you are starting this circle' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: idealMemberController, maxLines: 2,
            decoration: _dec('Who is the Ideal Member? *', 'e.g. Founders & partners of realty firms with 5+ yrs exp'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Please describe the ideal member profile' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: problemSolvedController, maxLines: 2,
            decoration: _dec('What Problem will it Solve? *', 'e.g. Cross-border collaborative dealmaking & trust'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Please describe the problem this circle solves' : null,
          ),
        ],
      ),
    );
  }
}
