import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/constants/app_environment.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../highlights/domain/entities/introduced_peer_entity.dart';
import '../../../milestones/domain/entities/milestone_entity.dart';
import '../../../peers/domain/entities/peer_entity.dart';
import '../../../peers/presentation/screens/peer_introduced_peers_screen.dart';
import '../../../p2p_meetings/presentation/widgets/scheduled/schedule_p2p_meeting_sheet.dart';
import '../../../profile/domain/entities/profile_entity.dart';
import '../../../profile/presentation/widgets/intro_video_player_dialog.dart';
import '../../../peers/presentation/widgets/peer_profile/peer_earned_badges_card.dart';

class PeerProfilePreviewSheet extends StatefulWidget {
  final String peerId;
  final String displayName;
  final String? photoUrl;
  final String? title;
  final String? designation;
  final String? companyName;
  final String? leaderRole;
  final String? category;
  final String? address;
  final String? city;
  final int? lifeImpactedCount;
  final bool isOnline;
  final bool isVerified;
  final bool isPro;

  const PeerProfilePreviewSheet({
    super.key,
    required this.peerId,
    required this.displayName,
    this.photoUrl,
    this.title,
    this.designation,
    this.companyName,
    this.leaderRole,
    this.category,
    this.address,
    this.city,
    this.lifeImpactedCount,
    this.isOnline = false,
    this.isVerified = false,
    this.isPro = false,
  });

  static Future<void> show(
    BuildContext context, {
    required String peerId,
    required String displayName,
    String? photoUrl,
    String? title,
    String? designation,
    String? companyName,
    String? leaderRole,
    String? category,
    String? address,
    String? city,
    int? lifeImpactedCount,
    bool isOnline = false,
    bool isVerified = false,
    bool isPro = false,
  }) {
    HapticFeedback.lightImpact();
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (_) => PeerProfilePreviewSheet(
        peerId: peerId,
        displayName: displayName,
        photoUrl: photoUrl,
        title: title,
        designation: designation,
        companyName: companyName,
        leaderRole: leaderRole,
        category: category,
        address: address,
        city: city,
        lifeImpactedCount: lifeImpactedCount,
        isOnline: isOnline,
        isVerified: isVerified,
        isPro: isPro,
      ),
    );
  }

  @override
  State<PeerProfilePreviewSheet> createState() =>
      _PeerProfilePreviewSheetState();
}

