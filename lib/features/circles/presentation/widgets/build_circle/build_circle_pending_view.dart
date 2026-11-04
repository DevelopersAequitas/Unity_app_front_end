import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unity_app/core/router/app_router.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';
import 'package:unity_app/features/circles/domain/entities/user_circle_request_entity.dart';
import 'package:unity_app/features/circles/presentation/bloc/build_circle/build_circle_bloc.dart';
import 'package:unity_app/features/circles/presentation/bloc/build_circle/build_circle_event.dart';
import 'build_circle_pending_card.dart';

class BuildCirclePendingView extends StatelessWidget {
  final UserCircleRequestEntity request;
  final bool isTab;

  const BuildCirclePendingView({
    super.key,
    required this.request,
    this.isTab = false,
    required void Function() onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        isTab ? 40 + MediaQuery.of(context).padding.bottom : 32,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BuildCirclePendingCard(request: request),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColor.lightSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColor.lightBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: AppColor.primaryBlue,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Proposal In Progress',
                      style: AppTypography.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Your proposal is being reviewed by the Unity administrative team. You cannot create a new circle until this proposal is approved or rejected.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColor.lightTextSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primaryBlue,
                      foregroundColor: AppColor.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.track_changes_rounded, size: 17),
                    label: const Text('Track Proposal & Add More Peers'),
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.circleRequestDetail,
                        arguments: request.id,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: TextButton.icon(
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('Refresh Status'),
                    onPressed: () {
                      context.read<BuildCircleBloc>().add(
                        const BuildCircleInitialDataRequested(),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
