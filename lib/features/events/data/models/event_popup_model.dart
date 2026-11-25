import '../../../../core/utils/app_date_formatter.dart';

/// Model representing the event popup configuration returned by
/// `GET /events/all-with-live-status` or `/events/popups`.
class EventPopupModel {
  final String eventId;
  final String? occurrenceId;
  final String eventName;
  final String? address;
  final String? city;
  final String? location;
  final String circleName;
  final String eventType;
  final String circleId;
  final String? imageUrl;
  final bool showPopup;
  final bool realtimePopup;
  final String popupTitle;
  final String popupMessage;
  final String? popupActionUrl;
  final int popupVersion;
  final bool alreadySeen;
  final DateTime updatedAt;
  final String? startDatetime;
  final String? endDatetime;

  const EventPopupModel({
    required this.eventId,
    this.occurrenceId,
    required this.eventName,
    this.address,
    this.city,
    this.location,
    required this.circleName,
    required this.eventType,
    required this.circleId,
    this.imageUrl,
    required this.showPopup,
    required this.realtimePopup,
    required this.popupTitle,
    required this.popupMessage,
    this.popupActionUrl,
    required this.popupVersion,
    required this.alreadySeen,
    required this.updatedAt,
    this.startDatetime,
    this.endDatetime,
  });

  static String? _extractCity(Map<String, dynamic> json) {
    if (json['city'] != null && json['city'].toString().trim().isNotEmpty) {
      return json['city'].toString().trim();
    }
    if (json['city_name'] != null && json['city_name'].toString().trim().isNotEmpty) {
      return json['city_name'].toString().trim();
    }
    if (json['location'] is Map) {
      final loc = json['location'] as Map;
      final c = loc['city'] ?? loc['city_name'];
      if (c != null && c.toString().trim().isNotEmpty) {
        return c.toString().trim();
      }
    }
    if (json['venue'] is Map) {
      final venue = json['venue'] as Map;
      final c = venue['city'] ?? venue['city_name'];
      if (c != null && c.toString().trim().isNotEmpty) {
        return c.toString().trim();
      }
    }
    return null;
  }

  static String? _extractLocation(dynamic loc) {
    if (loc is Map) {
      return loc['address']?.toString() ??
          loc['name']?.toString() ??
          loc['text']?.toString() ??
          loc['venue_name']?.toString();
    }
    if (loc is String && loc.trim().isNotEmpty) {
      return loc.trim();
    }
    return null;
  }

