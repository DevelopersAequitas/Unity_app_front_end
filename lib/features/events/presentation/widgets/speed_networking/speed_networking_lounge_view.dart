import 'package:flutter/material.dart';
import 'package:unity_app/core/constants/app_colors.dart';
import 'package:unity_app/features/events/domain/entities/speed_networking_match_entity.dart';

class SpeedNetworkingLoungeView extends StatelessWidget {
  final SpeedNetworkingMatchEntity match;
  final VoidCallback onCheckNow;
  final VoidCallback onExit;
  final bool isChecking;

  const SpeedNetworkingLoungeView({
    super.key,
    required this.match,
    required this.onCheckNow,
    required this.onExit,
    this.isChecking = false,
  });

  @override
  Widget build(BuildContext context) {
    final nextRound = match.currentRound + 1;
    final bool hasMetAll = match.hasMetAllPeers;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: hasMetAll
                    ? const Color(0xFF10B981).withValues(alpha: 0.15)
                    : AppColors.warning.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: hasMetAll
                      ? const Color(0xFF10B981).withValues(alpha: 0.4)
                      : AppColors.warning.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    hasMetAll ? Icons.check_circle_outline_rounded : Icons.coffee_outlined,
                    size: 16,
                    color: hasMetAll ? const Color(0xFF10B981) : AppColors.warning,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    hasMetAll ? 'ALL ATTENDEES MET' : 'NETWORKING LOUNGE (STANDBY)',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: hasMetAll ? const Color(0xFF10B981) : AppColors.warning,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
                border: Border.all(
                  color: hasMetAll
                      ? const Color(0xFF10B981).withValues(alpha: 0.3)
                      : Colors.white.withValues(alpha: 0.15),
                ),
              ),
              child: Icon(
                hasMetAll ? Icons.celebration_rounded : Icons.people_outline_rounded,
                size: 38,
                color: hasMetAll ? const Color(0xFF10B981) : Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              hasMetAll
                  ? "You've Met Everyone!"
                  : 'Round ${match.currentRound > 0 ? match.currentRound : 1} Standby',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasMetAll
                  ? "There are no new unmet attendees in this session right now. You can stay in the lounge for new members to join, or exit whenever you're ready."
                  : 'You are in the lounge waiting for the next peer. You are auto-prioritized for Round $nextRound as soon as a peer connects.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Colors.white.withValues(alpha: 0.7),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: isChecking ? null : onCheckNow,
                icon: isChecking
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.refresh, size: 18),
                label: Text(
                  isChecking
                      ? 'Checking For New Attendees...'
                      : (hasMetAll ? 'Check For New Joiners' : 'Check For Available Peer'),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: onExit,
              child: Text(
                hasMetAll ? 'Exit Session & View Connections' : 'Leave Session',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.6),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
