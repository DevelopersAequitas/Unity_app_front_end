import 'package:flutter/material.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';
import 'package:unity_app/features/circles/presentation/bloc/build_circle/build_circle_state.dart';

class BuildCircleSubmitButton extends StatelessWidget {
  final BuildCircleState state;
  final int count;
  final int minRequired;
  final VoidCallback onSubmit;

  const BuildCircleSubmitButton({
    super.key,
    required this.state,
    required this.count,
    required this.minRequired,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final isSubmitting = state.status == BuildCircleStatus.submitting;
    final isMet = count >= minRequired;
    final hasPeers = count > 0;
    final remaining = (minRequired - count) > 0 ? (minRequired - count) : 0;

    if (!hasPeers) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppColor.lightSurfaceSubtle,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColor.lightBorder),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person_add_outlined, size: 16, color: AppColor.lightTextDisabled),
            const SizedBox(width: 8),
            Text(
              'Add at least 1 peer to submit proposal',
              style: AppTypography.titleSmall.copyWith(
                color: AppColor.lightTextDisabled,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppColor.brandGradient,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColor.primaryPink.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColor.transparent,
          shadowColor: AppColor.transparent,
          foregroundColor: AppColor.white,
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: isSubmitting ? null : onSubmit,
        child: isSubmitting
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColor.white),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(isMet ? Icons.rocket_launch_rounded : Icons.check_circle_outline_rounded, size: 17),
                      const SizedBox(width: 8),
                      Text(
                        isMet
                            ? 'Submit Circle Proposal ($count Peers)'
                            : 'Submit Proposal ($count Peers Added)',
                        style: AppTypography.titleSmall.copyWith(
                          color: AppColor.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  if (!isMet) ...[
                    const SizedBox(height: 2),
                    Text(
                      'You can add the remaining $remaining peers anytime later',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColor.white.withValues(alpha: 0.85),
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}
