import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_gradient_text.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../events/domain/entities/event_entity.dart';
import '../../../peers/presentation/bloc/peers_bloc.dart';
import '../../../peers/presentation/bloc/peers_event.dart';
import '../../../peers/presentation/widgets/peer_card.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../domain/entities/network_member_entity.dart';

class NetworkMemberTile extends StatelessWidget {
  final NetworkMemberEntity member;
  const NetworkMemberTile({super.key, required this.member});

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  String _formatDate(String rawDate, {bool isEvent = false}) {
    if (rawDate.isEmpty) return '';
    try {
      final dt = DateTime.parse(rawDate).toLocal();
      final day = dt.day.toString().padLeft(2, '0');
      final month = _months[dt.month - 1];
      final year = dt.year;
      final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
      final minute = dt.minute.toString().padLeft(2, '0');
      final ampm = dt.hour >= 12 ? 'PM' : 'AM';
      if (isEvent) {
        return '$day $month $year, $hour:$minute $ampm';
      }
      return '$day $month $year';
    } catch (_) {
      return rawDate;
    }
  }

  void _openChat(BuildContext context) {
    if (member.id.isEmpty) return;
    Navigator.pushNamed(
      context,
      AppRoutes.directChat,
      arguments: {
        'peer_id': member.id,
        'peer_name': member.name,
        'peer_avatar': member.avatarUrl,
      },
    );
  }

  void _openScheduleP2P(BuildContext context) {
    if (member.id.isEmpty) return;
    Navigator.pushNamed(
      context,
      AppRoutes.addP2pMeeting,
      arguments: {
        'peerId': member.id,
        'peerName': member.name,
        'peerAvatar': member.avatarUrl,
      },
    );
  }

  void _openProfile(BuildContext context, bool isCurrentUser) {
    if (member.id.isEmpty) return;
    Navigator.pushNamed(
      context,
      isCurrentUser ? AppRoutes.profile : AppRoutes.peerProfile,
      arguments: member.id,
    );
  }

