import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../peers/presentation/bloc/peers_bloc.dart';
import '../../../peers/presentation/bloc/peers_event.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../profile/presentation/bloc/profile_event.dart';
import '../../domain/entities/last_month_activity_entity.dart';
import '../bloc/last_month_activity/last_month_activity_bloc.dart';
import '../bloc/last_month_activity/last_month_activity_event.dart';
import '../bloc/last_month_activity/last_month_activity_state.dart';
import '../widgets/activity_breakdown_card.dart';
import '../widgets/activity_header_card.dart';
import '../widgets/activity_metric_grid.dart';
import '../widgets/activity_script_card.dart';

class LastMonthActivityScreen extends StatefulWidget {
  const LastMonthActivityScreen({super.key});

  @override
  State<LastMonthActivityScreen> createState() =>
      _LastMonthActivityScreenState();
}

class _LastMonthActivityScreenState extends State<LastMonthActivityScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isNearBottom = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    final bloc = context.read<LastMonthActivityBloc>();
    if (bloc.state.status == LastMonthActivityStatus.initial) {
      bloc.add(const FetchLastMonthActivityEvent());
    }
    final profileBloc = context.read<ProfileBloc>();
    if (profileBloc.state.profile == null) {
      profileBloc.add(const ProfileFetchRequested());
    }
    final peersBloc = context.read<PeersBloc>();
    if (peersBloc.state.allPeers.isEmpty) {
      peersBloc.add(const PeersFetchRequested());
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final current = _scrollController.offset;
    final isBottom = current >= (maxScroll - 160);
    if (isBottom != _isNearBottom) {
      setState(() {
        _isNearBottom = isBottom;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToScript() {
    HapticFeedback.lightImpact();
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOutCubic,
    );
  }

  void _copyScript(LastMonthActivityEntity activity) {
    HapticFeedback.lightImpact();
    final text = activity.buildFullScript();
    if (text.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: text));
      AppSnackBar.showSuccess(context, 'Speech script copied to clipboard!');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppCommonBar(
        title: 'Last Month Activity',
        showBack: Navigator.canPop(context),
        onBackTap: Navigator.canPop(context)
            ? () => Navigator.pop(context)
            : null,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton:
          BlocBuilder<LastMonthActivityBloc, LastMonthActivityState>(
        builder: (context, state) {
          final activity = state.activity;
          if (state.status == LastMonthActivityStatus.loading &&
              activity.userName.isEmpty &&
              activity.p2pMeetings == 0) {
            return const SizedBox.shrink();
          }

          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _isNearBottom
                  ? () => _copyScript(activity)
                  : _scrollToScript,
              borderRadius: BorderRadius.circular(25),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColor.primaryBlue, Color(0xFF1D4ED8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: AppColor.primaryBlue.withValues(alpha: 0.38),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isNearBottom
                          ? Icons.copy_rounded
                          : Icons.record_voice_over_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _isNearBottom
                          ? 'Copy Speech Script'
                          : 'Read Monthly Script',
                      style: AppTypography.titleSmall.copyWith(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Icon(
                      _isNearBottom
                          ? Icons.check_circle_outline_rounded
                          : Icons.arrow_downward_rounded,
                      size: 15,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      body: AppGradientBackground(
        child: ResponsiveContainer(
          child: BlocBuilder<LastMonthActivityBloc, LastMonthActivityState>(
            builder: (context, state) {
              if (state.status == LastMonthActivityStatus.loading &&
                  state.activity.userName.isEmpty &&
                  state.activity.p2pMeetings == 0) {
                return const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColor.primaryBlue,
                    ),
                  ),
                );
              }

              if (state.status == LastMonthActivityStatus.failure &&
                  state.activity.gratitudeStatement.isEmpty) {
                return _buildError(context, state.errorMessage);
              }

              return RefreshIndicator(
                color: AppColor.primaryBlue,
                onRefresh: () async {
                  context.read<LastMonthActivityBloc>().add(
                    const FetchLastMonthActivityEvent(isRefresh: true),
                  );
                },
                child: ListView(
                  controller: _scrollController,
                  padding: const EdgeInsets.only(
                    left: 12,
                    right: 12,
                    top: 10,
                    bottom: 65,
                  ),
                  children: [
                    ActivityHeaderCard(activity: state.activity),
                    const SizedBox(height: 10),
                    ActivityMetricGrid(activity: state.activity),
                    const SizedBox(height: 10),
                    ActivityBreakdownCard(activity: state.activity),
                    const SizedBox(height: 10),
                    ActivityScriptCard(activity: state.activity),
                    const SizedBox(height: 16),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, String? message) {
    return AppErrorView(
      title: 'Unable to Load Activity',
      message: message,
      onRetry: () => context.read<LastMonthActivityBloc>().add(
        const FetchLastMonthActivityEvent(),
      ),
      screenName: 'Last Month Activity',
    );
  }
}
