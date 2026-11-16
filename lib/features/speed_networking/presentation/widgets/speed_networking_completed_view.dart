import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../app/app_config.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/responsive_container.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../features/p2p_meetings/presentation/widgets/scheduled/schedule_p2p_meeting_sheet.dart';
import '../../../../features/peers/domain/entities/peer_entity.dart';
import '../../../../features/peers/presentation/bloc/peers_bloc.dart';
import '../../../../features/peers/presentation/bloc/peers_event.dart';
import '../../domain/entities/peer_profile_entity.dart';

class SpeedNetworkingCompletedView extends StatefulWidget {
  final String message;
  final int roundsCompleted;
  final List<PeerProfileEntity> interactedPeers;
  final VoidCallback onExit;

  const SpeedNetworkingCompletedView({
    super.key,
    required this.message,
    required this.roundsCompleted,
    this.interactedPeers = const [],
    required this.onExit,
  });

  @override
  State<SpeedNetworkingCompletedView> createState() =>
      _SpeedNetworkingCompletedViewState();
}

class _SpeedNetworkingCompletedViewState
    extends State<SpeedNetworkingCompletedView>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _rotateController;
  late final AnimationController _breathController;

  final Set<String> _requestedPeerIds = {};
  final Set<String> _followingPeerIds = {};
  final Set<String> _bookmarkedPeerIds = {};
  final Map<String, int> _fetchedPeerImpactScores = {};

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();

    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();

    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _loadMissingPeerImpactScores();
  }

  @override
  void didUpdateWidget(covariant SpeedNetworkingCompletedView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.interactedPeers != widget.interactedPeers) {
      _loadMissingPeerImpactScores();
    }
  }

  Future<void> _loadMissingPeerImpactScores() async {
    for (final peer in widget.interactedPeers) {
      if (peer.id.isEmpty || peer.id.startsWith('demo_')) continue;
      if (peer.impactScore > 0) {
        _fetchedPeerImpactScores[peer.id] = peer.impactScore;
        continue;
      }
      if (_fetchedPeerImpactScores.containsKey(peer.id)) continue;

      try {
        final profile = await AppDependencies.instance.getMemberProfileUseCase(
          peer.id,
        );
        if (!mounted) return;
        setState(() {
          _fetchedPeerImpactScores[peer.id] = profile.lifeImpactedCount;
        });
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotateController.dispose();
    _breathController.dispose();
    super.dispose();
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

    final logoPath = AppConfig.isInitialized
        ? AppConfig.current.logoPath
        : 'assets/logo/peers_global_logo.png';

    final meetsCount = widget.interactedPeers.length;
    final totalCoins = meetsCount * 3000;
    final totalImpact = meetsCount * 5;
    final formattedCoins = totalCoins.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: isDark ? AppColor.darkBgGradient : AppColor.lightBgGradient,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: ResponsiveContainer(
            maxWidth: 520,
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 12),

                // Peers Global Branded Header Tag
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColor.darkSurface : AppColor.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark
                          ? AppColor.darkBorder
                          : AppColor.lightBorder,
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.2 : 0.04,
                        ),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Pulsing Success Indicator
                      AnimatedBuilder(
                        animation: _breathController,
                        builder: (context, _) {
                          return Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AppColor.brandGradient,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColor.primaryPink.withValues(
                                    alpha:
                                        0.35 + (_breathController.value * 0.4),
                                  ),
                                  blurRadius: 6 + (_breathController.value * 4),
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.check_rounded,
                                size: 10,
                                color: Colors.white,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      ShaderMask(
                        shaderCallback: (bounds) =>
                            AppColor.brandGradient.createShader(bounds),
                        child: const Text(
                          'PEERS GLOBAL • SESSION COMPLETED',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColor.white,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 38),

                // Animated Celebratory Badge Section
                SizedBox(
                  width: 220,
                  height: 220,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer Pulsing Ripple Waves
                      ...List.generate(3, (index) {
                        return AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, _) {
                            final waveOffset = index * 0.333;
                            final progress =
                                (_pulseController.value + waveOffset) % 1.0;
                            final size = 90.0 + (progress * 125.0);
                            final opacity =
                                (1.0 - progress).clamp(0.0, 1.0) * 0.45;

                            return Container(
                              width: size,
                              height: size,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color:
                                      (index % 2 == 0
                                              ? AppColor.primaryPink
                                              : AppColor.primaryBlue)
                                          .withValues(alpha: opacity),
                                  width: 1.5,
                                ),
                                gradient: RadialGradient(
                                  colors: [
                                    (index % 2 == 0
                                            ? AppColor.primaryPink
                                            : AppColor.primaryBlue)
                                        .withValues(alpha: opacity * 0.3),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      }),

                      // Rotating Gradient Ring
                      AnimatedBuilder(
                        animation: _rotateController,
                        builder: (context, _) {
                          return Transform.rotate(
                            angle: _rotateController.value * 2 * math.pi,
                            child: Container(
                              width: 106,
                              height: 106,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: SweepGradient(
                                  colors: [
                                    AppColor.primaryPink,
                                    AppColor.primaryBlue,
                                    AppColor.primaryPink.withValues(alpha: 0.1),
                                    Colors.transparent,
                                    AppColor.primaryPink,
                                  ],
                                  stops: const [0.0, 0.4, 0.7, 0.85, 1.0],
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      // Central White Badge with Peers Global Logo & Breathing Scale
                      AnimatedBuilder(
                        animation: _breathController,
                        builder: (context, _) {
                          final scale = 0.97 + (_breathController.value * 0.06);
                          return Transform.scale(
                            scale: scale,
                            child: SizedBox(
                              width: 96,
                              height: 96,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    width: 92,
                                    height: 92,
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColor.white,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColor.primaryPink
                                              .withValues(
                                                alpha:
                                                    0.35 +
                                                    (_breathController.value *
                                                        0.2),
                                              ),
                                          blurRadius:
                                              20 +
                                              (_breathController.value * 10),
                                          spreadRadius: 2,
                                          offset: const Offset(0, 4),
                                        ),
                                        BoxShadow(
                                          color: AppColor.primaryBlue
                                              .withValues(alpha: 0.25),
                                          blurRadius: 15,
                                          spreadRadius: -2,
                                        ),
                                      ],
                                    ),
                                    child: Image.asset(
                                      logoPath,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  // Success Check Badge Overlay
                                  Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: AppColor.brandGradient,
                                        border: Border.all(
                                          color: AppColor.white,
                                          width: 2.5,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColor.primaryPink
                                                .withValues(alpha: 0.4),
                                            blurRadius: 6,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: const Center(
                                        child: Icon(
                                          Icons.check_rounded,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // Title
                Text(
                  'Session Completed!',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: textPrimary,
                    letterSpacing: -0.3,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 10),

                // Dynamic Status Message from backend
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    widget.message.isNotEmpty
                        ? widget.message
                        : 'All speed collaboration rounds have concluded. Great conversations and connections made!',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: textSecondary,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                const SizedBox(height: 20),

                // Connections Counter Pill
                if (widget.roundsCompleted > 0) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? AppColor.darkSurface : AppColor.white,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: isDark
                            ? AppColor.darkBorder
                            : AppColor.lightBorder,
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark ? 0.2 : 0.04,
                          ),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.handshake_rounded,
                          color: AppColor.primaryPink,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${widget.roundsCompleted} ${widget.roundsCompleted == 1 ? "peer connection" : "peer connections"} made',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ] else
                  const SizedBox(height: 10),

                // Rewards Banner (Multiplied by meets: 3,000 Coins & 5 Life Impact per meet)
                Container(
                  margin: const EdgeInsets.only(bottom: 24),
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColor.darkSurface : AppColor.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? AppColor.darkBorder
                          : AppColor.lightBorder,
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.2 : 0.04,
                        ),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildRewardPill(
                          icon: Icons.monetization_on_rounded,
                          imageAsset: 'assets/images/coin.png',
                          label: '+$formattedCoins Coins',
                          accentColor: const Color(0xFFF59E0B),
                          textColor: textPrimary,
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _buildRewardPill(
                          icon: Icons.public_rounded,
                          imageAsset: 'assets/images/life_impact_3d.png',
                          label: '+$totalImpact Lives Impacted',
                          accentColor: const Color(0xFF0284C7),
                          textColor: textPrimary,
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _buildRewardPill(
                          icon: Icons.history_edu_rounded,
                          label: meetsCount > 1
                              ? '$meetsCount P2P Recorded'
                              : 'P2P Recorded',
                          accentColor: const Color(0xFF10B981),
                          textColor: textPrimary,
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),
                ),

                // Interacted Peers Section
                if (widget.interactedPeers.isNotEmpty) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Row(
                      children: [
                        Container(
                          width: 4,
                          height: 16,
                          decoration: BoxDecoration(
                            gradient: AppColor.brandGradient,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Peers You Met (${widget.interactedPeers.length})',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: widget.interactedPeers.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final peer = widget.interactedPeers[index];
                      return _buildPeerCard(
                        context,
                        peer,
                        index + 1,
                        isDark,
                        textPrimary,
                        textSecondary,
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                ],

                // Next Steps Tip Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark ? AppColor.darkSurface : AppColor.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark
                          ? AppColor.darkBorder
                          : AppColor.lightBorder,
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.15 : 0.03,
                        ),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColor.primaryPink.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.rocket_launch_rounded,
                          color: AppColor.primaryPink,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Next Steps with Your Peers',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Keep the momentum going! Head to P2P Meetings to schedule a dedicated 1-to-1 follow-up with your new peers.',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: textSecondary,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // View All in P2P History Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pushNamed(AppRoutes.p2pMeetings);
                    },
                    icon: const Icon(Icons.history_edu_rounded, size: 20),
                    label: const Text(
                      'View All in P2P History',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark
                          ? AppColor.primaryBlue.withValues(alpha: 0.16)
                          : AppColor.primaryBlue.withValues(alpha: 0.08),
                      foregroundColor: AppColor.primaryBlue,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: AppColor.primaryBlue.withValues(
                            alpha: isDark ? 0.35 : 0.25,
                          ),
                          width: 1.2,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // Exit to Home Button (Branded Gradient Primary Action)
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: widget.onExit,
                    borderRadius: BorderRadius.circular(28),
                    child: Container(
                      width: 230,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: AppColor.brandGradient,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: AppColor.primaryPink.withValues(alpha: 0.35),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.home_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'Exit to Home',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPeerCard(
    BuildContext context,
    PeerProfileEntity peer,
    int index,
    bool isDark,
    Color textPrimary,
    Color textSecondary,
  ) {
    final hasDesignationOrCompany =
        peer.designation.trim().isNotEmpty || peer.company.trim().isNotEmpty;
    final hasCity = peer.city.trim().isNotEmpty;
    final categoryText = peer.industry.isNotEmpty
        ? peer.industry
        : (peer.skills.isNotEmpty ? peer.skills.first : '');
    final hasCategory = categoryText.trim().isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: () => _openPeerProfile(context, peer),
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppAvatar(
                      imageUrl: peer.avatarUrl,
                      name: peer.name,
                      size: 38,
                      showOnlineBadge: true,
                      isOnline: true,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Row 1: Name UPPERCASE + Verified + PRO Badge
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  peer.name.isNotEmpty
                                      ? peer.name.toUpperCase()
                                      : 'PEER PARTICIPANT',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                    color: textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 3),
                              const Icon(
                                Icons.verified_rounded,
                                size: 13,
                                color: AppColor.primaryBlue,
                              ),
                              const SizedBox(width: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  gradient: AppColor.brandGradient,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'PRO',
                                  style: TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // Row 2: City (after peer name)
                          if (hasCity) ...[
                            const SizedBox(height: 1.5),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_rounded,
                                  size: 10,
                                  color: textSecondary,
                                ),
                                const SizedBox(width: 2.5),
                                Expanded(
                                  child: Text(
                                    peer.city.trim(),
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: textSecondary,
                                      height: 1.2,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],

                          // Row 3: Designation · Company
                          if (hasDesignationOrCompany) ...[
                            const SizedBox(height: 1.5),
                            Row(
                              children: [
                                Icon(
                                  Icons.business_center_rounded,
                                  size: 10,
                                  color: textSecondary,
                                ),
                                const SizedBox(width: 2.5),
                                Expanded(
                                  child: Text(
                                    [
                                      if (peer.designation.trim().isNotEmpty)
                                        peer.designation.trim(),
                                      if (peer.company.trim().isNotEmpty)
                                        peer.company.trim(),
                                    ].join(' · '),
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: textSecondary,
                                      height: 1.2,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],

                          // Row 4: Category / Industry (Gradient Colored Text, No Background)
                          if (hasCategory) ...[
                            const SizedBox(height: 2.5),
                            ShaderMask(
                              blendMode: BlendMode.srcIn,
                              shaderCallback: (bounds) =>
                                  AppColor.brandGradient.createShader(
                                    Rect.fromLTWH(
                                      0,
                                      0,
                                      bounds.width,
                                      bounds.height,
                                    ),
                                  ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.sell_outlined,
                                    size: 9.0,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 3.0),
                                  Flexible(
                                    child: Text(
                                      categoryText.trim(),
                                      style: const TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                        letterSpacing: 0.1,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Top-right Impact Badge
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColor.darkSurfaceSubtle
                            : AppColor.lightSurfaceMuted,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isDark
                              ? AppColor.darkBorder
                              : AppColor.lightBorder.withValues(alpha: 0.8),
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.person_rounded,
                            size: 13,
                            color: AppColor.primaryBlue,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${peer.impactScore > 0 ? peer.impactScore : (_fetchedPeerImpactScores[peer.id] ?? 0)}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColor.primaryBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // 1-on-1 Generated P2P Creative Poster (Commented out for this screen)
                /*
                if (peer.creativeUrl != null && peer.creativeUrl!.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Stack(
                      children: [
                        AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Image.network(
                            peer.creativeUrl!,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            loadingBuilder: (_, child, progress) => progress == null
                                ? child
                                : Container(
                                    color: isDark
                                        ? AppColor.darkSurfaceSubtle
                                        : AppColor.lightSurfaceSubtle,
                                    child: const Center(
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    ),
                                  ),
                            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                          ),
                        ),
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: InkWell(
                            onTap: () => _showCreativeDialog(context, peer.creativeUrl!),
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.fullscreen_rounded,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'View Creative',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                */
                const SizedBox(height: 8),

                // Actions Row: CONNECT, FOLLOW, MESSAGE, BOOKMARK
                _buildCardActions(
                  context,
                  peer,
                  isDark,
                  textPrimary,
                  textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCardActions(
    BuildContext context,
    PeerProfileEntity peer,
    bool isDark,
    Color textPrimary,
    Color textSecondary,
  ) {
    final statusLower = peer.connectionStatus.toLowerCase();
    final isConnected =
        statusLower == 'connected' ||
        statusLower == 'approved' ||
        statusLower == 'accepted';
    final isPending =
        statusLower == 'pending' ||
        statusLower == 'pending_sent' ||
        statusLower == 'requested' ||
        _requestedPeerIds.contains(peer.id);
    final isFollowing = _followingPeerIds.contains(peer.id);
    final isBookmarked = _bookmarkedPeerIds.contains(peer.id);
    final hasScheduleP2P = isConnected;

    return Row(
      children: [
        // 1. CONNECT / SCHEDULE P2P (Gradient Border and Text)
        Expanded(
          child: Container(
            height: 25,
            decoration: BoxDecoration(
              gradient: (!isPending) ? AppColor.brandGradient : null,
              color: isPending
                  ? (isDark
                        ? AppColor.darkSurfaceSubtle
                        : AppColor.lightSurfaceSubtle)
                  : null,
              borderRadius: BorderRadius.circular(6),
              border: isPending
                  ? Border.all(
                      color: isDark
                          ? AppColor.darkBorder
                          : AppColor.lightBorder,
                    )
                  : null,
            ),
            padding: (!isPending) ? const EdgeInsets.all(1.0) : EdgeInsets.zero,
            child: Container(
              decoration: BoxDecoration(
                color: isPending
                    ? Colors.transparent
                    : (isDark ? AppColor.darkSurface : Colors.white),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () =>
                      _handleConnect(context, peer, hasScheduleP2P, isPending),
                  borderRadius: BorderRadius.circular(5),
                  child: Center(
                    child: isPending
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  'REQUESTED',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 0.1,
                                    color: textSecondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          )
                        : ShaderMask(
                            blendMode: BlendMode.srcIn,
                            shaderCallback: (bounds) =>
                                AppColor.brandGradient.createShader(
                                  Rect.fromLTWH(
                                    0,
                                    0,
                                    bounds.width,
                                    bounds.height,
                                  ),
                                ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (hasScheduleP2P) ...[
                                  const Icon(
                                    Icons.calendar_month_rounded,
                                    color: Colors.white,
                                    size: 11,
                                  ),
                                  const SizedBox(width: 2.5),
                                  const Flexible(
                                    child: Text(
                                      'SCHEDULE',
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.1,
                                        color: Colors.white,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ] else ...[
                                  const Icon(
                                    Icons.person_add_outlined,
                                    color: Colors.white,
                                    size: 11,
                                  ),
                                  const SizedBox(width: 2.5),
                                  const Flexible(
                                    child: Text(
                                      'CONNECT',
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.1,
                                        color: Colors.white,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),

        // 2. Middle Button: FOLLOW / FOLLOWING (Primary Color Border & Text)
        Expanded(
          child: Container(
            height: 25,
            decoration: BoxDecoration(
              color: isFollowing
                  ? (isDark
                        ? AppColor.primaryBlue.withValues(alpha: 0.15)
                        : const Color(0xFFEFF4FF))
                  : (isDark ? AppColor.darkSurface : Colors.white),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColor.primaryBlue, width: 1.0),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _handleFollow(context, peer),
                borderRadius: BorderRadius.circular(6),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isFollowing
                            ? Icons.check_rounded
                            : Icons.person_add_alt_1_outlined,
                        size: 11,
                        color: AppColor.primaryBlue,
                      ),
                      const SizedBox(width: 2.5),
                      Flexible(
                        child: Text(
                          isFollowing ? 'FOLLOWING' : 'FOLLOW',
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.1,
                            color: AppColor.primaryBlue,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),

        // 3. Right Button: MESSAGE
        Expanded(
          child: Container(
            height: 25,
            decoration: BoxDecoration(
              color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  if (peer.id.isNotEmpty && !peer.id.startsWith('demo_')) {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.directChat,
                      arguments: {
                        'peer_id': peer.id,
                        'peer_name': peer.name,
                        'peer_avatar': peer.avatarUrl,
                      },
                    );
                  } else {
                    AppSnackBar.showInfo(
                      context,
                      'In a live session, this opens a direct chat with ${peer.name}.',
                    );
                  }
                },
                borderRadius: BorderRadius.circular(6),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 11,
                        color: textPrimary,
                      ),
                      const SizedBox(width: 2.5),
                      Flexible(
                        child: Text(
                          'MESSAGE',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.1,
                            color: textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),

        // 4. Bookmark Button
        Container(
          width: 28,
          height: 25,
          decoration: BoxDecoration(
            color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _handleBookmark(context, peer),
              borderRadius: BorderRadius.circular(6),
              child: Icon(
                isBookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                size: 14,
                color: isBookmarked ? AppColor.primaryBlue : textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _handleConnect(
    BuildContext context,
    PeerProfileEntity peer,
    bool hasScheduleP2P,
    bool isPending,
  ) {
    if (hasScheduleP2P) {
      // If connected, SCHEDULE 1-on-1 P2P Meeting!
      final peerEntity = PeerEntity(
        id: peer.id,
        displayName: peer.name,
        profilePhotoUrl: peer.avatarUrl,
        designation: peer.designation,
        companyName: peer.company,
        city: peer.city,
        category: peer.industry,
        connectionStatus: 'connected',
      );
      ScheduleP2pMeetingSheet.show(
        context,
        initialPeer: peerEntity,
        onSuccess: () {
          AppSnackBar.showSuccess(
            context,
            'Meeting invitation sent successfully to ${peer.name}',
          );
        },
      );
      return;
    }

    if (isPending) return;

    setState(() {
      _requestedPeerIds.add(peer.id);
    });

    if (peer.id.isNotEmpty && !peer.id.startsWith('demo_')) {
      try {
        context.read<PeersBloc>().add(PeerConnectRequested(peer.id));
      } catch (_) {}
    }

    AppSnackBar.showSuccess(context, 'Connection request sent to ${peer.name}');
  }

  void _handleFollow(BuildContext context, PeerProfileEntity peer) {
    final isFollowing = _followingPeerIds.contains(peer.id);
    setState(() {
      if (isFollowing) {
        _followingPeerIds.remove(peer.id);
      } else {
        _followingPeerIds.add(peer.id);
      }
    });

    if (peer.id.isNotEmpty && !peer.id.startsWith('demo_')) {
      try {
        context.read<PeersBloc>().add(
          PeerFollowToggled(peerId: peer.id, isCurrentlyFollowing: isFollowing),
        );
      } catch (_) {}
    }

    if (!isFollowing) {
      AppSnackBar.showSuccess(context, 'You are now following ${peer.name}');
    } else {
      AppSnackBar.showInfo(context, 'Unfollowed ${peer.name}');
    }
  }

  void _handleBookmark(BuildContext context, PeerProfileEntity peer) {
    final isBookmarked = _bookmarkedPeerIds.contains(peer.id);
    setState(() {
      if (isBookmarked) {
        _bookmarkedPeerIds.remove(peer.id);
      } else {
        _bookmarkedPeerIds.add(peer.id);
      }
    });

    if (peer.id.isNotEmpty && !peer.id.startsWith('demo_')) {
      try {
        context.read<PeersBloc>().add(
          PeerBookmarkToggled(
            peerId: peer.id,
            isCurrentlyBookmarked: isBookmarked,
          ),
        );
      } catch (_) {}
    }

    if (!isBookmarked) {
      AppSnackBar.showSuccess(context, '${peer.name} saved to bookmarks');
    } else {
      AppSnackBar.showInfo(context, 'Removed ${peer.name} from bookmarks');
    }
  }

  void _openPeerProfile(BuildContext context, PeerProfileEntity peer) {
    if (peer.id.isNotEmpty && !peer.id.startsWith('demo_')) {
      Navigator.pushNamed(context, AppRoutes.peerProfile, arguments: peer.id);
    } else {
      AppSnackBar.showInfo(
        context,
        'This is a demo preview card. In a live session, this opens the peer\'s full profile.',
      );
    }
  }

  Widget _buildRewardPill({
    required IconData icon,
    String? imageAsset,
    required String label,
    required Color accentColor,
    required Color textColor,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: isDark ? 0.12 : 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: accentColor.withValues(alpha: isDark ? 0.28 : 0.20),
          width: 0.8,
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (imageAsset != null)
              Image.asset(
                imageAsset,
                width: 15,
                height: 15,
                fit: BoxFit.contain,
              )
            else
              Icon(icon, color: accentColor, size: 14),
            const SizedBox(width: 4),
            Text(
              label,
              maxLines: 1,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w600,
                fontSize: 11.5,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /*
  void _showCreativeDialog(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                imageUrl,
                fit: BoxFit.contain,
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black.withValues(alpha: 0.6),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
  */
}
