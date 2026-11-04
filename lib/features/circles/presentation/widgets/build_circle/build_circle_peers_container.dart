import 'package:flutter/material.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';
import 'package:unity_app/features/circles/domain/entities/user_circle_request_entity.dart';
import 'build_circle_peer_actions.dart';
import 'build_circle_peer_tile.dart';
import 'build_circle_peers_progress.dart';

class BuildCirclePeersContainer extends StatelessWidget {
  final List<RecommendedPeerEntity> peers;
  final int minRequired;
  final VoidCallback onPickFromApp;
  final VoidCallback onPickFromContacts;
  final VoidCallback onAddManually;
  final ValueChanged<int> onRemovePeer;

  const BuildCirclePeersContainer({
    super.key,
    required this.peers,
    required this.minRequired,
    required this.onPickFromApp,
    required this.onPickFromContacts,
    required this.onAddManually,
    required this.onRemovePeer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.lightBorder),
        boxShadow: [
          BoxShadow(
            color: AppColor.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BuildCirclePeersProgress(
            completeCount: peers.where((p) => p.isComplete).length,
            incompleteCount: peers.where((p) => !p.isComplete).length,
            minRequired: minRequired,
          ),
          const SizedBox(height: 12),
          BuildCirclePeerActions(
            onPickFromApp: onPickFromApp,
            onPickFromContacts: onPickFromContacts,
            onAddManually: onAddManually,
          ),
          const SizedBox(height: 14),
          if (peers.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              alignment: Alignment.center,
              child: Text(
                'No peers added yet.\nPick peers from the app, phone contacts, or add manually.',
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColor.lightTextSecondary,
                  height: 1.4,
                  fontSize: 12,
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: peers.length,
              separatorBuilder: (context, index) => const SizedBox(height: 6),
              itemBuilder: (context, index) {
                return BuildCirclePeerTile(
                  peer: peers[index],
                  index: index,
                  onRemove: () => onRemovePeer(index),
                );
              },
            ),
        ],
      ),
    );
  }
}
