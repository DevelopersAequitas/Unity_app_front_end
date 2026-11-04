import 'package:equatable/equatable.dart';
import '../../domain/entities/event_entity.dart';

enum EventsStatus { initial, loading, success, failure }

class EventsState extends Equatable {
  final EventsStatus status;
  final Map<String, List<EventEntity>>
  eventsMap; // 'all', 'today', 'live', 'upcoming', 'past'
  final String activeFilter; // 'upcoming', 'past'
  final String searchQuery;
  final String? errorMessage;

  const EventsState({
    this.status = EventsStatus.initial,
    this.eventsMap = const {
      'all': [],
      'today': [],
      'live': [],
      'upcoming': [],
      'past': [],
    },
    this.activeFilter = 'upcoming',
    this.searchQuery = '',
    this.errorMessage,
  });

  List<EventEntity> get allEvents {
    final list = (eventsMap['all'] ?? []).where((e) => !e.isEnded).toList();
    list.sort((a, b) {
      if (a.isLive && !b.isLive) return -1;
      if (!a.isLive && b.isLive) return 1;
      if (a.startAt != null && b.startAt != null) {
        return a.startAt!.compareTo(b.startAt!);
      }
      return 0;
    });
    return list;
  }

  List<EventEntity> get todayEvents {
    final list = (eventsMap['today'] ?? []).where((e) => !e.isEnded).toList();
    list.sort((a, b) {
      if (a.isLive && !b.isLive) return -1;
      if (!a.isLive && b.isLive) return 1;
      if (a.startAt != null && b.startAt != null) {
        return a.startAt!.compareTo(b.startAt!);
      }
      return 0;
    });
    return list;
  }

  List<EventEntity> get liveEvents =>
      (eventsMap['live'] ?? []).where((e) => !e.isEnded).toList();

  List<EventEntity> get upcomingEvents {
    final unique = <String, EventEntity>{};
    for (final listKey in ['upcoming', 'today', 'live', 'all']) {
      for (final e in (eventsMap[listKey] ?? <EventEntity>[])) {
        final isStrictPast = e.groupStatus.toLowerCase() == 'past' ||
            e.status.toLowerCase() == 'completed' ||
            e.status.toLowerCase() == 'ended' ||
            e.status.toLowerCase() == 'cancelled';
        if (!isStrictPast && listKey != 'past') {
          final key = e.occurrenceId.isNotEmpty ? e.occurrenceId : e.eventId;
          unique[key] = e;
        }
      }
    }
    final list = unique.values.toList();
    list.sort((a, b) {
      if (a.isLive && !b.isLive) return -1;
      if (!a.isLive && b.isLive) return 1;
      if (a.startAt != null && b.startAt != null) {
        return a.startAt!.compareTo(b.startAt!);
      }
      return 0;
    });
    return list;
  }

  List<EventEntity> get pastEvents {
    final unique = <String, EventEntity>{};
    for (final listKey in ['past', 'all', 'today', 'live', 'upcoming']) {
      for (final e in (eventsMap[listKey] ?? <EventEntity>[])) {
        final isStrictPast = e.groupStatus.toLowerCase() == 'past' ||
            e.status.toLowerCase() == 'completed' ||
            e.status.toLowerCase() == 'ended' ||
            e.status.toLowerCase() == 'cancelled' ||
            e.isEnded;
        if (listKey == 'past' || isStrictPast) {
          final key = e.occurrenceId.isNotEmpty ? e.occurrenceId : e.eventId;
          unique[key] = e.copyWith(groupStatus: 'past');
        }
      }
    }
    final list = unique.values.toList();
    list.sort((a, b) {
      if (a.startAt != null && b.startAt != null) {
        return b.startAt!.compareTo(a.startAt!);
      }
      return 0;
    });
    return list;
  }

  EventEntity? get featuredEvent {
    // 1. Any currently live event gets first priority for featured
    final liveInAll = upcomingEvents
        .where((e) => e.isLive && !e.isEnded)
        .toList();
    if (liveInAll.isNotEmpty) return liveInAll.first;

    final activeLive = liveEvents.where((e) => !e.isEnded).toList();
    if (activeLive.isNotEmpty) return activeLive.first;

    final activeToday = todayEvents.where((e) => !e.isEnded).toList();
    if (activeToday.isNotEmpty) return activeToday.first;

    if (upcomingEvents.isNotEmpty) return upcomingEvents.first;

    final activeAll = allEvents.where((e) => !e.isEnded).toList();
    if (activeAll.isNotEmpty) return activeAll.first;
    return null;
  }

  List<EventEntity> get filteredEvents {
    List<EventEntity> baseList = [];
    switch (activeFilter) {
      case 'past':
        baseList = pastEvents;
        break;
      case 'upcoming':
      case 'all':
      case 'today':
      default:
        baseList = upcomingEvents;
        break;
    }

    if (searchQuery.trim().isEmpty) return baseList;
    final q = searchQuery.trim().toLowerCase();
    return baseList.where((e) {
      final titleMatch = e.title.toLowerCase().contains(q);
      final locMatch = (e.location ?? '').toLowerCase().contains(q);
      final catMatch = e.eventCategory.toLowerCase().contains(q);
      final circleMatch =
          e.circle != null && e.circle!.name.toLowerCase().contains(q);
      final descMatch = e.description.toLowerCase().contains(q);
      return titleMatch || locMatch || catMatch || circleMatch || descMatch;
    }).toList();
  }

  EventsState copyWith({
    EventsStatus? status,
    Map<String, List<EventEntity>>? eventsMap,
    String? activeFilter,
    String? searchQuery,
    String? errorMessage,
  }) {
    return EventsState(
      status: status ?? this.status,
      eventsMap: eventsMap ?? this.eventsMap,
      activeFilter: activeFilter ?? this.activeFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    eventsMap,
    activeFilter,
    searchQuery,
    errorMessage,
  ];
}
