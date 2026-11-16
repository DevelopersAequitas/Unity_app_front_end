import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unity_app/core/router/app_router.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/widgets/app_common_bar.dart';
import 'package:unity_app/core/widgets/app_snack_bar.dart';
import 'package:unity_app/core/widgets/offline_prompt_dialog.dart';
import 'package:unity_app/core/widgets/responsive_container.dart';
import '../bloc/p2p_meetings_bloc.dart';
import '../bloc/p2p_meetings_event.dart';
import '../bloc/p2p_meetings_state.dart';
import '../widgets/add_p2p_meeting_fab.dart';
import '../widgets/common/p2p_sub_tab_chips.dart';
import '../widgets/completed/p2p_completed_list_view.dart';
import '../widgets/p2p_meeting_leaderboard_view.dart';
import '../widgets/p2p_meetings_bottom_nav.dart';
import '../widgets/scheduled/p2p_scheduled_list_view.dart';
import '../widgets/scheduled/schedule_p2p_meeting_sheet.dart';

class P2pMeetingsScreen extends StatelessWidget {
  final int initialTabIndex;
  final int initialSubTabIndex;
  final bool autoOpenScheduleSheet;

  const P2pMeetingsScreen({
    super.key,
    this.initialTabIndex = 0,
    this.initialSubTabIndex = 0,
    this.autoOpenScheduleSheet = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) {
        final bloc = P2pMeetingsBloc(
          getP2pMeetingsHistoryUseCase: ctx.read(),
          getP2pMeetingRequestsInboxUseCase: ctx.read(),
          getP2pMeetingRequestsSentUseCase: ctx.read(),
          getPendingRescheduleRequestsReceivedUseCase: ctx.read(),
          getP2pMeetingsLeaderboardUseCase: ctx.read(),
          acceptP2pMeetingRequestUseCase: ctx.read(),
          rejectP2pMeetingRequestUseCase: ctx.read(),
          cancelP2pMeetingRequestUseCase: ctx.read(),
          approveRescheduleRequestUseCase: ctx.read(),
          rejectRescheduleRequestUseCase: ctx.read(),
          requestRescheduleP2pMeetingUseCase: ctx.read(),
        );

        if (initialTabIndex == 2) {
          bloc.add(const P2pMeetingsFetchLeaderboardRequested());
        } else {
          bloc.add(const P2pMeetingsFetchRequested());
          if (initialTabIndex == 0) {
            bloc.add(const P2pMeetingsTopTabChanged('completed'));
            if (initialSubTabIndex > 0) {
              bloc.add(
                P2pMeetingsCompletedSubTabChanged(
                  initialSubTabIndex == 0 ? 'i_initiated' : 'peer_initiated',
                ),
              );
            }
          } else if (initialTabIndex == 1) {
            bloc.add(const P2pMeetingsTopTabChanged('scheduled'));
            if (initialSubTabIndex > 0) {
              bloc.add(
                P2pMeetingsScheduledSubTabChanged(
                  initialSubTabIndex == 1 ? 'sent' : 'reschedules',
                ),
              );
            }
          }
        }
        return bloc;
      },
      child: _P2pMeetingsView(
        initialTabIndex: initialTabIndex,
        initialSubTabIndex: initialSubTabIndex,
        autoOpenScheduleSheet: autoOpenScheduleSheet,
      ),
    );
  }
}

class _P2pMeetingsView extends StatefulWidget {
  final int initialTabIndex;
  final int initialSubTabIndex;
  final bool autoOpenScheduleSheet;

  const _P2pMeetingsView({
    required this.initialTabIndex,
    this.initialSubTabIndex = 0,
    this.autoOpenScheduleSheet = false,
  });

  @override
  State<_P2pMeetingsView> createState() => _P2pMeetingsViewState();
}

