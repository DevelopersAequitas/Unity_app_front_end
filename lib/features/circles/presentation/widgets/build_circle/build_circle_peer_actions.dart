import 'package:flutter/material.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';

class BuildCirclePeerActions extends StatelessWidget {
  final VoidCallback? onPickFromApp;
  final VoidCallback onPickFromContacts;
  final VoidCallback onAddManually;

  const BuildCirclePeerActions({
    super.key,
    this.onPickFromApp,
    required this.onPickFromContacts,
    required this.onAddManually,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // 'From App' commented out for now
        Expanded(
          child: _buildActionButton(
            icon: Icons.contacts_rounded,
            label: 'Add from Contacts',
            isPrimary: true,
            onTap: onPickFromContacts,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildActionButton(
            icon: Icons.add_circle_outline_rounded,
            label: 'Manual Entry',
            isPrimary: false,
            onTap: onAddManually,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required bool isPrimary,
    required VoidCallback onTap,
  }) {
    if (isPrimary) {
      return Container(
        decoration: BoxDecoration(
          gradient: AppColor.brandGradient,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Material(
          color: AppColor.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 15, color: AppColor.white),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColor.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColor.lightTextPrimary,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        side: const BorderSide(color: AppColor.lightBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      icon: Icon(icon, size: 14, color: AppColor.primaryPink),
      label: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.labelSmall.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
      onPressed: onTap,
    );
  }
}
