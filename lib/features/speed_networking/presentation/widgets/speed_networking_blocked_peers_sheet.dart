import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../domain/entities/peer_profile_entity.dart';
import '../bloc/speed_networking_blocked_peers_bloc.dart';

class SpeedNetworkingBlockedPeersSheet extends StatelessWidget {
  final void Function(String peerId)? onPeerUnblocked;

  const SpeedNetworkingBlockedPeersSheet({super.key, this.onPeerUnblocked});

  static Future<void> show(
    BuildContext context, {
    void Function(String peerId)? onPeerUnblocked,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => BlocProvider(
        create: (_) =>
            AppDependencies.speedNetworkingBlockedPeersBloc
              ..add(const LoadBlockedPeers()),
        child: SpeedNetworkingBlockedPeersSheet(
          onPeerUnblocked: onPeerUnblocked,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;

    return Center(
      heightFactor: 1.0,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Material(
          color: isDark ? AppColor.darkSurface : AppColor.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: BlocBuilder<SpeedNetworkingBlockedPeersBloc,
                  SpeedNetworkingBlockedPeersState>(
                builder: (context, state) {
                  final peers = state is BlockedPeersLoaded
                      ? state.peers
                      : const <PeerProfileEntity>[];

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: borderColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _SheetHeader(
                        hasPeers: peers.isNotEmpty,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                        onUnblockAll: () {
                          HapticFeedback.mediumImpact();
                          for (final p in peers) {
                            onPeerUnblocked?.call(p.id);
                          }
                          context.read<SpeedNetworkingBlockedPeersBloc>().add(
                            const UnblockAllPeers(),
                          );
                          AppSnackBar.showSuccess(
                            context,
                            'All peers unblocked from Speed Collaboration events.',
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      if (state is BlockedPeersLoading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: CircularProgressIndicator(strokeWidth: 2.2),
                        )
                      else if (state is BlockedPeersError)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Text(
                            state.message,
                            style: TextStyle(color: textSecondary, fontSize: 13),
                            textAlign: TextAlign.center,
                          ),
                        )
                      else if (peers.isEmpty)
                        _EmptyBlockedState(
                          isDark: isDark,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        )
                      else
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: MediaQuery.sizeOf(context).height * 0.45,
                          ),
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: peers.length,
                            separatorBuilder: (_, _) =>
                                Divider(color: borderColor, height: 1),
                            itemBuilder: (context, index) {
                              final peer = peers[index];
                              return _BlockedPeerRow(
                                peer: peer,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                                borderColor: borderColor,
                                onUnblock: () {
                                  HapticFeedback.lightImpact();
                                  context
                                      .read<SpeedNetworkingBlockedPeersBloc>()
                                      .add(UnblockSinglePeer(peer.id));
                                  onPeerUnblocked?.call(peer.id);
                                  AppSnackBar.showSuccess(
                                    context,
                                    '${peer.name} unblocked from Speed Collaboration events.',
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: TextButton.styleFrom(
                            backgroundColor: isDark
                                ? AppColor.darkSurfaceSubtle
                                : AppColor.lightSurfaceSubtle,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Close',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  final bool hasPeers;
  final Color textPrimary;
  final Color textSecondary;
  final VoidCallback onUnblockAll;

  const _SheetHeader({
    required this.hasPeers,
    required this.textPrimary,
    required this.textSecondary,
    required this.onUnblockAll,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColor.error.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.block_outlined,
            size: 20,
            color: AppColor.error,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Blocked from Speed Events',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: textPrimary,
                ),
              ),
              Text(
                'Applies only to Speed Collaboration matching',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (hasPeers) ...[
          const SizedBox(width: 8),
          TextButton(
            onPressed: onUnblockAll,
            child: const Text(
              'Unblock All',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: AppColor.primaryBlue,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _EmptyBlockedState extends StatelessWidget {
  final bool isDark;
  final Color textPrimary;
  final Color textSecondary;

  const _EmptyBlockedState({
    required this.isDark,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColor.darkSurfaceSubtle
                  : AppColor.lightSurfaceSubtle,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.verified_user_outlined,
              size: 32,
              color: textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'No Blocked Peers',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Peers you block during Speed Collaboration appear here.',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w400,
              color: textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _BlockedPeerRow extends StatelessWidget {
  final PeerProfileEntity peer;
  final Color textPrimary;
  final Color textSecondary;
  final Color borderColor;
  final VoidCallback onUnblock;

  const _BlockedPeerRow({
    required this.peer,
    required this.textPrimary,
    required this.textSecondary,
    required this.borderColor,
    required this.onUnblock,
  });

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      if (peer.designation.isNotEmpty) peer.designation,
      if (peer.company.isNotEmpty) peer.company,
    ].join(' • ');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          AppAvatar(imageUrl: peer.avatarUrl, name: peer.name, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  peer.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle.isNotEmpty
                      ? subtitle
                      : 'Blocked in Speed Collaboration events',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: onUnblock,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              side: BorderSide(color: borderColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Unblock',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: AppColor.primaryBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
