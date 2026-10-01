import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/profile_entity.dart';
import '../../domain/usecases/get_profile_views_usecase.dart';

class ProfileWhoViewedCard extends StatefulWidget {
  final ProfileEntity profile;

  const ProfileWhoViewedCard({super.key, required this.profile});

  @override
  State<ProfileWhoViewedCard> createState() => _ProfileWhoViewedCardState();
}

class _ProfileWhoViewedCardState extends State<ProfileWhoViewedCard> {
  int _viewsCount = 0;

  @override
  void initState() {
    super.initState();
    _viewsCount = widget.profile.profileViewsCount;
    _fetchLiveViewsCount();
  }

  @override
  void didUpdateWidget(ProfileWhoViewedCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.profile.profileViewsCount != oldWidget.profile.profileViewsCount) {
      _viewsCount = widget.profile.profileViewsCount;
    }
  }

  Future<void> _fetchLiveViewsCount() async {
    try {
      final getProfileViewsUseCase = context.read<GetProfileViewsUseCase>();
      final result = await getProfileViewsUseCase(page: 1, perPage: 1);
      if (mounted && result.totalViews != _viewsCount) {
        setState(() {
          _viewsCount = result.totalViews;
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final count = _viewsCount;
    final titleText = count == 1 ? 'profile view' : 'profile views';
    final subtitleText = count == 0
        ? 'Update your profile to attract viewers.'
        : 'Peers who recently discovered and visited your profile';

    return Container(
      decoration: BoxDecoration(
        color: AppColor.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.lightBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () async {
            await Navigator.pushNamed(context, AppRoutes.whoViewedMyProfile);
            if (mounted) {
              _fetchLiveViewsCount();
            }
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (bounds) => AppColor.brandGradient.createShader(
                    Rect.fromLTWH(0, 0, bounds.width, bounds.height),
                  ),
                  child: Text(
                    '$count',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.0,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ShaderMask(
                        blendMode: BlendMode.srcIn,
                        shaderCallback: (bounds) =>
                            AppColor.brandGradient.createShader(
                          Rect.fromLTWH(0, 0, bounds.width, bounds.height),
                        ),
                        child: Text(
                          titleText,
                          style: AppTypography.titleMedium.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitleText,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColor.lightTextSecondary,
                          fontSize: 12,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColor.primaryBlue.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 13,
                    color: AppColor.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
