import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/events/peers_event_bus.dart';
import '../../../../../core/router/app_router.dart';
import '../../../../../core/theme/app_color.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../../peers/presentation/bloc/peers_bloc.dart';
import '../../../../peers/presentation/bloc/peers_event.dart';
import '../../../../peers/presentation/widgets/peer_card.dart';
import '../../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../domain/entities/circle_entity.dart';
import '../../../domain/entities/circle_leader_entity.dart';
import '../../../domain/usecases/get_circle_leaders_usecase.dart';
import '../../../domain/usecases/get_regional_leaders_usecase.dart';

class CircleDetailLeadership extends StatefulWidget {
  final CircleEntity circle;

  const CircleDetailLeadership({super.key, required this.circle});

  @override
  State<CircleDetailLeadership> createState() => _CircleDetailLeadershipState();
}

class _CircleDetailLeadershipState extends State<CircleDetailLeadership> {
  List<CircleLeaderEntity> _circleLeaders = [];
  List<CircleLeaderEntity> _regionalLeaders = [];
  StreamSubscription<PeerBusEvent>? _busSubscription;

  @override
  void initState() {
    super.initState();
    _circleLeaders = List.from(widget.circle.circleLeaders);
    _regionalLeaders = List.from(widget.circle.regionalLeaders);
    _fetchLeaders();
    _setupBusSubscription();
  }

  void _setupBusSubscription() {
    _busSubscription = PeersEventBus.instance.stream.listen((event) {
      if (!mounted) return;
      if (event is PeerConnectionRequestedEvent) {
        _updatePeerStatus(
          event.peerId,
          connectionStatus: 'pending',
          isRequested: true,
          isConnected: false,
        );
      } else if (event is PeerConnectionAcceptedEvent) {
        _updatePeerStatus(
          event.peerId,
          connectionStatus: 'connected',
          isRequested: false,
          isConnected: true,
        );
      } else if (event is PeerConnectionDeclinedEvent) {
        _updatePeerStatus(
          event.peerId,
          connectionStatus: 'none',
          isRequested: false,
          isConnected: false,
        );
      } else if (event is PeerConnectionCancelledEvent) {
        _updatePeerStatus(
          event.peerId,
          connectionStatus: 'none',
          isRequested: false,
          isConnected: false,
        );
      } else if (event is PeerFollowToggledEvent) {
        _updatePeerFollow(event.peerId, event.isFollowing);
      } else if (event is PeerBookmarkToggledEvent) {
        _updatePeerBookmark(event.peerId, event.isBookmarked);
      }
    });
  }

  void _updatePeerStatus(
    String peerId, {
    required String connectionStatus,
    required bool isRequested,
    required bool isConnected,
  }) {
    setState(() {
      _circleLeaders = _circleLeaders.map((l) {
        if (l.id == peerId || l.userId == peerId) {
          return l.copyWith(
            connectionStatus: connectionStatus,
            isRequested: isRequested,
            isConnected: isConnected,
          );
        }
        return l;
      }).toList();

      _regionalLeaders = _regionalLeaders.map((l) {
        if (l.id == peerId || l.userId == peerId) {
          return l.copyWith(
            connectionStatus: connectionStatus,
            isRequested: isRequested,
            isConnected: isConnected,
          );
        }
        return l;
      }).toList();
    });
  }

  void _updatePeerFollow(String peerId, bool isFollowing) {
    setState(() {
      _circleLeaders = _circleLeaders.map((l) {
        if (l.id == peerId || l.userId == peerId) {
          return l.copyWith(isFollowing: isFollowing);
        }
        return l;
      }).toList();

      _regionalLeaders = _regionalLeaders.map((l) {
        if (l.id == peerId || l.userId == peerId) {
          return l.copyWith(isFollowing: isFollowing);
        }
        return l;
      }).toList();
    });
  }

  void _updatePeerBookmark(String peerId, bool isBookmarked) {
    setState(() {
      _circleLeaders = _circleLeaders.map((l) {
        if (l.id == peerId || l.userId == peerId) {
          return l.copyWith(isBookmark: isBookmarked);
        }
        return l;
      }).toList();

      _regionalLeaders = _regionalLeaders.map((l) {
        if (l.id == peerId || l.userId == peerId) {
          return l.copyWith(isBookmark: isBookmarked);
        }
        return l;
      }).toList();
    });
  }

