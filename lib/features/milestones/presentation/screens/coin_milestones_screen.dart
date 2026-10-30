import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../bloc/milestone_bloc.dart';
import '../bloc/milestone_event.dart';
import '../bloc/milestone_state.dart';
import '../widgets/badge_list_view.dart';

class CoinMilestonesScreen extends StatelessWidget {
  final String? userId;
  final int initialTabIndex;

  const CoinMilestonesScreen({
    super.key,
    this.userId,
    this.initialTabIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    return _CoinMilestonesView(
      userId: userId,
      initialTabIndex: initialTabIndex,
    );
  }
}

class _CoinMilestonesView extends StatefulWidget {
  final String? userId;
  final int initialTabIndex;

  const _CoinMilestonesView({
    this.userId,
    this.initialTabIndex = 0,
  });

  @override
  State<_CoinMilestonesView> createState() => _CoinMilestonesViewState();
}

class _CoinMilestonesViewState extends State<_CoinMilestonesView>
    with SingleTickerProviderStateMixin {
  String? _resolvedUserId;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 1),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _initUserId());
  }

  @override
  void didUpdateWidget(covariant _CoinMilestonesView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTabIndex != oldWidget.initialTabIndex) {
      final target = widget.initialTabIndex.clamp(0, 1);
      if (_tabController.index != target) {
        _tabController.animateTo(target);
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _initUserId() {
    if (widget.userId != null && widget.userId!.isNotEmpty) {
      _resolvedUserId = widget.userId;
    } else {
      final profile = context.read<ProfileBloc>().state.profile;
      _resolvedUserId = profile?.id;
    }
    if (mounted && _resolvedUserId != null && _resolvedUserId!.isNotEmpty) {
      context.read<MilestoneBloc>().add(
        FetchMilestonesEvent(userId: _resolvedUserId!),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColor.darkBackground : AppColor.lightBackground;
    final textSecondary = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppCommonBar(
        title: 'My Badges',
        showBack: true,
        showSearch: false,
        showNotifications: false,
        showProfile: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: BlocBuilder<MilestoneBloc, MilestoneState>(
            buildWhen: (prev, curr) => prev.latestMilestone != curr.latestMilestone,
            builder: (context, state) {
              final latest = state.latestMilestone;
              final lifeCount = latest?.lifeImpactBadges.length ?? 0;
              final introCount = latest?.memberIntroBadges.length ?? 0;

              return Container(
                color: bg,
                child: TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  labelColor: AppColor.primaryBlue,
                  unselectedLabelColor: textSecondary,
                  indicatorColor: AppColor.primaryBlue,
                  indicatorWeight: 2,
                  labelStyle: AppTypography.labelSmall,
                  unselectedLabelStyle: AppTypography.labelSmall,
                  tabs: [
                    Tab(text: 'Lives Impacted ($lifeCount)'),
                    Tab(text: 'Peers Introduced ($introCount)'),
                  ],
                ),
              );
            },
          ),
        ),
      ),
      body: BlocBuilder<MilestoneBloc, MilestoneState>(
        builder: (context, state) {
          if (state.status == MilestoneStatus.loading && state.latestMilestone == null) {
            return const Center(
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColor.primaryBlue),
            );
          }

          if (state.status == MilestoneStatus.failure && state.latestMilestone == null) {
            return AppErrorView(
              title: 'Unable to Load Badges',
              message: state.errorMessage,
              onRetry: () {
                if (_resolvedUserId != null) {
                  context.read<MilestoneBloc>().add(
                    FetchMilestonesEvent(userId: _resolvedUserId!),
                  );
                } else {
                  _initUserId();
                }
              },
              screenName: 'Milestones & Badges',
            );
          }

          final latest = state.latestMilestone;
          final lifeBadges = latest?.lifeImpactBadges ?? [];
          final introBadges = latest?.memberIntroBadges ?? [];

          return RefreshIndicator(
            color: AppColor.primaryBlue,
            onRefresh: () async {
              if (_resolvedUserId != null) {
                context.read<MilestoneBloc>().add(
                  FetchMilestonesEvent(userId: _resolvedUserId!, isRefresh: true),
                );
              } else {
                _initUserId();
              }
            },
            child: TabBarView(
              controller: _tabController,
              children: [
                BadgeListView(
                  badges: lifeBadges,
                  emptyMsg: 'No Lives Impacted badges earned yet.',
                  upcomingBadge: latest?.upcomingLifeImpactBadge,
                  categoryLabel: 'Lives Impacted',
                ),
                BadgeListView(
                  badges: introBadges,
                  emptyMsg: 'No Peers Introduced badges earned yet.',
                  upcomingBadge: latest?.upcomingMemberIntroBadge,
                  categoryLabel: 'Peers Introduced',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
