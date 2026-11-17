import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../domain/entities/peer_profile_entity.dart';

class SpeedNetworkingPreviewProfileCard extends StatelessWidget {
  final PeerProfileEntity peer;
  final bool peerAccepted;

  const SpeedNetworkingPreviewProfileCard({
    super.key,
    required this.peer,
    this.peerAccepted = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final subtleSurface = isDark
        ? AppColor.darkSurfaceSubtle
        : AppColor.lightSurfaceSubtle;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPrimary = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final textSecondary = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;
    final textMuted = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextMuted;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: borderColor.withValues(alpha: isDark ? 0.9 : 0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
            spreadRadius: 2,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.14 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompactHeight = constraints.maxHeight < 340;
            final showExtraDetails = constraints.maxHeight >= 380;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildPhoto(isDark),
                      Positioned(
                        top: 14,
                        left: 14,
                        child: _TopBadgePill(
                          icon: peerAccepted
                              ? Icons.check_circle_rounded
                              : Icons.bolt_rounded,
                          label: peerAccepted ? 'PEER READY' : 'MATCH FOUND',
                          accentColor: peerAccepted
                              ? AppColor.success
                              : AppColor.primaryBlue,
                          isDark: isDark,
                        ),
                      ),
                      if (peer.round > 0)
                        Positioned(
                          top: 14,
                          right: 14,
                          child: _TopBadgePill(
                            icon: Icons.videocam_rounded,
                            label: 'ROUND ${peer.round}',
                            accentColor: textPrimary,
                            isDark: isDark,
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  color: surfaceColor,
                  padding: EdgeInsets.fromLTRB(
                    18,
                    isCompactHeight ? 10 : 14,
                    18,
                    isCompactHeight ? 12 : 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              peer.name.toUpperCase(),
                              style: AppTypography.titleLarge.copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: textPrimary,
                                letterSpacing: 0.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.person_rounded,
                                size: 17,
                                color: AppColor.primaryBlue,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${peer.impactScore}',
                                style: AppTypography.bodyLarge.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 13,
                            color: textSecondary,
                          ),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              peer.city.isNotEmpty ? peer.city : 'India',
                              style: AppTypography.bodyMedium.copyWith(
                                color: textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (peer.industry.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColor.primaryBlue.withValues(
                                    alpha: 0.08,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: AppColor.primaryBlue.withValues(
                                      alpha: 0.2,
                                    ),
                                    width: 0.8,
                                  ),
                                ),
                                child: Text(
                                  peer.industry,
                                  style: AppTypography.labelSmall.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppColor.primaryBlue,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: isCompactHeight ? 8 : 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: subtleSurface,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColor.darkSurface
                                    : AppColor.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.04),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.apartment_rounded,
                                  color: textSecondary,
                                  size: 22,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    (peer.company.isNotEmpty
                                            ? peer.company
                                            : 'INDEPENDENT')
                                        .toUpperCase(),
                                    style: AppTypography.labelLarge.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: textPrimary,
                                      letterSpacing: 0.3,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (peer.designation.isNotEmpty ||
                                      peer.industry.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    RichText(
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      text: TextSpan(
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: textSecondary,
                                        ),
                                        children: [
                                          if (peer.designation.isNotEmpty)
                                            TextSpan(
                                              text: peer.designation
                                                  .toUpperCase(),
                                              style: TextStyle(
                                                fontWeight: FontWeight.w500,
                                                color: textMuted,
                                              ),
                                            ),
                                          if (peer.designation.isNotEmpty &&
                                              peer.industry.isNotEmpty)
                                            const TextSpan(text: ' • '),
                                          if (peer.industry.isNotEmpty)
                                            TextSpan(
                                              text: peer.industry,
                                              style: TextStyle(
                                                fontWeight: FontWeight.w500,
                                                color: textMuted,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (showExtraDetails && peer.bio.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          peer.bio,
                          style: AppTypography.bodySmall.copyWith(
                            color: textSecondary,
                            height: 1.4,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      if (showExtraDetails && peer.skills.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: peer.skills.take(3).map((skill) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColor.primaryBlue.withValues(
                                  alpha: 0.1,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                skill,
                                style: AppTypography.labelSmall.copyWith(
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
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPhoto(bool isDark) {
    final url = peer.avatarUrl.trim();
    if (url.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        memCacheWidth: 800,
        placeholder: (context, _) => Container(
          color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
          child: const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColor.primaryBlue,
            ),
          ),
        ),
        errorWidget: (context, _, _) => _buildFallbackPhoto(),
      );
    }
    return _buildFallbackPhoto();
  }

  Widget _buildFallbackPhoto() {
    final gradient = AppAvatar.getGradientForName(peer.name);
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(gradient: gradient),
      child: Center(
        child: Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            color: AppColor.white.withValues(alpha: 0.2),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColor.white.withValues(alpha: 0.6),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: Text(
              peer.name.isNotEmpty ? peer.name[0].toUpperCase() : 'P',
              style: const TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.w500,
                color: AppColor.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBadgePill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accentColor;
  final bool isDark;

  const _TopBadgePill({
    required this.icon,
    required this.label,
    required this.accentColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isDark ? AppColor.darkSurface : AppColor.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: accentColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: accentColor,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