  void _openEvent(BuildContext context) {
    final eventId = member.eventId;
    if (eventId == null || eventId.isEmpty) return;
    Navigator.pushNamed(
      context,
      AppRoutes.eventDetail,
      arguments: EventEntity(
        eventId: eventId,
        occurrenceId: '',
        title: member.eventTitle ?? 'Event',
        description: '',
        eventType: '',
        eventCategory: '',
        mode: member.eventMode ?? '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentUserId = context.watch<ProfileBloc>().state.profile?.id ??
        context.watch<AuthBloc>().state.user?.id;
    final isCurrentUser = currentUserId != null && currentUserId == member.id;
    final isEventVisitor = member.referralType == 'event_visitor' ||
        member.referralType == 'visitor' ||
        member.referralType == 'app_user_visitor';

    if (isEventVisitor) {
      return _buildEventVisitorCard(context, isDark, isCurrentUser);
    }

    return _buildJoinedPeerCard(context, isDark, isCurrentUser);
  }

  Widget _buildJoinedPeerCard(
    BuildContext context,
    bool isDark,
    bool isCurrentUser,
  ) {
    final peerEntity = member.toPeerEntity();
    final joinDateText = _formatDate(member.joinedDate);
    final hasReferralMeta = joinDateText.isNotEmpty ||
        member.referralType.isNotEmpty ||
        member.referralTitle.isNotEmpty ||
        member.coinsEarned > 0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasReferralMeta)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColor.primaryBlue.withValues(alpha: 0.06),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(11)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        size: 13,
                        color: AppColor.primaryBlue,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        joinDateText.isNotEmpty
                            ? 'Joined $joinDateText'
                            : (member.referralTitle.isNotEmpty
                                ? member.referralTitle
                                : 'JOINED PEER'),
                        style: AppTypography.labelSmall.copyWith(
                          fontWeight: FontWeight.w500,
                          fontSize: 11,
                          color: isDark
                              ? AppColor.darkTextPrimary
                              : AppColor.lightTextPrimary,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: member.coinsEarned > 0
                          ? const Color(0xFFF59E0B).withValues(alpha: 0.14)
                          : AppColor.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (member.coinsEarned > 0) ...[
                          Image.asset(
                            'assets/images/coin.png',
                            width: 11,
                            height: 11,
                          ),
                          const SizedBox(width: 3),
                        ],
                        Text(
                          member.coinsEarned > 0
                              ? '+${member.coinsEarned} Coins'
                              : member.status.toUpperCase(),
                          style: AppTypography.labelSmall.copyWith(
                            color: member.coinsEarned > 0
                                ? const Color(0xFFD97706)
                                : AppColor.success,
                            fontWeight: FontWeight.w600,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          PeerCard(
            key: ValueKey(
              '${member.id}_${member.isFollowing}_${member.isBookmarked}_${member.connectionStatus}',
            ),
            peer: peerEntity,
            isCurrentUser: isCurrentUser,
            margin: EdgeInsets.zero,
            showBorder: false,
            onConnect: isCurrentUser
                ? null
                : () {
                    context
                        .read<PeersBloc>()
                        .add(PeerConnectRequested(member.id));
                  },
            onFollow: isCurrentUser
                ? null
                : () => context.read<PeersBloc>().add(
                      PeerFollowToggled(
                        peerId: member.id,
                        isCurrentlyFollowing: member.isFollowing,
                      ),
                    ),
            onScheduleP2P: isCurrentUser ? null : () => _openScheduleP2P(context),
            onMessage: isCurrentUser ? null : () => _openChat(context),
            onTap: () => _openProfile(context, isCurrentUser),
            onBookmark: isCurrentUser
                ? () {}
                : () => context.read<PeersBloc>().add(
                      PeerBookmarkToggled(
                        peerId: member.id,
                        isCurrentlyBookmarked: member.isBookmarked,
                      ),
                    ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventVisitorCard(
    BuildContext context,
    bool isDark,
    bool isCurrentUser,
  ) {
    final subLine = [
      if (member.designation.isNotEmpty) member.designation,
      if (member.businessName.isNotEmpty) member.businessName,
    ].join(' · ');

    final regDateText = _formatDate(member.joinedDate, isEvent: true);
    final eventTitleText = member.eventTitle ?? member.referralTitle;
    final phone = member.phone?.trim() ?? '';
    final email = member.email?.trim() ?? '';
    final hasPhone = phone.isNotEmpty;
    final hasEmail = email.isNotEmpty;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4.5),
      decoration: BoxDecoration(
        color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Top Header Banner: Registered date & Coins/Status ──
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColor.primaryBlue.withValues(alpha: 0.06),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(11)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.confirmation_number_outlined,
                      size: 13,
                      color: AppColor.primaryBlue,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      regDateText.isNotEmpty
                          ? 'Registered: $regDateText'
                          : 'EVENT VISITOR',
                      style: AppTypography.labelSmall.copyWith(
                        fontWeight: FontWeight.w500,
                        fontSize: 11,
                        color: isDark
                            ? AppColor.darkTextPrimary
                            : AppColor.lightTextPrimary,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColor.success.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    (member.checkinStatus?.isNotEmpty == true
                            ? member.checkinStatus!
                            : member.status)
                        .toUpperCase(),
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColor.success,
                      fontWeight: FontWeight.w600,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Left Section & Peer Info ──
                InkWell(
                  onTap: () => _openProfile(context, isCurrentUser),
                  borderRadius: BorderRadius.circular(8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppAvatar(
                        imageUrl: member.avatarUrl,
                        name: member.name,
                        size: 42,
                        showOnlineBadge: true,
                        isOnline: false,
                        isPro: member.isPro,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    member.name.toUpperCase(),
                                    style: AppTypography.titleMedium.copyWith(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                      letterSpacing: 0.3,
                                      color: isDark
                                          ? AppColor.darkTextPrimary
                                          : AppColor.lightTextPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (member.isPro) ...[
                                  const SizedBox(width: 5),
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
                                        fontWeight: FontWeight.w600,
                                        color: AppColor.white,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            if (member.city.isNotEmpty) ...[
                              const SizedBox(height: 1),
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on_outlined,
                                    size: 11,
                                    color: isDark
                                        ? AppColor.darkTextSecondary
                                        : AppColor.lightTextTertiary,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    member.city,
                                    style: AppTypography.labelSmall.copyWith(
                                      fontSize: 10.5,
                                      color: isDark
                                          ? AppColor.darkTextSecondary
                                          : AppColor.lightTextTertiary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            if (subLine.isNotEmpty) ...[
                              const SizedBox(height: 1),
                              Text(
                                subLine,
                                style: AppTypography.bodySmall.copyWith(
                                  fontSize: 11,
                                  color: isDark
                                      ? AppColor.darkTextSecondary
                                      : AppColor.lightTextSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                            if (member.category.isNotEmpty) ...[
                              const SizedBox(height: 1),
                              AppGradientText(
                                member.category,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // ── Event Information Box ──
                InkWell(
                  onTap: () => _openEvent(context),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColor.darkSurfaceSubtle
                          : AppColor.lightSurfaceSubtle,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: (isDark
                                ? AppColor.darkBorder
                                : AppColor.lightBorder)
                            .withValues(alpha: 0.8),
                        width: 0.8,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2.5,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    AppColor.primaryBlue.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                member.circleName?.isNotEmpty == true
                                    ? member.circleName!
                                    : (member.eventMode?.toUpperCase() ??
                                        'EVENT REGISTRATION'),
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColor.primaryBlue,
                                ),
                              ),
                            ),
                            if (member.eventId != null &&
                                member.eventId!.isNotEmpty) ...[
                              Row(
                                children: const [
                                  Text(
                                    'View Event',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColor.primaryBlue,
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 10,
                                    color: AppColor.primaryBlue,
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          eventTitleText.isNotEmpty
                              ? eventTitleText
                              : 'Registered for Event',
                          style: AppTypography.titleSmall.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                            color: isDark
                                ? AppColor.darkTextPrimary
                                : AppColor.lightTextPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (hasPhone || hasEmail) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 12,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (hasPhone) ...[
                                InkWell(
                                  onTap: () async {
                                    final uri = Uri.parse('tel:$phone');
                                    if (await canLaunchUrl(uri)) launchUrl(uri);
                                  },
                                  borderRadius: BorderRadius.circular(4),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 2,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.phone_outlined,
                                          size: 12,
                                          color: AppColor.primaryBlue,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          phone,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColor.primaryBlue,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                              if (hasEmail) ...[
                                InkWell(
                                  onTap: () async {
                                    final uri = Uri.parse('mailto:$email');
                                    if (await canLaunchUrl(uri)) launchUrl(uri);
                                  },
                                  borderRadius: BorderRadius.circular(4),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 2,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.email_outlined,
                                          size: 12,
                                          color: isDark
                                              ? AppColor.darkTextSecondary
                                              : AppColor.lightTextSecondary,
                                        ),
                                        const SizedBox(width: 4),
                                        ConstrainedBox(
                                          constraints: const BoxConstraints(
                                            maxWidth: 160,
                                          ),
                                          child: Text(
                                            email,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: isDark
                                                  ? AppColor.darkTextSecondary
                                                  : AppColor.lightTextSecondary,
                                              fontWeight: FontWeight.w400,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // ── Real-time Quick Actions Row ──
                Row(
                  children: [
                    if (hasPhone) ...[
                      // Call Button
                      _buildActionButton(
                        context,
                        icon: Icons.phone_rounded,
                        label: 'Call',
                        color: const Color(0xFF2563EB),
                        onTap: () async {
                          final uri = Uri.parse('tel:$phone');
                          if (await canLaunchUrl(uri)) launchUrl(uri);
                        },
                      ),
                      const SizedBox(width: 8),
                      // WhatsApp Button
                      _buildActionButton(
                        context,
                        icon: Icons.chat_rounded,
                        label: 'WhatsApp',
                        color: const Color(0xFF22C55E),
                        onTap: () async {
                          final cleanDigits =
                              phone.replaceAll(RegExp(r'[^\d]'), '');
                          final uri = Uri.parse(
                            'https://wa.me/$cleanDigits?text=${Uri.encodeComponent('Hi ${member.name}, thank you for registering for ${eventTitleText.isNotEmpty ? eventTitleText : 'the event'} via PEERS Club!')}',
                          );
                          if (await canLaunchUrl(uri)) {
                            launchUrl(uri, mode: LaunchMode.externalApplication);
                          }
                        },
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (member.id.isNotEmpty && !isCurrentUser) ...[
                      // Message In-App Button
                      _buildActionButton(
                        context,
                        icon: Icons.forum_outlined,
                        label: 'Message',
                        color: AppColor.primaryBlue,
                        onTap: () => _openChat(context),
                      ),
                      const SizedBox(width: 8),
                    ],
                    // View Profile Button
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _openProfile(context, isCurrentUser),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          side: BorderSide(
                            color: isDark
                                ? AppColor.darkBorder
                                : AppColor.lightBorder,
                            width: 0.8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          'View Profile',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColor.darkTextPrimary
                                : AppColor.lightTextPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6.5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: color.withValues(alpha: 0.25),
            width: 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