class _P2pMeetingsViewState extends State<_P2pMeetingsView> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  late int _mainTabIndex;
  int _completedSubIndex = 0;
  int _scheduledSubIndex = 0;

  static const _compLabels = ['I Initiated', 'Peer Initiated'];
  static const _compIcons = [
    Icons.call_made_rounded,
    Icons.call_received_rounded,
  ];
  static const _schedLabels = ['Received', 'Sent', 'Reschedules'];
  static const _schedIcons = [
    Icons.inbox_rounded,
    Icons.outbox_rounded,
    Icons.schedule_rounded,
  ];

  @override
  void initState() {
    super.initState();
    _mainTabIndex = widget.initialTabIndex;
    if (_mainTabIndex == 0) {
      _completedSubIndex = widget.initialSubTabIndex.clamp(0, 1);
    } else if (_mainTabIndex == 1) {
      _scheduledSubIndex = widget.initialSubTabIndex.clamp(0, 2);
    }
    if (widget.autoOpenScheduleSheet) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _onFabPressed();
        }
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onMainTabChanged(int index) {
    setState(() => _mainTabIndex = index);
    final tabName = index == 0
        ? 'completed'
        : (index == 1 ? 'scheduled' : 'leaderboard');
    context.read<P2pMeetingsBloc>().add(P2pMeetingsTopTabChanged(tabName));
  }

  void _onSubTabChanged(int index) {
    setState(() {
      if (_mainTabIndex == 0) _completedSubIndex = index;
      if (_mainTabIndex == 1) _scheduledSubIndex = index;
    });
    final bloc = context.read<P2pMeetingsBloc>();
    if (_mainTabIndex == 0) {
      bloc.add(
        P2pMeetingsCompletedSubTabChanged(
          index == 0 ? 'i_initiated' : 'peer_initiated',
        ),
      );
    } else if (_mainTabIndex == 1) {
      bloc.add(
        P2pMeetingsScheduledSubTabChanged(
          index == 0 ? 'received' : (index == 1 ? 'sent' : 'reschedules'),
        ),
      );
    }
  }

  void _openLogP2pMeeting() async {
    if (!OfflineGuard.check(context, actionName: 'log 1-to-1 meetings')) {
      return;
    }
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.addP2pMeeting,
    );
    if (result == true && mounted) {
      context.read<P2pMeetingsBloc>().add(
        const P2pMeetingsRefreshRequested(),
      );
    }
  }

  void _openScheduleP2pMeeting() {
    if (!OfflineGuard.check(context, actionName: 'schedule 1-to-1 meetings')) {
      return;
    }
    ScheduleP2pMeetingSheet.show(
      context,
      onSuccess: () {
        AppSnackBar.showSuccess(context, 'Meeting request sent successfully');
        context.read<P2pMeetingsBloc>().add(
          const P2pMeetingsRefreshRequested(),
        );
      },
    );
  }

  void _onFabPressed() {
    if (_mainTabIndex == 1) {
      _openScheduleP2pMeeting();
    } else {
      _openLogP2pMeeting();
    }
  }

  void _showP2pActionChooser() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        decoration: BoxDecoration(
          color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'P2P 1-to-1 Meetings',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 14),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: AppColor.brandGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
              ),
              title: const Text('Log P2P Meeting', style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Record a completed 1-to-1 meeting with a peer'),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              onTap: () {
                Navigator.pop(ctx);
                _openLogP2pMeeting();
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: AppColor.brandGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.calendar_month_rounded, color: Colors.white, size: 20),
              ),
              title: const Text('Schedule P2P Meeting', style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Invite a peer to schedule an upcoming meeting'),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              onTap: () {
                Navigator.pop(ctx);
                _openScheduleP2pMeeting();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppColor.darkBackground : AppColor.lightBackground,
      appBar: AppCommonBar(
        title: 'P2P Meetings',
        showBack: Navigator.canPop(context),
        showSearch: true,
        isSearching: _isSearching,
        searchController: _searchController,
        searchHint: _mainTabIndex == 2
            ? 'Search leaders by name, company...'
            : 'Search meetings...',
        onSearchTap: () => setState(() => _isSearching = true),
        onSearchChanged: (q) =>
            context.read<P2pMeetingsBloc>().add(P2pMeetingsSearchChanged(q)),
        onSearchClose: () {
          _searchController.clear();
          context.read<P2pMeetingsBloc>().add(
            const P2pMeetingsSearchChanged(''),
          );
          setState(() => _isSearching = false);
        },
        showNotifications: false,
        showProfile: false,
        showChat: false,
        onProfileTap: () => Navigator.pushNamed(context, AppRoutes.profile),
        onBackTap: Navigator.canPop(context)
            ? () => Navigator.pop(context)
            : null,
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: ResponsiveContainer(
          child: BlocConsumer<P2pMeetingsBloc, P2pMeetingsState>(
            listener: (context, state) {
              if (state.successMessage != null) {
                AppSnackBar.showSuccess(context, state.successMessage!);
              }
            },
            builder: (context, state) {
              final activeScheduleCount = state.receivedRequests.where((r) {
                final status = r.status.toLowerCase().trim();
                final isLogged = r.isLogged == true || r.isCompleted || status == 'completed';
                final isAccepted = status == 'accepted';
                final isCancelled = status == 'cancelled' || status == 'rejected';
                return status == 'pending' && !isLogged && !isAccepted && !isCancelled;
              }).length;

              return Column(
                children: [
                  if (_mainTabIndex < 2)
                    P2pSubTabChips(
                      labels: _mainTabIndex == 0
                          ? _compLabels
                          : _schedLabels,
                      icons: _mainTabIndex == 0 ? _compIcons : _schedIcons,
                      selectedIndex: _mainTabIndex == 0
                          ? _completedSubIndex
                          : _scheduledSubIndex,
                      badges: _mainTabIndex == 1
                          ? {
                              if (activeScheduleCount > 0) 0: activeScheduleCount,
                              if (state.rescheduleRequests.isNotEmpty)
                                2: state.rescheduleRequests.length,
                            }
                          : null,
                      onSelected: _onSubTabChanged,
                    ),
                  Expanded(child: _buildBody(state)),
                ],
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: Container(
        color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
        child: ResponsiveContainer(
          alignment: Alignment.bottomCenter,
          child: BlocBuilder<P2pMeetingsBloc, P2pMeetingsState>(
            builder: (context, state) {
              final activeScheduleCount = state.receivedRequests.where((r) {
                final status = r.status.toLowerCase().trim();
                final isLogged = r.isLogged == true || r.isCompleted || status == 'completed';
                final isAccepted = status == 'accepted';
                final isCancelled = status == 'cancelled' || status == 'rejected';
                return status == 'pending' && !isLogged && !isAccepted && !isCancelled;
              }).length;

              return P2pMeetingsBottomNav(
                activeTab: _mainTabIndex,
                scheduledCount: activeScheduleCount > 0 ? activeScheduleCount : null,
                onTabChanged: _onMainTabChanged,
              );
            },
          ),
        ),
      ),
      floatingActionButton: AddP2pMeetingFab(
        label: _mainTabIndex == 1 ? 'Schedule P2P Meeting' : 'Log P2P Meeting',
        icon: _mainTabIndex == 1
            ? Icons.calendar_month_rounded
            : Icons.add_rounded,
        onTap: _onFabPressed,
        onLongPress: _showP2pActionChooser,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildBody(P2pMeetingsState state) {
    if (_mainTabIndex == 2) return const P2pMeetingLeaderboardView();
    if (_mainTabIndex == 0) {
      return P2pCompletedListView(
        isLoading:
            state.status == P2pMeetingsStatus.loading &&
            state.filteredCompletedMeetings.isEmpty,
        errorMessage: state.errorMessage,
        items: state.filteredCompletedMeetings,
        onRefresh: () async => context.read<P2pMeetingsBloc>().add(
          const P2pMeetingsRefreshRequested(),
        ),
        isInitiatedByMe: _completedSubIndex == 0,
      );
    }
    return P2pScheduledListView(
      isLoading:
          state.status == P2pMeetingsStatus.loading &&
          state.filteredScheduledRequests.isEmpty,
      errorMessage: state.errorMessage,
      requests: state.filteredScheduledRequests,
      reschedules: state.filteredRescheduleRequests,
      subTabIndex: _scheduledSubIndex,
      onRefresh: () async => context.read<P2pMeetingsBloc>().add(
        const P2pMeetingsRefreshRequested(),
      ),
      onAccept: (id) =>
          context.read<P2pMeetingsBloc>().add(P2pMeetingAcceptRequested(id)),
      onReject: (id) =>
          context.read<P2pMeetingsBloc>().add(P2pMeetingRejectRequested(id)),
      onCancel: (id) =>
          context.read<P2pMeetingsBloc>().add(P2pMeetingCancelRequested(id)),
      onReschedule: (p) =>
          context.read<P2pMeetingsBloc>().add(P2pMeetingRescheduleRequested(p)),
      onApproveReschedule: (id) =>
          context.read<P2pMeetingsBloc>().add(P2pMeetingRescheduleApproved(id)),
      onRejectReschedule: (id) =>
          context.read<P2pMeetingsBloc>().add(P2pMeetingRescheduleRejected(id)),
    );
  }
}
