import 'package:flutter/material.dart';
import '../../../../../core/theme/app_color.dart';

class SpeedNetworkingConnectingPlaceholder extends StatelessWidget {
  final String peerName;
  final String? avatarUrl;
  final String? subtitle;
  final bool isSwitching;

  const SpeedNetworkingConnectingPlaceholder({
    super.key,
    required this.peerName,
    this.avatarUrl,
    this.subtitle,
    required this.isSwitching,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              gradient: AppColor.brandGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: AppColor.primaryPink.withValues(alpha: 0.25), blurRadius: 16, offset: const Offset(0, 4)),
              ],
            ),
            padding: const EdgeInsets.all(2.5),
            child: CircleAvatar(
              backgroundColor: const Color(0xFF1E293B),
              backgroundImage: (avatarUrl != null && avatarUrl!.isNotEmpty) ? NetworkImage(avatarUrl!) : null,
              child: (avatarUrl == null || avatarUrl!.isEmpty)
                  ? const Icon(Icons.person_rounded, size: 36, color: Colors.white70)
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          Text(peerName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.white)),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(subtitle!, style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.7))),
          ],
          Container(
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Text(
                  isSwitching ? 'Switching to next peer...' : 'Connecting camera...',
                  style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.8)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