  @override
  void dispose() {
    _busSubscription?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant CircleDetailLeadership oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.circle.id != widget.circle.id) {
      _circleLeaders = List.from(widget.circle.circleLeaders);
      _regionalLeaders = List.from(widget.circle.regionalLeaders);
      _fetchLeaders();
    }
  }

  Future<void> _fetchLeaders() async {
    if (!mounted) return;
    try {
      final circleLeadersUseCase = context.read<GetCircleLeadersUseCase>();
      final regionalLeadersUseCase = context.read<GetRegionalLeadersUseCase>();

      final results = await Future.wait([
        circleLeadersUseCase(
          widget.circle.id,
        ).catchError((_) => <CircleLeaderEntity>[]),
        regionalLeadersUseCase(
          widget.circle.id,
        ).catchError((_) => <CircleLeaderEntity>[]),
      ]);

      if (!mounted) return;
      setState(() {
        if (results[0].isNotEmpty || _circleLeaders.isEmpty) {
          _circleLeaders = results[0];
        }
        if (results[1].isNotEmpty || _regionalLeaders.isEmpty) {
          _regionalLeaders = results[1];
        }
      });
    } catch (_) {
      // Keep existing circle leaders if fetch fails
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColor.darkSurface : Colors.white;
    final borderColor = isDark ? AppColor.darkBorder : const Color(0xFFE5E7EB);

    final profileState = context.watch<ProfileBloc>().state;
    final authState = context.watch<AuthBloc>().state;
    final profile = profileState.profile;
    final authUser = authState.user;
    final currentUserId = profile?.id ?? authUser?.id;

    final userIds = <String?>[
      profile?.id,
      profile?.userId,
      profile?.peerId,
      authUser?.id,
    ];

    final isLeader = widget.circle.isUserLeader(
      profile?.id ?? authUser?.id,
      userIds: userIds,
      memberships: profile?.circleMemberships,
    );

    final hasStructuredLeaders =
        _circleLeaders.isNotEmpty || _regionalLeaders.isNotEmpty;
    final fallbackLeaders = !hasStructuredLeaders
        ? widget.circle.leadership
        : const <CircleLeaderEntity>[];

    if (!hasStructuredLeaders && fallbackLeaders.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1st Separate Section: Circle Leaders
        if (_circleLeaders.isNotEmpty) ...[
          _buildSeparateSectionCard(
            context: context,
            title: 'Circle Leaders',
            count: _circleLeaders.length,
            icon: Icons.stars_rounded,
            accentColor: AppColor.primaryBlue,
            leaders: _circleLeaders,
            currentUserId: currentUserId,
            isLeader: isLeader,
            isRegional: false,
            isDark: isDark,
            cardBg: cardBg,
            borderColor: borderColor,
          ),
          if (_regionalLeaders.isNotEmpty) const SizedBox(height: 14),
        ],

        // 2nd Separate Section: Regional Leaders
        if (_regionalLeaders.isNotEmpty) ...[
          _buildSeparateSectionCard(
            context: context,
            title: 'Regional Leaders',
            count: _regionalLeaders.length,
            icon: Icons.public_rounded,
            accentColor: const Color(0xFFD97706),
            leaders: _regionalLeaders,
            currentUserId: currentUserId,
            isLeader: isLeader,
            isRegional: true,
            isDark: isDark,
            cardBg: cardBg,
            borderColor: borderColor,
          ),
        ],

        // 3rd: Fallback if only unstructured leaders exist
        if (!hasStructuredLeaders && fallbackLeaders.isNotEmpty) ...[
          _buildSeparateSectionCard(
            context: context,
            title: 'Circle Leaders',
            count: fallbackLeaders.length,
            icon: Icons.stars_rounded,
            accentColor: AppColor.primaryBlue,
            leaders: fallbackLeaders,
            currentUserId: currentUserId,
            isLeader: isLeader,
            isRegional: false,
            isDark: isDark,
            cardBg: cardBg,
            borderColor: borderColor,
          ),
        ],
      ],
    );
  }

  Widget _buildSeparateSectionCard({
    required BuildContext context,
    required String title,
    required int count,
    required IconData icon,
    required Color accentColor,
    required List<CircleLeaderEntity> leaders,
    required String? currentUserId,
    required bool isLeader,
    required bool isRegional,
    required bool isDark,
    required Color cardBg,
    required Color borderColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Header Row
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Icon(icon, size: 16, color: accentColor),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: AppTypography.titleSmall.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColor.darkTextPrimary
                          : AppColor.lightTextPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: accentColor,
                    ),
                  ),
                ),
                if (isLeader) ...[
                  const SizedBox(width: 8),
                  // InkWell(
                  //   onTap: () {
                  //     Navigator.pushNamed(
                  //       context,
                  //       AppRoutes.circleLeadershipChat,
                  //       arguments: {
                  //         'circle_id': widget.circle.id,
                  //         'circle_name': widget.circle.name,
                  //       },
                  //     );
                  //   },
                  //   borderRadius: BorderRadius.circular(8),
                  //   child: Container(
                  //     padding: const EdgeInsets.symmetric(
                  //       horizontal: 8,
                  //       vertical: 4,
                  //     ),
                  //     decoration: BoxDecoration(
                  //       color: accentColor.withValues(alpha: 0.1),
                  //       borderRadius: BorderRadius.circular(8),
                  //       border: Border.all(
                  //         color: accentColor.withValues(alpha: 0.25),
                  //         width: 0.8,
                  //       ),
                  //     ),
                  //     child: Row(
                  //       mainAxisSize: MainAxisSize.min,
                  //       children: [
                  //         Icon(
                  //           Icons.chat_bubble_outline_rounded,
                  //           size: 13,
                  //           color: accentColor,
                  //         ),
                  //         const SizedBox(width: 4),
                  //         Text(
                  //           'Chat',
                  //           style: TextStyle(
                  //             fontSize: 11,
                  //             fontWeight: FontWeight.w600,
                  //             color: accentColor,
                  //           ),
                  //         ),
                  //       ],
                  //     ),
                  //   ),
                  // ),
                ],
              ],
            ),
            const SizedBox(height: 12),

            // Vertical list of leader PeerCards with role above each
            ...leaders.map(
              (leader) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _buildLeaderPeerCard(
                  context: context,
                  leader: leader,
                  currentUserId: currentUserId,
                  isDark: isDark,
                  isRegional: isRegional,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaderPeerCard({
    required BuildContext context,
    required CircleLeaderEntity leader,
    required String? currentUserId,
    required bool isDark,
    required bool isRegional,
  }) {
    final peer = leader.toPeerEntity();
    final bool isCurrentUser =
        currentUserId != null &&
        (currentUserId == leader.userId || currentUserId == leader.id);

    final roleColor = isRegional
        ? const Color(0xFFD97706)
        : AppColor.primaryBlue;
    final roleBg = isRegional
        ? (isDark
              ? const Color(0xFFD97706).withValues(alpha: 0.14)
              : const Color(0xFFFFFBEB))
        : (isDark
              ? AppColor.primaryBlue.withValues(alpha: 0.14)
              : const Color(0xFFEFF6FF));
    final roleBorder = isRegional
        ? (isDark
              ? const Color(0xFFD97706).withValues(alpha: 0.3)
              : const Color(0xFFFDE68A))
        : (isDark
              ? AppColor.primaryBlue.withValues(alpha: 0.3)
              : const Color(0xFFDBEAFE));

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColor.darkSurfaceSubtle : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColor.darkBorder : const Color(0xFFE5E7EB),
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Role Name ABOVE the PeerCard
          Padding(
            padding: const EdgeInsets.only(
              left: 10,
              top: 8,
              right: 10,
              bottom: 2,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
              decoration: BoxDecoration(
                color: roleBg,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: roleBorder, width: 0.6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isRegional ? Icons.public_rounded : Icons.stars_rounded,
                    size: 11,
                    color: roleColor,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      leader.effectiveRole.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: roleColor,
                        letterSpacing: 0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. PeerCard (same exact PeerCard used across the app)
          PeerCard(
            key: ValueKey(
              '${isRegional ? 'regional' : 'circle'}_leader_${leader.id}_${leader.userId}',
            ),
            peer: peer,
            isCurrentUser: isCurrentUser,
            showBorder: false,
            margin: EdgeInsets.zero,
            onTap: () {
              if (isCurrentUser) {
                Navigator.pushNamed(context, AppRoutes.profile);
              } else {
                Navigator.pushNamed(
                  context,
                  AppRoutes.peerProfile,
                  arguments: leader.userId ?? leader.id,
                );
              }
            },
            onConnect: isCurrentUser
                ? null
                : () {
                    context.read<PeersBloc>().add(
                      PeerConnectRequested(peer.id),
                    );
                  },
            onFollow: isCurrentUser
                ? null
                : () {
                    context.read<PeersBloc>().add(
                      PeerFollowToggled(
                        peerId: peer.id,
                        isCurrentlyFollowing: peer.isFollowing,
                      ),
                    );
                  },
            onScheduleP2P: null,
            onMessage: isCurrentUser ? () {} : null,
            onBookmark: isCurrentUser
                ? () {}
                : () {
                    context.read<PeersBloc>().add(
                      PeerBookmarkToggled(
                        peerId: peer.id,
                        isCurrentlyBookmarked: peer.isBookmarked,
                      ),
                    );
                  },
          ),
        ],
      ),
    );
  }
}
