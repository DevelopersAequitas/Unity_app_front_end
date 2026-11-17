import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/events/peers_event_bus.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../domain/entities/event_entity.dart';
import '../../../speed_networking/presentation/utils/speed_networking_event_mapper.dart';
import '../bloc/events_bloc.dart';
import '../bloc/events_event.dart';
import '../bloc/events_state.dart';
import '../widgets/event_card_item.dart';
import '../widgets/event_search_filter_bar.dart';
import '../widgets/featured_event_card.dart';
import '../widgets/speed_networking_banner_card.dart';

class EventsScreen extends StatefulWidget {
  final String? initialFilter;
  const EventsScreen({super.key, this.initialFilter});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen>
    with WidgetsBindingObserver {
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<SpeedNetworkingBannerCardState> _speedNetworkingKey =
      GlobalKey<SpeedNetworkingBannerCardState>();
  bool _isSearching = false;
  bool _isLoadingSn = false;
  EventEntity? _speedNetworkingListEvent;
  Timer? _clockTickTimer;
  StreamSubscription<PeerBusEvent>? _busSubscription;
  String _lastLiveEndedSnapshot = '';

  String _computeLiveEndedSnapshot() {
    final events = context.read<EventsBloc>().state.filteredEvents;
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
    context.read<EventsBloc>().add(ChangeEventFilterTabEvent(tab));
    context.read<EventsBloc>().add(const FetchAllEventsEvent());
    _loadSpeedNetworkingForList();

    // Refresh when a Speed Networking registration, payment, join, or leave change occurs.
    _busSubscription = PeersEventBus.instance.stream.listen((event) {
      if (event is SpeedNetworkingEventChangedBusEvent && mounted) {
        _loadSpeedNetworkingForList();
        _speedNetworkingKey.currentState?.checkActiveEvent();
        context.read<EventsBloc>().add(
          const FetchAllEventsEvent(isRefresh: true),
        );
      }
    });

    // Tick every 1 second and rebuild only when an event crosses its live or ended time boundary.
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
      _speedNetworkingKey.currentState?.checkActiveEvent();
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

      setState(() {
        _speedNetworkingListEvent = updated;
      });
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
    if (e.isSpeedNetworking) {
      await AppRouter.toSpeedNetworkingEventDetails(
        context,
        eventId: e.eventId.isNotEmpty ? e.eventId : e.occurrenceId,
        initialEvent: speedNetworkingEventFromEventEntity(e),
      );
    } else {
      await Navigator.pushNamed(context, AppRoutes.eventDetail, arguments: e);
    }
    if (mounted) {
      context.read<EventsBloc>().add(
        const FetchAllEventsEvent(isRefresh: true),
      );
      _loadSpeedNetworkingForList();
      _speedNetworkingKey.currentState?.checkActiveEvent();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = AppColor.primaryBlue;

    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppCommonBar(
          title: 'Events',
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
          searchHint: 'Search events by name, circle, location...',
          onSearchTap: () => setState(() => _isSearching = true),
          onSearchClose: () {
            setState(() => _isSearching = false);
            _searchController.clear();
            context.read<EventsBloc>().add(const SearchEventsQueryEvent(''));
          },
          onSearchChanged: (q) =>
              context.read<EventsBloc>().add(SearchEventsQueryEvent(q)),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: OutlinedButton.icon(
                onPressed: () async {
                  await Navigator.pushNamed(context, AppRoutes.myEvents);
                  if (context.mounted) {
                    context.read<EventsBloc>().add(
                      const FetchAllEventsEvent(isRefresh: true),
                    );
                  }
                },
                icon: const Icon(Icons.confirmation_number_outlined, size: 14),
                label: Text(
                  'My Events',
                  style: AppTypography.labelSmall.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 11.5,
                    color: primary,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primary,
                  side: BorderSide(color: primary.withValues(alpha: 0.6)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 2,
                  ),
                  minimumSize: const Size(0, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: BlocBuilder<EventsBloc, EventsState>(
          builder: (context, state) {
            final snEvent = _speedNetworkingListEvent;

            final filtered = mergeAndSortEventsList(
              baseEvents: state.filteredEvents,
              speedNetworkingEvent: snEvent,
              activeFilter: state.activeFilter,
              searchQuery: state.searchQuery,
              onlySpeedNetworking: false,
            );

            EventEntity? featured =
                filtered.where((e) => e.isLive && !e.isEnded).firstOrNull ??
                state.featuredEvent;
            if (featured != null &&
                snEvent != null &&
                (featured.eventId == snEvent.eventId ||
                    (featured.occurrenceId.isNotEmpty &&
                        featured.occurrenceId == snEvent.occurrenceId))) {
              featured = featured.copyWith(
                startAt: featured.startAt ?? snEvent.startAt,
                endAt: featured.endAt ?? snEvent.endAt,
                status: snEvent.isEnded ? 'ended' : featured.status,
                groupStatus: snEvent.isEnded ? 'past' : featured.groupStatus,
                userRegistration:
                    snEvent.userRegistration ?? featured.userRegistration,
              );
            }
            if (featured != null && featured.isEnded) {
              featured = filtered.where((e) => !e.isEnded).firstOrNull;
            }

            String sectionTitle;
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
                await _speedNetworkingKey.currentState?.checkActiveEvent();
                await _loadSpeedNetworkingForList();
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                children: [
                  // Filter Pills Row
                  EventSearchFilterBar(
                    activeFilter: state.activeFilter,
                    onFilterChanged: (f) => context.read<EventsBloc>().add(
                      ChangeEventFilterTabEvent(f),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Speed Networking Quick Entry Banner (shows ONLY when live)
                  if (state.searchQuery.isEmpty) ...[
                    SpeedNetworkingBannerCard(
                      key: _speedNetworkingKey,
                      sectionTitle: '',
                    ),
                  ],

                  // Featured Event Card (shown only on 'all' and when not searching and not ended)
                  if (featured != null &&
                      !featured.isEnded &&
                      state.activeFilter != 'past' &&
                      state.searchQuery.isEmpty) ...[
                    FeaturedEventCard(
                      event: featured,
                      onTap: () => _onEventTap(featured!),
                    ),
                    const SizedBox(height: 10),
                  ],

                  // Section Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          sectionTitle,
                          style: TextStyle(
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
                              style: TextStyle(
                                color: primary,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // List / Loading / Empty State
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
                      screenName: 'Events',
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
                                ? 'No events matching "${state.searchQuery}"'
                                : 'No events found in this category',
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
                      (e) =>
                          EventCardItem(event: e, onTap: () => _onEventTap(e)),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
