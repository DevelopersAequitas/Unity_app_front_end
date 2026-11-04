import 'package:flutter/material.dart';
import 'package:unity_app/core/theme/app_typography.dart';

class CircleRequestDetailTrackingHeader extends StatelessWidget {
  final int count;
  final bool isPending;
  final VoidCallback onAddPeer;

  const CircleRequestDetailTrackingHeader({
    super.key,
    required this.count,
    required this.isPending,
    required this.onAddPeer,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'Live Peer Tracking ($count)',
          style: AppTypography.titleSmall.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 13.5,
          ),
        ),
        const Spacer(),
        if (isPending)
          TextButton.icon(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: const Icon(Icons.person_add_rounded, size: 15),
            label: const Text('Add Peer', style: TextStyle(fontSize: 11.5)),
            onPressed: onAddPeer,
          ),
      ],
    );
  }
}