  /// Parse from a standard JSON map.
  factory EventPopupModel.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic value) {
      if (value == null) return DateTime.now();
      if (value is DateTime) return value.isUtc ? value.toLocal() : value;
      return AppDateFormatter.parseEventDateTime(value) ?? DateTime.now();
    }

    return EventPopupModel(
      eventId: (json['event_id'] ?? json['id'] ?? '').toString(),
      occurrenceId: json['occurrence_id']?.toString(),
      eventName: (json['event_name'] ?? json['title'] ?? '').toString(),
      address: json['address']?.toString(),
      city: _extractCity(json),
      location: _extractLocation(json['location'] ?? json['venue']),
      circleName: (json['circle_name'] ?? '').toString(),
      eventType: (json['event_type'] ?? '').toString(),
      circleId: (json['circle_id'] ?? '').toString(),
      imageUrl: json['image_url']?.toString() ?? json['image']?.toString(),
      showPopup: json['show_popup'] == true ||
          json['show_popup']?.toString() == '1' ||
          json['show_popup'] == null,
      realtimePopup: json['realtime_popup'] == true ||
          json['realtime_popup']?.toString() == '1',
      popupTitle: (json['popup_title'] ?? 'New Event Alert').toString(),
      popupMessage: (json['popup_message'] ??
              json['description'] ??
              'A new event is available. Register now.')
          .toString(),
      popupActionUrl: json['popup_action_url']?.toString(),
      popupVersion: (json['popup_version'] is int)
          ? json['popup_version'] as int
          : int.tryParse(json['popup_version']?.toString() ?? '0') ?? 0,
      alreadySeen: json['already_seen'] == true ||
          json['already_seen']?.toString() == '1',
      updatedAt: parseDate(json['updated_at'] ?? json['start_datetime']),
      startDatetime: json['start_datetime']?.toString(),
      endDatetime: json['end_datetime']?.toString(),
    );
  }

  /// Map from an item in `/events/all-with-live-status` response list.
  factory EventPopupModel.fromLiveStatusEvent(Map<String, dynamic> json) {
    final isLive = json['is_live_event'] == true ||
        json['event_status']?.toString().toLowerCase() == 'live';
    final title = (json['title'] ?? json['event_name'] ?? 'Event').toString();
    final circleName = (json['circle_name'] ?? '').toString();
    final description = json['description']?.toString();

    return EventPopupModel(
      eventId: (json['event_id'] ?? json['id'] ?? '').toString(),
      occurrenceId: json['occurrence_id']?.toString(),
      eventName: title,
      address: json['address']?.toString(),
      city: _extractCity(json),
      location: _extractLocation(json['location'] ?? json['venue']),
      circleName: circleName,
      eventType: (json['event_type'] ?? '').toString(),
      circleId: (json['circle_id'] ?? '').toString(),
      imageUrl: json['image_url']?.toString() ?? json['image']?.toString(),
      showPopup: json['show_popup'] != false &&
          json['show_popup']?.toString() != '0',
      realtimePopup: false,
      popupTitle: isLive ? 'Live Event Alert!' : 'Upcoming Event Alert!',
      popupMessage: description != null && description.isNotEmpty
          ? description
          : (circleName.isNotEmpty
              ? 'A new event "$title" is scheduled by $circleName.'
              : 'A new event "$title" is scheduled.'),
      popupActionUrl: json['popup_action_url']?.toString(),
      popupVersion: 1,
      alreadySeen: false,
      updatedAt: AppDateFormatter.parseEventDateTime(json['start_datetime']) ??
          DateTime.now(),
      startDatetime: json['start_datetime']?.toString(),
      endDatetime: json['end_datetime']?.toString(),
    );
  }

  /// Checks if this event is in or matches the given [userCity].
  bool matchesCity(String? userCity) {
    if (userCity == null || userCity.trim().isEmpty) {
      return true;
    }
    final target = userCity.trim().toLowerCase();

    // 1. Direct city check
    if (city != null && city!.trim().isNotEmpty) {
      final c = city!.trim().toLowerCase();
      if (c == target || c.contains(target) || target.contains(c)) {
        return true;
      }
    }

    // 2. Address check (e.g. "Sindhu Bhavan, Ahmedabad")
    if (address != null && address!.trim().isNotEmpty) {
      final addr = address!.trim().toLowerCase();
      if (addr.contains(target)) {
        return true;
      }
    }

    // 3. Location/venue check
    if (location != null && location!.trim().isNotEmpty) {
      final loc = location!.trim().toLowerCase();
      if (loc.contains(target)) {
        return true;
      }
    }

    // 4. Circle name check (e.g. "Ahmedabad Synergy Circle")
    if (circleName.trim().isNotEmpty) {
      final cn = circleName.trim().toLowerCase();
      if (cn.contains(target)) {
        return true;
      }
    }

    // 5. Event title check (e.g. "Ahmedabad Chapter Meet")
    if (eventName.trim().isNotEmpty) {
      final en = eventName.trim().toLowerCase();
      if (en.contains(target)) {
        return true;
      }
    }

    return false;
  }

  /// Unique key used to track the "seen" state if desired.
  String get seenKey => 'event_popup_seen_${eventId}_$popupVersion';

  @override
  String toString() =>
      'EventPopupModel(eventId=$eventId, eventName=$eventName, '
      'showPopup=$showPopup, realtimePopup=$realtimePopup, '
      'popupVersion=$popupVersion)';
}
