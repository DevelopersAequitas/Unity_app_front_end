import 'package:flutter/material.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';

class BuildCircleDeclarationsSection extends StatelessWidget {
  final bool rulebookAccepted;
  final ValueChanged<bool> onRulebookChanged;
  final bool oneMemberPerCategory;
  final ValueChanged<bool> onOneMemberChanged;
  final bool permissionToShare;
  final ValueChanged<bool> onPermissionChanged;
  final bool allInfoTrue;
  final ValueChanged<bool> onAllInfoChanged;

  const BuildCircleDeclarationsSection({
    super.key,
    required this.rulebookAccepted,
    required this.onRulebookChanged,
    required this.oneMemberPerCategory,
    required this.onOneMemberChanged,
    required this.permissionToShare,
    required this.onPermissionChanged,
    required this.allInfoTrue,
    required this.onAllInfoChanged,
  });

  Widget _buildCheckTile({required String title, required bool value, required ValueChanged<bool> onChanged}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: Checkbox(
                value: value,
                activeColor: AppColor.primaryPink,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                onChanged: (v) => onChanged(v ?? false),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: AppTypography.bodySmall.copyWith(fontSize: 12, height: 1.3, color: AppColor.lightTextPrimary))),
          ],
        ),
      ),
    );
  }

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
            Text('6. Review & Declarations', style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
          ]),
          const SizedBox(height: 14),
          _buildCheckTile(
            title: 'I have read and accepted the Peers Unity Rulebook & Community Guidelines.',
            value: rulebookAccepted,
            onChanged: onRulebookChanged,
          ),
          _buildCheckTile(
            title: 'One member per category: I confirm each seat is strictly unique within this circle.',
            value: oneMemberPerCategory,
            onChanged: onOneMemberChanged,
          ),
          _buildCheckTile(
            title: 'I have explicit permission from these peers to share their contact details.',
            value: permissionToShare,
            onChanged: onPermissionChanged,
          ),
          _buildCheckTile(
            title: 'All information provided in this proposal is accurate and true.',
            value: allInfoTrue,
            onChanged: onAllInfoChanged,
          ),
        ],
      ),
    );
  }
}

