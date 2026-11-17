import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/events/peers_event_bus.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../events/domain/entities/event_entity.dart';
import '../../../events/presentation/bloc/events_bloc.dart';
import '../../../events/presentation/bloc/events_event.dart';
import '../../../events/presentation/bloc/events_state.dart';
import '../../../events/presentation/widgets/event_card_item.dart';
import '../../../events/presentation/widgets/event_search_filter_bar.dart';
import '../../../events/presentation/widgets/featured_event_card.dart';
import '../utils/speed_networking_event_mapper.dart';
import '../widgets/speed_networking_top_action_bar.dart';

class SpeedNetworkingEventsScreen extends StatefulWidget {
  final String? initialFilter;

  const SpeedNetworkingEventsScreen({super.key, this.initialFilter});

  @override
  State<SpeedNetworkingEventsScreen> createState() =>
      _SpeedNetworkingEventsScreenState();
}

class _SpeedNetworkingEventsScreenState
    extends State<SpeedNetworkingEventsScreen>
    with WidgetsBindingObserver {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  bool _isLoadingSn = false;
  EventEntity? _speedNetworkingListEvent;
  Timer? _clockTickTimer;
  StreamSubscription<PeerBusEvent>? _busSubscription;
  String _lastLiveEndedSnapshot = '';

  String _computeLiveEndedSnapshot() {
    final events = context
        .read<EventsBloc>()
        .state
        .filteredEvents
        .where((e) => e.isSpeedNetworking);
    final parts = <String>[
      for (final e in events) '${e.eventId}:${e.isLive}:${e.isEnded}',
      if (_speedNetworkingListEvent != null)
        'sn:${_speedNetworkingListEvent!.eventId}:${_speedNetworkingListEvent!.isLive}:${_speedNetworkingListEvent!.isEnded}',
    ];
    return parts.join('|');
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final initialTab = widget.initialFilter?.trim().toLowerCase();
    final tab = (initialTab == 'past') ? 'past' : 'upcoming';
    final bloc = context.read<EventsBloc>();
    bloc.add(ChangeEventFilterTabEvent(tab));
    bloc.add(const SearchEventsQueryEvent(''));
    bloc.add(const FetchAllEventsEvent());
    _loadSpeedNetworkingForList();

    _busSubscription = PeersEventBus.instance.stream.listen((event) {
      if (event is SpeedNetworkingEventChangedBusEvent && mounted) {
        _loadSpeedNetworkingForList();
        context.read<EventsBloc>().add(
          const FetchAllEventsEvent(isRefresh: true),
        );
      }
    });

    _clockTickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final snapshot = _computeLiveEndedSnapshot();
      if (snapshot != _lastLiveEndedSnapshot) {
        _lastLiveEndedSnapshot = snapshot;
        setState(() {});
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      _loadSpeedNetworkingForList();
      context.read<EventsBloc>().add(
        const FetchAllEventsEvent(isRefresh: true),
      );
    }
  }

  Future<void> _loadSpeedNetworkingForList() async {
    if (_isLoadingSn || !mounted) return;
    _isLoadingSn = true;
    try {
      final sn = await AppDependencies.instance
          .getActiveSpeedNetworkingEventUseCase()
          .timeout(const Duration(seconds: 4));
      if (!mounted) return;
      if (sn == null) {
        if (_speedNetworkingListEvent != null) {
          setState(() => _speedNetworkingListEvent = null);
        }
        return;
      }
      final updated = eventEntityFromSpeedNetworkingEvent(sn);
      setState(() => _speedNetworkingListEvent = updated);
    } catch (_) {
    } finally {
      _isLoadingSn = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clockTickTimer?.cancel();
    _busSubscription?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onEventTap(EventEntity e) async {
    final targetId = e.eventId.isNotEmpty ? e.eventId : e.occurrenceId;
    await AppRouter.toSpeedNetworkingEventDetails(
      context,
      eventId: targetId,
      initialEvent: speedNetworkingEventFromEventEntity(e),
    );
    if (mounted) {
      context.read<EventsBloc>().add(
        const FetchAllEventsEvent(isRefresh: true),
      );
      _loadSpeedNetworkingForList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const primary = AppColor.primaryBlue;

    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppCommonBar(
          title: 'Speed Collaboration',
          showBack: Navigator.canPop(context),
          onBackTap: Navigator.canPop(context)
              ? () => Navigator.pop(context)
              : null,
          showSearch: true,
          showChat: false,
          showNotifications: false,
          showProfile: false,
          isSearching: _isSearching,
          searchController: _searchController,
          searchHint: 'Search speed collaboration events...',
          onSearchTap: () => setState(() => _isSearching = true),
          onSearchClose: () {
            setState(() => _isSearching = false);
            _searchController.clear();
            context.read<EventsBloc>().add(const SearchEventsQueryEvent(''));
          },
          onSearchChanged: (q) =>
              context.read<EventsBloc>().add(SearchEventsQueryEvent(q)),
        ),
        body: Column(
          children: [
            const SpeedNetworkingTopActionBar(
              padding: EdgeInsets.fromLTRB(16, 10, 16, 4),
            ),
            Expanded(
              child: BlocBuilder<EventsBloc, EventsState>(
                builder: (context, state) {
                  final filtered = mergeAndSortEventsList(
                    baseEvents: state.filteredEvents,
                    speedNetworkingEvent: _speedNetworkingListEvent,
                    activeFilter: state.activeFilter,
                    searchQuery: state.searchQuery,
                    onlySpeedNetworking: true,
                  );

                  EventEntity? featured = filtered
                      .where((e) => !e.isEnded)
                      .firstOrNull;
                  if (featured != null && featured.isEnded) {
                    featured = null;
                  }

                  final String sectionTitle;
                  if (state.searchQuery.isNotEmpty) {
                    sectionTitle = 'Search Results';
                  } else if (state.activeFilter == 'past') {
                    sectionTitle = 'Past Events';
                  } else {
                    sectionTitle = 'Upcoming Events';
                  }

                  return RefreshIndicator(
                    color: AppColor.primaryBlue,
                    onRefresh: () async {
                      context.read<EventsBloc>().add(
                        const FetchAllEventsEvent(isRefresh: true),
                      );
                      await _loadSpeedNetworkingForList();
                    },
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      children: [
                        EventSearchFilterBar(
                          activeFilter: state.activeFilter,
                          onFilterChanged: (f) => context
                              .read<EventsBloc>()
                              .add(ChangeEventFilterTabEvent(f)),
                        ),
                        const SizedBox(height: 10),
                        if (featured != null &&
                            state.activeFilter != 'past' &&
                            state.searchQuery.isEmpty) ...[
                          FeaturedEventCard(
                            event: featured,
                            onTap: () => _onEventTap(featured!),
                          ),
                          const SizedBox(height: 10),
                        ],
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                sectionTitle,
                                style: AppTypography.titleMedium.copyWith(
                                  color: isDark
                                      ? AppColor.darkTextPrimary
                                      : AppColor.lightTextPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              if (filtered.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: primary.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${filtered.length} ${filtered.length == 1 ? 'Event' : 'Events'}',
                                    style: AppTypography.labelSmall.copyWith(
                                      color: primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        if ((state.status == EventsStatus.loading ||
                                state.status == EventsStatus.initial) &&
                            filtered.isEmpty)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(32),
                              child: CircularProgressIndicator(),
                            ),
                          )
                        else if (state.status == EventsStatus.failure &&
                            filtered.isEmpty)
                          AppErrorView(
                            title: 'Unable to Load Events',
                            message: state.errorMessage,
                            onRetry: () {
                              context.read<EventsBloc>().add(
                                const FetchAllEventsEvent(isRefresh: true),
                              );
                              _loadSpeedNetworkingForList();
                            },
                            screenName: 'Speed Collaboration',
                          )
                        else if (filtered.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(36),
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.event_busy_outlined,
                                  size: 40,
                                  color: isDark
                                      ? AppColor.darkTextSecondary
                                      : AppColor.lightTextSecondary,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  state.searchQuery.isNotEmpty
                                      ? 'No speed collaboration events matching "${state.searchQuery}"'
                                      : 'No speed collaboration events found in this category',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: isDark
                                        ? AppColor.darkTextPrimary
                                        : AppColor.lightTextPrimary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ...filtered.map(
                            (e) => EventCardItem(
                              event: e,
                              onTap: () => _onEventTap(e),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
