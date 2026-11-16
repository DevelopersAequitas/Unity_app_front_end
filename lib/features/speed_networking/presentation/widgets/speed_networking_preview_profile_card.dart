import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../domain/entities/peer_profile_entity.dart';

class SpeedNetworkingPreviewProfileCard extends StatelessWidget {
  final PeerProfileEntity peer;

  const SpeedNetworkingPreviewProfileCard({super.key, required this.peer});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColor.darkSurface : AppColor.white;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          AppAvatar(
            imageUrl: peer.avatarUrl,
            name: peer.name,
            size: 80,
          ),
          const SizedBox(height: 16),
          Text(
            peer.name,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: textPrimary,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (peer.designation.isNotEmpty || peer.company.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              [
                if (peer.designation.isNotEmpty) peer.designation,
                if (peer.company.isNotEmpty) peer.company,
              ].join(' • '),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: textSecondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (peer.city.isNotEmpty || peer.industry.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                if (peer.city.isNotEmpty)
                  _MetaChip(
                    icon: Icons.location_on_outlined,
                    label: peer.city,
                    textColor: textPrimary,
                    borderColor: borderColor,
                    bgColor: isDark
                        ? AppColor.darkSurfaceSubtle
                        : AppColor.lightSurfaceSubtle,
                  ),
                if (peer.industry.isNotEmpty)
                  _MetaChip(
                    label: peer.industry,
                    textColor: AppColor.primaryBlue,
                    borderColor: AppColor.primaryBlue.withValues(alpha: 0.3),
                    bgColor: AppColor.primaryBlue.withValues(alpha: 0.1),
                  ),
              ],
            ),
          ],
          if (peer.bio.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColor.darkSurfaceSubtle
                    : AppColor.lightSurfaceMuted,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                peer.bio,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: textSecondary,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          if (peer.skills.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: peer.skills.take(4).map((skill) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.primaryBlue.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    skill,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColor.primaryBlue,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData? icon;
  final String label;
  final Color textColor;
  final Color borderColor;
  final Color bgColor;

  const _MetaChip({
    this.icon,
    required this.label,
    required this.textColor,
    required this.borderColor,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: AppColor.primaryBlue),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