class _PeerProfilePreviewSheetState extends State<PeerProfilePreviewSheet> {
  ProfileEntity? _fullProfile;
  List<BadgeDetailEntity> _earnedBadges = const [];
  List<IntroducedPeerEntity> _introducedPeers = const [];
  // ignore: unused_field
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchFullProfile();
    _fetchBadges();
    _fetchIntroducedPeers();
  }

  void _fetchFullProfile() {
    if (widget.peerId.isEmpty) return;
    _isLoading = true;
    try {
      AppDependencies.instance
          .getMemberProfileUseCase(widget.peerId)
          .then((profile) {
            if (mounted) {
              setState(() {
                _fullProfile = profile;
                _isLoading = false;
              });
            }
          })
          .catchError((_) {
            if (mounted) {
              setState(() => _isLoading = false);
            }
          });
    } catch (_) {
      _isLoading = false;
    }
  }

  void _fetchBadges() {
    if (widget.peerId.isEmpty) return;
    try {
      AppDependencies.instance
          .getPeerBadgesUseCase(widget.peerId)
          .then((badges) {
            if (mounted) {
              setState(() {
                _earnedBadges = badges;
              });
            }
          })
          .catchError((_) {});
    } catch (_) {}
  }

  void _fetchIntroducedPeers() {
    if (widget.peerId.isEmpty) return;
    try {
      AppDependencies.instance
          .getMemberIntroducedPeersUseCase(widget.peerId)
          .then((peers) {
            if (mounted && peers.isNotEmpty) {
              setState(() {
                _introducedPeers = peers;
              });
            }
          })
          .catchError((_) {});
    } catch (_) {}
  }

  String? get _effectiveVideoUrl {
    if (_fullProfile?.profileVideoUrl != null &&
        _fullProfile!.profileVideoUrl!.trim().isNotEmpty) {
      return _fullProfile!.profileVideoUrl!.trim();
    }
    if (_fullProfile?.profileVideoId != null &&
        _fullProfile!.profileVideoId!.trim().isNotEmpty) {
      return '${AppEnvironment.baseUrl}/files/${_fullProfile!.profileVideoId!.trim()}';
    }
    return null;
  }

  String _formatCount(int number) {
    if (number >= 1000000) {
      final val = (number / 1000000).toStringAsFixed(1);
      return '${val.endsWith('.0') ? val.substring(0, val.length - 2) : val}M';
    }
    if (number >= 1000) {
      final val = (number / 1000).toStringAsFixed(1);
      return '${val.endsWith('.0') ? val.substring(0, val.length - 2) : val}K';
    }
    return '$number';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final effectiveName = _fullProfile?.displayName ?? widget.displayName;
    final effectivePhoto = _fullProfile?.profilePhotoUrl ?? widget.photoUrl;
    final effectiveDesignation =
        _fullProfile?.designation?.trim() ??
        widget.designation?.trim() ??
        widget.title?.trim() ??
        widget.leaderRole?.trim();
    final effectiveCompany =
        _fullProfile?.companyName?.trim() ?? widget.companyName?.trim();
    final effectiveLocation = _fullProfile?.address?.trim().isNotEmpty == true
        ? _fullProfile!.address!.trim()
        : (_fullProfile?.formattedLocation.trim().isNotEmpty == true
              ? _fullProfile!.formattedLocation.trim()
              : (widget.address?.trim().isNotEmpty == true
                    ? widget.address!.trim()
                    : widget.city?.trim()));
    final effectiveImpact =
        _fullProfile?.lifeImpactedCount ?? widget.lifeImpactedCount ?? 0;
    final effectiveCategory =
        _fullProfile?.businessCategory ??
        _fullProfile?.mainBusinessCategory ??
        widget.category;
    final effectiveIsOnline = _fullProfile?.isOnline ?? widget.isOnline;
    final effectiveIsVerified = _fullProfile?.isVerified ?? widget.isVerified;
    final effectiveIsPro = _fullProfile?.isPro ?? widget.isPro;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.88,
          ),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF1E293B).withValues(alpha: 0.95)
                : Colors.white.withValues(alpha: 0.96),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(
                color: isDark
                    ? const Color(0xFF334155)
                    : const Color(0xFFE2E8F0),
                width: 1.2,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                18 +
                    math.max(
                      MediaQuery.paddingOf(context).bottom,
                      MediaQuery.viewPaddingOf(context).bottom,
                    ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Grab Handle
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white24 : Colors.black12,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Close Button
                  Align(
                    alignment: Alignment.topRight,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white10
                              : Colors.black.withValues(alpha: 0.05),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: isDark
                              ? AppColor.darkTextSecondary
                              : AppColor.lightTextSecondary,
                        ),
                      ),
                    ),
                  ),

                  // Enlarged Avatar with Status Glow
                  Center(
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(3.5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: effectiveIsPro
                                ? AppColor.brandGradient
                                : null,
                            border: !effectiveIsPro
                                ? Border.all(
                                    color: isDark
                                        ? const Color(0xFF334155)
                                        : const Color(0xFFE2E8F0),
                                    width: 2,
                                  )
                                : null,
                            boxShadow: effectiveIsPro
                                ? [
                                    BoxShadow(
                                      color: AppColor.primaryBlue.withValues(
                                        alpha: 0.35,
                                      ),
                                      blurRadius: 14,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : null,
                          ),
                          child: AppAvatar(
                            imageUrl: effectivePhoto,
                            name: effectiveName,
                            size: 80,
                            showOnlineBadge: false,
                          ),
                        ),
                        if (effectiveIsOnline)
                          Positioned(
                            right: 4,
                            bottom: 4,
                            child: Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: const Color(0xFF22C55E),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isDark
                                      ? const Color(0xFF1E293B)
                                      : Colors.white,
                                  width: 3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF22C55E,
                                    ).withValues(alpha: 0.5),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        if (_effectiveVideoUrl != null &&
                            _effectiveVideoUrl!.isNotEmpty)
                          Positioned(
                            left: 2,
                            bottom: 2,
                            child: GestureDetector(
                              onTap: () {
                                HapticFeedback.lightImpact();
                                IntroVideoPlayerDialog.show(
                                  context,
                                  videoUrl: _effectiveVideoUrl!,
                                  title: effectiveName,
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  gradient: AppColor.brandGradient,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isDark
                                        ? const Color(0xFF1E293B)
                                        : Colors.white,
                                    width: 2.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColor.primaryPink.withValues(
                                        alpha: 0.4,
                                      ),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.play_arrow_rounded,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Name & Verified / PRO Badges
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            effectiveName,
                            style: AppTypography.titleLarge.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppColor.darkTextPrimary
                                  : AppColor.lightTextPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (effectiveIsVerified) ...[
                          const SizedBox(width: 5),
                          const Icon(
                            Icons.verified_rounded,
                            size: 18,
                            color: AppColor.primaryBlue,
                          ),
                        ],
                        if (effectiveIsPro) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              gradient: AppColor.brandGradient,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'PRO',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Designation & Company
                  if ((effectiveDesignation != null &&
                          effectiveDesignation.isNotEmpty) ||
                      (effectiveCompany != null &&
                          effectiveCompany.isNotEmpty)) ...[
                    const SizedBox(height: 4),
                    Center(
                      child: Text(
                        [
                          if (effectiveDesignation != null &&
                              effectiveDesignation.isNotEmpty)
                            effectiveDesignation,
                          if (effectiveCompany != null &&
                              effectiveCompany.isNotEmpty)
                            effectiveCompany,
                        ].join(' @ '),
                        style: AppTypography.bodyMedium.copyWith(
                          color: isDark
                              ? AppColor.darkTextSecondary
                              : AppColor.lightTextSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],

                  // Address / Location
                  if (effectiveLocation != null &&
                      effectiveLocation.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: isDark
                              ? AppColor.primaryBlue.withValues(alpha: 0.9)
                              : AppColor.primaryBlue,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            effectiveLocation,
                            style: AppTypography.bodySmall.copyWith(
                              color: isDark
                                  ? AppColor.darkTextSecondary
                                  : AppColor.lightTextSecondary,
                              fontSize: 12,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),

                  // Status & Category Pills
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: effectiveIsOnline
                              ? (isDark
                                    ? const Color(
                                        0xFF14532D,
                                      ).withValues(alpha: 0.5)
                                    : const Color(0xFFDCFCE7))
                              : (isDark
                                    ? const Color(
                                        0xFF334155,
                                      ).withValues(alpha: 0.5)
                                    : const Color(0xFFF1F5F9)),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: effectiveIsOnline
                                    ? const Color(0xFF16A34A)
                                    : Colors.grey,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              effectiveIsOnline ? 'Active now' : 'Offline',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: effectiveIsOnline
                                    ? (isDark
                                          ? const Color(0xFF4ADE80)
                                          : const Color(0xFF15803D))
                                    : (isDark
                                          ? AppColor.darkTextSecondary
                                          : AppColor.lightTextSecondary),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (effectiveCategory != null &&
                          effectiveCategory.trim().isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColor.primaryBlue.withValues(alpha: 0.15)
                                : const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isDark
                                  ? AppColor.primaryBlue.withValues(alpha: 0.3)
                                  : const Color(0xFFBFDBFE),
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.work_outline_rounded,
                                size: 11,
                                color: AppColor.primaryBlue,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                effectiveCategory.trim(),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColor.primaryBlue,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Impact Score Highlight Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [
                                const Color(0xFF78350F).withValues(alpha: 0.35),
                                const Color(0xFFB45309).withValues(alpha: 0.25),
                              ]
                            : [
                                const Color(0xFFFEF3C7),
                                const Color(0xFFFDE68A),
                              ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFFF59E0B).withValues(alpha: 0.4)
                            : const Color(0xFFF59E0B).withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          'assets/icons-svg/life_impact_2d.svg',
                          width: 28,
                          height: 28,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Life Impact Score: ',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? const Color(0xFFFBBF24)
                                : const Color(0xFF92400E),
                          ),
                        ),
                        Text(
                          _formatCount(effectiveImpact),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF78350F),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Lives Impacted',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? const Color(0xFFFDE68A)
                                : const Color(0xFFB45309),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Peer Metrics Grid (Impact, P2P, Deals, Connections)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF0F172A).withValues(alpha: 0.6)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF334155).withValues(alpha: 0.6)
                            : const Color(0xFFE2E8F0),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _StatItem(
                          label: 'Impact',
                          value: _formatCount(effectiveImpact),
                          imageAsset: 'assets/icons-svg/life_impact_2d.svg',
                          fallbackIcon: Icons.local_fire_department_rounded,
                          iconColor: const Color(0xFFF97316),
                          isDark: isDark,
                        ),
                        _buildStatDivider(isDark),
                        _StatItem(
                          label: 'P2P Meets',
                          value: _formatCount(
                            _fullProfile?.p2pMeetingsCount ?? 0,
                          ),
                          imageAsset: 'assets/icons-svg/p2p_meeting_2d.svg',
                          fallbackIcon: Icons.calendar_today_rounded,
                          iconColor: const Color(0xFF3B82F6),
                          isDark: isDark,
                        ),
                        _buildStatDivider(isDark),
                        _StatItem(
                          label: 'Deals',
                          value: _formatCount(
                            _fullProfile?.businessDealsCount ?? 0,
                          ),
                          imageAsset: 'assets/icons-svg/business_deal_2d.svg',
                          fallbackIcon: Icons.business_center_rounded,
                          iconColor: const Color(0xFF10B981),
                          isDark: isDark,
                        ),
                        _buildStatDivider(isDark),
                        _StatItem(
                          label: 'Network',
                          value: _formatCount(
                            _fullProfile?.connectionCount ?? 0,
                          ),
                          imageAsset: 'assets/icons-svg/community_builders_2d.svg',
                          fallbackIcon: Icons.people_alt_rounded,
                          iconColor: const Color(0xFF8B5CF6),
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ),
                  // Earned Badges Showcase (if available)
                  if (_earnedBadges.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF0F172A).withValues(alpha: 0.6)
                            : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF334155).withValues(alpha: 0.6)
                              : const Color(0xFFE2E8F0),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              SvgPicture.asset(
                                'assets/icons-svg/badges_2d.svg',
                                width: 18,
                                height: 18,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Earned Badges (${_earnedBadges.length})',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? AppColor.darkTextPrimary
                                      : AppColor.lightTextPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 38,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: _earnedBadges.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (ctx, idx) {
                                final badge = _earnedBadges[idx];
                                return GestureDetector(
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    PeerEarnedBadgesCard.showBadgeDetailSheet(
                                      context,
                                      badge,
                                      effectiveName,
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? const Color(0xFF1E293B)
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: isDark
                                            ? const Color(0xFF334155)
                                            : const Color(0xFFE2E8F0),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (badge.badgeImageUrl.isNotEmpty)
                                          Image.network(
                                            badge.badgeImageUrl,
                                            width: 20,
                                            height: 20,
                                            fit: BoxFit.contain,
                                            errorBuilder: (_, _, _) =>
                                                const Icon(
                                                  Icons
                                                      .workspace_premium_rounded,
                                                  size: 16,
                                                  color: AppColor.primaryBlue,
                                                ),
                                          )
                                        else
                                          const Icon(
                                            Icons.workspace_premium_rounded,
                                            size: 16,
                                            color: AppColor.primaryBlue,
                                          ),
                                        const SizedBox(width: 6),
                                        Text(
                                          badge.title,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: isDark
                                                ? AppColor.darkTextPrimary
                                                : AppColor.lightTextPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  // Introduced Peers Showcase (shown only if member has introduced peers)
                  if (_introducedPeers.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF0F172A).withValues(alpha: 0.6)
                            : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF334155).withValues(alpha: 0.6)
                              : const Color(0xFFE2E8F0),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.people_alt_outlined,
                                size: 17,
                                color: AppColor.primaryBlue,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Introduced Peers (${_introducedPeers.length})',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: isDark
                                      ? AppColor.darkTextPrimary
                                      : AppColor.lightTextPrimary,
                                ),
                              ),
                              const Spacer(),
                              GestureDetector(
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  final nav = Navigator.of(context);
                                  nav.pop();
                                  nav.push(
                                    MaterialPageRoute(
                                      builder: (_) => PeerIntroducedPeersScreen(
                                        peerId: _fullProfile?.id.isNotEmpty == true
                                            ? _fullProfile!.id
                                            : widget.peerId,
                                        peerName: effectiveName,
                                        initialPeers: _introducedPeers,
                                      ),
                                    ),
                                  );
                                },
                                child: const Text(
                                  'View All',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                    color: AppColor.primaryBlue,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 40,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: _introducedPeers.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (ctx, idx) {
                                final item = _introducedPeers[idx];
                                return GestureDetector(
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    if (item.id.isEmpty) return;
                                    final nav = Navigator.of(context);
                                    nav.pop();
                                    nav.pushNamed(
                                      AppRoutes.peerProfile,
                                      arguments: item.id,
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? const Color(0xFF1E293B)
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: isDark
                                            ? const Color(0xFF334155)
                                            : const Color(0xFFE2E8F0),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        AppAvatar(
                                          imageUrl: item.avatarUrl.isNotEmpty
                                              ? item.avatarUrl
                                              : null,
                                          name: item.name,
                                          size: 24,
                                          showOnlineBadge: false,
                                        ),
                                        const SizedBox(width: 6),
                                        ConstrainedBox(
                                          constraints: const BoxConstraints(
                                            maxWidth: 130,
                                          ),
                                          child: Text(
                                            item.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w500,
                                              color: isDark
                                                  ? AppColor.darkTextPrimary
                                                  : AppColor.lightTextPrimary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),

                  // Quick Action Buttons (P2P Meet, Schedule Meet, Business Deal, Testimonial)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: _QuickActionButton(
                          imageAsset: 'assets/icons-svg/p2p_meeting_2d.svg',
                          fallbackIcon: Icons.handshake_outlined,
                          label: 'P2P Meet',
                          color: const Color(0xFF3B82F6),
                          isDark: isDark,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            Navigator.pop(context);
                            final peer = PeerEntity(
                              id: widget.peerId,
                              displayName: effectiveName,
                              profilePhotoUrl: effectivePhoto,
                              companyName: effectiveCompany,
                              designation: effectiveDesignation,
                              city: effectiveLocation,
                              category: effectiveCategory,
                              isOnline: effectiveIsOnline,
                              isVerified: effectiveIsVerified,
                              isPro: effectiveIsPro,
                              lifeImpactedCount: effectiveImpact,
                            );
                            Navigator.pushNamed(
                              context,
                              AppRoutes.addP2pMeeting,
                              arguments: peer,
                            );
                          },
                        ),
                      ),
                      Expanded(
                        child: _QuickActionButton(
                          imageAsset: 'assets/icons-svg/events_2d.svg',
                          fallbackIcon: Icons.calendar_month_outlined,
                          label: 'Schedule Meet',
                          color: const Color(0xFF6366F1),
                          isDark: isDark,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            final navContext = Navigator.of(context).context;
                            Navigator.pop(context);
                            final peer = PeerEntity(
                              id: widget.peerId,
                              displayName: effectiveName,
                              profilePhotoUrl: effectivePhoto,
                              companyName: effectiveCompany,
                              designation: effectiveDesignation,
                              city: effectiveLocation,
                              category: effectiveCategory,
                              isOnline: effectiveIsOnline,
                              isVerified: effectiveIsVerified,
                              isPro: effectiveIsPro,
                              lifeImpactedCount: effectiveImpact,
                            );
                            ScheduleP2pMeetingSheet.show(
                              navContext,
                              initialPeer: peer,
                              onSuccess: () {
                                AppSnackBar.showSuccess(
                                  navContext,
                                  'Meeting invitation sent successfully',
                                );
                              },
                            );
                          },
                        ),
                      ),
                      Expanded(
                        child: _QuickActionButton(
                          imageAsset: 'assets/icons-svg/business_deal_2d.svg',
                          fallbackIcon: Icons.monetization_on_outlined,
                          label: 'Business Deal',
                          color: const Color(0xFF10B981),
                          isDark: isDark,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            Navigator.pop(context);
                            Navigator.pushNamed(
                              context,
                              AppRoutes.addBusinessDeal,
                              arguments: {
                                'peerId': widget.peerId,
                                'displayName': effectiveName,
                                'companyName': effectiveCompany,
                                'avatar_url': effectivePhoto,
                                'city': effectiveLocation,
                              },
                            );
                          },
                        ),
                      ),
                      Expanded(
                        child: _QuickActionButton(
                          imageAsset: 'assets/icons-svg/testimonial_2d.svg',
                          fallbackIcon: Icons.star_rate_rounded,
                          label: 'Testimonial',
                          color: const Color(0xFFEC4899),
                          isDark: isDark,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            Navigator.pop(context);
                            Navigator.pushNamed(
                              context,
                              AppRoutes.addTestimonial,
                              arguments: {
                                'peerId': widget.peerId,
                                'displayName': effectiveName,
                                'companyName': effectiveCompany,
                                'avatar_url': effectivePhoto,
                                'city': effectiveLocation,
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Complete Profile CTA Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: AppColor.brandGradient,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColor.primaryBlue.withValues(alpha: 0.35),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          Navigator.pop(context);
                          Navigator.pushNamed(
                            context,
                            AppRoutes.peerProfile,
                            arguments: widget.peerId,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'View Complete Profile',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatDivider(bool isDark) {
    return Container(
      width: 1,
      height: 28,
      color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final String imageAsset;
  final IconData fallbackIcon;
  final Color iconColor;
  final bool isDark;

  const _StatItem({
    required this.label,
    required this.value,
    required this.imageAsset,
    required this.fallbackIcon,
    required this.iconColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            imageAsset.toLowerCase().endsWith('.svg')
                ? SvgPicture.asset(
                    imageAsset,
                    width: 16,
                    height: 16,
                    fit: BoxFit.contain,
                  )
                : Image.asset(
                    imageAsset,
                    width: 16,
                    height: 16,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) =>
                        Icon(fallbackIcon, size: 13, color: iconColor),
                  ),
            const SizedBox(width: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isDark
                    ? AppColor.darkTextPrimary
                    : AppColor.lightTextPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
            color: isDark
                ? AppColor.darkTextSecondary
                : AppColor.lightTextSecondary,
          ),
        ),
      ],
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final String imageAsset;
  final IconData fallbackIcon;
  final String label;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.imageAsset,
    required this.fallbackIcon,
    required this.label,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDark
                    ? color.withValues(alpha: 0.16)
                    : color.withValues(alpha: 0.08),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark
                      ? color.withValues(alpha: 0.35)
                      : color.withValues(alpha: 0.22),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: isDark ? 0.2 : 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: imageAsset.toLowerCase().endsWith('.svg')
                  ? SvgPicture.asset(
                      imageAsset,
                      width: 28,
                      height: 28,
                      fit: BoxFit.contain,
                    )
                  : Image.asset(
                      imageAsset,
                      width: 28,
                      height: 28,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => Icon(
                        fallbackIcon,
                        size: 22,
                        color: isDark ? color.withValues(alpha: 0.9) : color,
                      ),
                    ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColor.darkTextSecondary
                    : AppColor.lightTextSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
