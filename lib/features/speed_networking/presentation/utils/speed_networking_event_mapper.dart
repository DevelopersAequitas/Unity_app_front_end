import '../../../events/domain/entities/event_entity.dart';
import '../../../events/domain/entities/user_registration_info.dart';
import '../../domain/entities/speed_networking_event_entity.dart';

/// Maps a general [EventEntity] to a [SpeedNetworkingEventEntity] for immediate display.
SpeedNetworkingEventEntity speedNetworkingEventFromEventEntity(EventEntity e) {
  final rawPrice = e.ticketPrice
          ?.replaceAll(RegExp(r'[^0-9.]'), '')
          .trim() ??
      '';
  final parsedPrice = double.tryParse(rawPrice) ??
      e.pricing?.applicablePrice.toDouble() ??
      0.0;
  final isPaid = e.isPaidEvent;
  final payStatus = e.userRegistration?.paymentStatus?.toLowerCase().trim() ?? '';
  final hasPaid = isPaid &&
      (payStatus == 'paid' ||
          payStatus == 'completed' ||
          payStatus == 'success' ||
          e.userContext?.isPaymentCompleted == true);
  final isReg = e.userRegistration?.isRegistered == true ||
      e.userContext?.isAttending == true;
  final effectiveStart = e.startAt;
  final effectiveEnd = e.effectiveEndAt ?? e.endAt;

  return SpeedNetworkingEventEntity(
    id: e.eventId.isNotEmpty ? e.eventId : e.occurrenceId,
    title: e.title.isNotEmpty ? e.title : 'Speed Collaboration',
    description: e.description,
    bannerUrl: e.imageUrl ?? '',
    status: e.isEnded ? 'ended' : (e.isLive ? 'live' : e.status),
    roundDurationSeconds: 180,
    breakDurationSeconds: 20,
    totalRounds: 0,
    currentRound: 0,
    scheduledStartTime: effectiveStart != null
        ? effectiveStart.toUtc().toIso8601String()
        : (e.formattedStartAt ?? ''),
    actualStartTime: '',
    scheduledEndTime: effectiveEnd != null
        ? effectiveEnd.toUtc().toIso8601String()
        : '',
    formattedStartAt: e.formattedStartAt ?? e.displayDate,
    participantsCount: e.registeredCount,
    isRegistered: isPaid ? (isReg && hasPaid) : isReg,
    ticketPrice: parsedPrice,
    amount: e.ticketPrice ?? parsedPrice.toStringAsFixed(2),
    currency: e.currency ?? e.pricing?.currency ?? 'INR',
    isPaid: isPaid,
    isFree: !isPaid,
    hasPaid: hasPaid,
    paymentRequired: isPaid && !hasPaid,
    paymentStatus: payStatus.isNotEmpty
        ? payStatus
        : (hasPaid ? 'paid' : (isPaid ? 'pending' : 'free')),
    circleId: e.circleId ?? e.circle?.id,
    circleName: e.circle?.name,
    registrationId: e.userRegistration?.registrationId,
    actionButton: e.actionButton != null
        ? <String, dynamic>{
            'action_type': e.actionButton!.actionType,
            'label': e.actionButton!.label,
            'is_enabled': e.actionButton!.isEnabled,
            if (e.actionButton!.helperText != null)
              'helper_text': e.actionButton!.helperText,
          }
        : null,
  );
}

/// Maps a [SpeedNetworkingEventEntity] into an [EventEntity] for event lists.
EventEntity eventEntityFromSpeedNetworkingEvent(
  SpeedNetworkingEventEntity sn,
) {
  final startDt = sn.startDateTime;
  final endDt = sn.endDateTime;
  final isSnEnded = sn.isEndedByTimeOrStatus;

  return EventEntity(
    eventId: sn.id,
    occurrenceId: sn.id,
    title: sn.title.isNotEmpty ? sn.title : 'Speed Collaboration',
    description: sn.description,
    eventType: 'speed_networking',
    eventCategory: 'speed_networking',
    mode: 'online',
    startAt: startDt,
    endAt: endDt,
    status: isSnEnded ? 'ended' : sn.status,
    groupStatus: isSnEnded ? 'past' : 'today',
    registeredCount: sn.participantsCount,
    imageUrl: sn.bannerUrl.isNotEmpty ? sn.bannerUrl : null,
    isPaid: sn.isPaidEvent,
    ticketPrice: sn.amount,
    currency: sn.currency,
    userRegistration: sn.isRegistered
        ? UserRegistrationInfo(
            isRegistered: true,
            registrationId: sn.registrationId,
            status: 'confirmed',
            paymentStatus: sn.userHasPaid ? 'paid' : sn.paymentStatus,
          )
        : null,
  );
}

bool _matchesSpeedNetworkingEvent(EventEntity a, EventEntity b) {
  return a.eventId == b.eventId ||
      (a.occurrenceId.isNotEmpty && a.occurrenceId == b.occurrenceId);
}

/// Merges the active speed collaboration event into [baseEvents], filters, and sorts.
List<EventEntity> mergeAndSortEventsList({
  required List<EventEntity> baseEvents,
  required EventEntity? speedNetworkingEvent,
  required String activeFilter,
  required String searchQuery,
  bool onlySpeedNetworking = false,
}) {
  final sourceEvents = onlySpeedNetworking
      ? baseEvents.where((e) => e.isSpeedNetworking)
      : baseEvents;

  final enrichedBase = sourceEvents.map((e) {
    if (speedNetworkingEvent != null &&
        _matchesSpeedNetworkingEvent(e, speedNetworkingEvent)) {
      return e.copyWith(
        startAt: e.startAt ?? speedNetworkingEvent.startAt,
        endAt: e.endAt ?? speedNetworkingEvent.endAt,
        status: speedNetworkingEvent.isEnded ? 'ended' : e.status,
        groupStatus: speedNetworkingEvent.isEnded ? 'past' : e.groupStatus,
        userRegistration:
            speedNetworkingEvent.userRegistration ?? e.userRegistration,
      );
    }
    return e;
  }).toList();

  final filtered = List<EventEntity>.from(enrichedBase);

  if (speedNetworkingEvent != null) {
    final alreadyInList = filtered.any(
      (e) => _matchesSpeedNetworkingEvent(e, speedNetworkingEvent),
    );
    final q = searchQuery.trim().toLowerCase();
    final matchesSearch = q.isEmpty ||
        speedNetworkingEvent.title.toLowerCase().contains(q) ||
        speedNetworkingEvent.description.toLowerCase().contains(q) ||
        'speed collaboration'.contains(q) ||
        'virtual event'.contains(q);

    if (!alreadyInList && matchesSearch) {
      if (activeFilter == 'past' && speedNetworkingEvent.isEnded) {
        filtered.insert(0, speedNetworkingEvent);
      } else if (activeFilter != 'past' && !speedNetworkingEvent.isEnded) {
        filtered.insert(0, speedNetworkingEvent);
      }
    }
  }

  if (activeFilter != 'past') {
    filtered.sort((a, b) {
      if (a.isLive && !b.isLive) return -1;
      if (!a.isLive && b.isLive) return 1;
      if (a.startAt != null && b.startAt != null) {
        return a.startAt!.compareTo(b.startAt!);
      }
      return 0;
    });
  } else {
    filtered.sort((a, b) {
      if (a.startAt != null && b.startAt != null) {
        return b.startAt!.compareTo(a.startAt!);
      }
      return 0;
    });
  }

  return filtered;
}
