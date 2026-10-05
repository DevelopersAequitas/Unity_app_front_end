import 'package:dio/dio.dart';
import 'package:unity_app/features/events/domain/entities/user_registration_info.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/app_date_formatter.dart';
import '../models/event_model.dart';
import '../models/event_registration_model.dart';

abstract class EventsRemoteDataSource {
  Future<Map<String, List<EventModel>>> getAllEvents({
    String? circleId,
    String? status,
  });

  Future<EventModel> getEventOccurrenceDetail({
    required String eventId,
    required String occurrenceId,
  });

  Future<EventRegistrationModel> registerEvent({
    required String eventId,
    required String occurrenceId,
    String? couponCode,
    String? reason,
    String? categoryId,
  });

  Future<EventRegistrationModel> registerVisitorEvent({
    required String eventId,
    required String occurrenceId,
    required Map<String, dynamic> visitorData,
    String? couponCode,
  });

  Future<EventRegistrationModel> registerVisitorEventAsUser({
    required String eventId,
    required String occurrenceId,
    String? couponCode,
  });

  Future<EventRegistrationModel> checkPaymentStatus(String registrationId);

  Future<EventRegistrationModel> verifyRazorpayPayment({
    required String registrationId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  });

  Future<List<EventRegistrationModel>> getMyEventsWithQr();

  Future<List<UserRegistrationInfo>> fetchMyRegistrations();

  Future<List<UserRegistrationInfo>> fetchMyRegistrationRequests();
}

class EventsRemoteDataSourceImpl implements EventsRemoteDataSource {
  final DioClient dioClient;

  EventsRemoteDataSourceImpl({required this.dioClient});

  @override
  Future<Map<String, List<EventModel>>> getAllEvents({
    String? circleId,
    String? status,
  }) async {
    final queryParams = <String, dynamic>{};
    if (circleId != null && circleId.isNotEmpty) {
      queryParams['circle_id'] = circleId;
    }
    if (status != null && status.isNotEmpty) {
      queryParams['status'] = status;
    }

    final futureEvents = dioClient.dio.get(
      ApiEndpoints.eventsAll,
      queryParameters: queryParams,
    );
    final futureMyRegs = fetchMyRegistrations();
    final futureMyRequests = fetchMyRegistrationRequests();

    final results = await Future.wait([
      futureEvents,
      futureMyRegs,
      futureMyRequests,
    ]);

    final response = results[0] as Response;
    final myRegs = results[1] as List<UserRegistrationInfo>;
    final myRequests = results[2] as List<UserRegistrationInfo>;

    final registrationsByOccId = <String, UserRegistrationInfo>{};
    final registrationsByEventId = <String, UserRegistrationInfo>{};

    for (final reg in myRegs) {
      if (reg.occurrenceId != null && reg.occurrenceId!.isNotEmpty) {
        registrationsByOccId[reg.occurrenceId!] = reg;
      }
      if (reg.eventId != null && reg.eventId!.isNotEmpty) {
        registrationsByEventId[reg.eventId!] = reg;
      }
    }

    for (final req in myRequests) {
      if (req.occurrenceId != null && req.occurrenceId!.isNotEmpty) {
        registrationsByOccId.putIfAbsent(req.occurrenceId!, () => req);
      }
      if (req.eventId != null && req.eventId!.isNotEmpty) {
        registrationsByEventId.putIfAbsent(req.eventId!, () => req);
      }
    }

    EventModel attachUserRegistration(EventModel model) {
      final reg = registrationsByOccId[model.occurrenceId] ??
          registrationsByEventId[model.eventId] ??
          model.userRegistration;
      return model.copyWith(userRegistration: reg);
    }

    final data = response.data;
    final result = <String, List<EventModel>>{
      'today': [],
      'live': [],
      'upcoming': [],
      'past': [],
      'all': [],
    };

    if (data is Map<String, dynamic>) {
      final inner = data['data'];
      if (inner is Map<String, dynamic>) {
        final todayList = (inner['today_events'] ?? inner['today']) as List<dynamic>? ?? [];
        final liveList = (inner['live_events'] ?? inner['live']) as List<dynamic>? ?? [];
        final upcomingList = (inner['upcoming_events'] ?? inner['upcoming']) as List<dynamic>? ?? [];
        final pastList = (inner['past_events'] ?? inner['past'] ?? inner['completed_events'] ?? inner['history_events'] ?? inner['previous_events']) as List<dynamic>? ?? [];

        result['today'] = todayList
            .whereType<Map<String, dynamic>>()
            .map((e) => attachUserRegistration(EventModel.fromJson(e, defaultGroup: 'today')))
            .toList();

        result['live'] = liveList
            .whereType<Map<String, dynamic>>()
            .map((e) => attachUserRegistration(EventModel.fromJson(e, defaultGroup: 'live')))
            .toList();

        result['upcoming'] = upcomingList
            .whereType<Map<String, dynamic>>()
            .map((e) => attachUserRegistration(EventModel.fromJson(e, defaultGroup: 'upcoming')))
            .toList();

        result['past'] = pastList
            .whereType<Map<String, dynamic>>()
            .map((e) => attachUserRegistration(EventModel.fromJson(e, defaultGroup: 'past')))
            .toList();

        result['all'] = [
          ...result['live']!,
          ...result['today']!,
          ...result['upcoming']!,
          ...result['past']!,
        ];
      } else if (inner is List<dynamic>) {
        final list = inner
            .whereType<Map<String, dynamic>>()
            .map((e) => attachUserRegistration(EventModel.fromJson(e)))
            .toList();
        result['all'] = list;
        result['upcoming'] = list;
      }
    }
    return result;
  }

  @override
  Future<EventModel> getEventOccurrenceDetail({
    required String eventId,
    required String occurrenceId,
  }) async {
    final occTrimmed = occurrenceId.trim();
    // PRIMARY: private /events/{id} — full rich data (speakers, agenda, etc.)
    // FALLBACK: public occurrence endpoint — only when occurrenceId is not empty
    final futureEventDetail = dioClient.dio
        .get(ApiEndpoints.privateEventDetail(eventId))
        .then((r) => r as Response?)
        .catchError((_) => null as Response?);
    final futureOccurrence = occTrimmed.isNotEmpty
        ? dioClient.dio
            .get(ApiEndpoints.publicEventOccurrence(eventId, occTrimmed))
            .then((r) => r as Response?)
            .catchError((_) => null as Response?)
        : Future<Response?>.value(null);
    final futureMyRegs = fetchMyRegistrations();
    final futureMyRequests = fetchMyRegistrationRequests();

    final results = await Future.wait([
      futureEventDetail,
      futureOccurrence,
      futureMyRegs,
      futureMyRequests,
    ]);

    final detailResponse = results[0]; // private endpoint
    final occResponse = results[1];    // public occurrence, may be null
    final myRegs = results[2] as List<UserRegistrationInfo>;
    final myRequests = results[3] as List<UserRegistrationInfo>;

    // Match registration by occurrenceId or eventId
    UserRegistrationInfo? matchedReg;
    for (final reg in [...myRegs, ...myRequests]) {
      if ((occTrimmed.isNotEmpty && reg.occurrenceId == occTrimmed) || reg.eventId == eventId) {
        matchedReg = reg;
        break;
      }
    }

    // ── PRIMARY: private /events/{id} ──
    if (detailResponse is Response) {
      final detailData = detailResponse.data;
      if (detailData is Map<String, dynamic> &&
          detailData['data'] is Map<String, dynamic>) {
        final rich = detailData['data'] as Map<String, dynamic>;
        var model = EventModel.fromJson(rich);

        String resolvedOccurrenceId = occTrimmed;

        // Find display_date / display_time for this specific occurrence
        String? displayDate;
        String? displayTime;
        for (final listKey in ['occurrences', 'upcoming_occurrences']) {
          if (rich[listKey] is List) {
            for (final occ in (rich[listKey] as List<dynamic>)) {
              if (occ is Map<String, dynamic>) {
                final oid = occ['occurrence_id']?.toString() ??
                    occ['id']?.toString();
                final matches = oid != null &&
                    oid.isNotEmpty &&
                    (oid == resolvedOccurrenceId || resolvedOccurrenceId.isEmpty || resolvedOccurrenceId == eventId);
                if (matches) {
                  if (resolvedOccurrenceId.isEmpty || resolvedOccurrenceId == eventId) {
                    resolvedOccurrenceId = oid;
                  }
                  final occStart = AppDateFormatter.parseEventDateTime(occ['start_at'] ?? occ['start_date']);
                  final occEnd = AppDateFormatter.parseEventDateTime(occ['end_at'] ?? occ['end_date']);
                  if (occStart != null) {
                    model = model.copyWith(
                      startAt: occStart,
                      endAt: occEnd ?? model.endAt,
                    );
                    displayDate = AppDateFormatter.format(occStart);
                  } else {
                    displayDate = occ['display_date']?.toString();
                  }
                  final formattedTime = AppDateFormatter.formatTimeRange(occStart ?? model.startAt, occEnd ?? model.endAt);
                  displayTime = formattedTime.isNotEmpty
                      ? formattedTime
                      : occ['display_time']?.toString();

                  // Also pick up user_registration from the occurrence
                  if (matchedReg == null &&
                      occ['user_registration'] is Map<String, dynamic>) {
                    matchedReg = UserRegistrationInfo.fromJson(
                        occ['user_registration'] as Map<String, dynamic>);
                  }
                  break;
                }
              }
            }
            if (displayDate != null) break;
          }
        }
        // Fallback to first occurrence display values if no match
        if (displayDate == null) {
          for (final listKey in ['occurrences', 'upcoming_occurrences']) {
            if (rich[listKey] is List) {
              final occs = rich[listKey] as List<dynamic>;
              if (occs.isNotEmpty && occs.first is Map<String, dynamic>) {
                final first = occs.first as Map<String, dynamic>;
                final oid = first['occurrence_id']?.toString() ?? first['id']?.toString();
                if (oid != null && oid.isNotEmpty && (resolvedOccurrenceId.isEmpty || resolvedOccurrenceId == eventId)) {
                  resolvedOccurrenceId = oid;
                }
                final occStart = AppDateFormatter.parseEventDateTime(first['start_at'] ?? first['start_date']);
                final occEnd = AppDateFormatter.parseEventDateTime(first['end_at'] ?? first['end_date']);
                if (occStart != null) {
                  model = model.copyWith(
                    startAt: occStart,
                    endAt: occEnd ?? model.endAt,
                  );
                  displayDate = AppDateFormatter.format(occStart);
                } else {
                  displayDate = first['display_date']?.toString();
                }
                final formattedTime = AppDateFormatter.formatTimeRange(occStart ?? model.startAt, occEnd ?? model.endAt);
                displayTime = formattedTime.isNotEmpty
                    ? formattedTime
                    : first['display_time']?.toString();
                break;
              }
            }
          }
        }

        if ((resolvedOccurrenceId.isEmpty || resolvedOccurrenceId == eventId) &&
            model.occurrenceId.isNotEmpty &&
            model.occurrenceId != eventId) {
          resolvedOccurrenceId = model.occurrenceId;
        }

        return model.copyWith(
          occurrenceId: resolvedOccurrenceId.isNotEmpty ? resolvedOccurrenceId : model.occurrenceId,
          displayDate: displayDate ?? model.displayDate,
          displayTime: displayTime ?? model.displayTime,
          userRegistration: matchedReg ?? model.userRegistration,
        );
      }
    }

    // ── FALLBACK: public occurrence endpoint ──
    if (occResponse is Response) {
      final data = occResponse.data;
      if (data is Map<String, dynamic> &&
          data['data'] is Map<String, dynamic>) {
        final occData = data['data'] as Map<String, dynamic>;
        var model = EventModel.fromJson(occData);
        final occStart = AppDateFormatter.parseEventDateTime(occData['start_at'] ?? occData['start_date']);
        final occEnd = AppDateFormatter.parseEventDateTime(occData['end_at'] ?? occData['end_date']);
        final displayDate = occStart != null
            ? AppDateFormatter.format(occStart)
            : (occData['display_date']?.toString() ?? model.displayDate);
        final formattedTime = AppDateFormatter.formatTimeRange(occStart ?? model.startAt, occEnd ?? model.endAt);
        final displayTime = formattedTime.isNotEmpty
            ? formattedTime
            : (occData['display_time']?.toString() ?? model.displayTime);
        return model.copyWith(
          occurrenceId: occTrimmed.isNotEmpty ? occTrimmed : model.occurrenceId,
          displayDate: displayDate,
          displayTime: displayTime,
          userRegistration: matchedReg ?? model.userRegistration,
        );
      }
    }

    throw DioException(
      requestOptions:
          RequestOptions(path: ApiEndpoints.privateEventDetail(eventId)),
      error: 'Could not load event details.',
    );
  }

  Future<String> _resolveOccurrenceId(String eventId, String occurrenceId) async {
    final trimmed = occurrenceId.trim();
    if (trimmed.isNotEmpty && trimmed != eventId) {
      return trimmed;
    }
    try {
      final res = await dioClient.dio.get(ApiEndpoints.privateEventDetail(eventId));
      final resData = res.data;
      if (resData is Map<String, dynamic> && resData['data'] is Map<String, dynamic>) {
        final rich = resData['data'] as Map<String, dynamic>;
        for (final listKey in ['upcoming_occurrences', 'occurrences']) {
          if (rich[listKey] is List) {
            final occs = rich[listKey] as List<dynamic>;
            for (final occ in occs) {
              if (occ is Map<String, dynamic>) {
                final oid = occ['occurrence_id']?.toString() ?? occ['id']?.toString();
                if (oid != null && oid.trim().isNotEmpty && oid.trim() != eventId) {
                  return oid.trim();
                }
              }
            }
          }
        }
      }
    } catch (_) {}
    return trimmed;
  }

  @override
  Future<EventRegistrationModel> registerEvent({
    required String eventId,
    required String occurrenceId,
    String? couponCode,
    String? reason,
    String? categoryId,
  }) async {
    final effectiveOccurrenceId = await _resolveOccurrenceId(eventId, occurrenceId);
    final payload = <String, dynamic>{
      'source': 'app',
    };
    if (couponCode != null && couponCode.trim().isNotEmpty) {
      payload['coupon_code'] = couponCode.trim();
    }
    if (reason != null && reason.trim().isNotEmpty) {
      payload['reason'] = reason.trim();
    }
    if (categoryId != null && categoryId.trim().isNotEmpty) {
      payload['business_category_id'] = categoryId.trim();
      payload['category_id'] = categoryId.trim();
      payload['visitor_business_category_id'] = categoryId.trim();
    }

    try {
      final response = await dioClient.dio.post(
        ApiEndpoints.eventRegister(eventId, effectiveOccurrenceId),
        data: payload,
      );

      final data = response.data;
      if (data is Map<String, dynamic> && data['data'] is Map<String, dynamic>) {
        final regData = Map<String, dynamic>.from(data['data'] as Map<String, dynamic>);
        regData['event_id'] ??= eventId;
        regData['occurrence_id'] ??= effectiveOccurrenceId;
        return EventRegistrationModel.fromJson(regData);
      }
      final map = data is Map<String, dynamic> ? Map<String, dynamic>.from(data) : <String, dynamic>{};
      map['event_id'] ??= eventId;
      map['occurrence_id'] ??= effectiveOccurrenceId;
      return EventRegistrationModel.fromJson(map);
    } on DioException catch (e) {
      final resData = e.response?.data;
      final statusCode = e.response?.statusCode;

      if (statusCode == 403 || statusCode == 422) {
        // Fallback: Submit cross-circle registration request directly if supported
        try {
          final reqPayload = <String, dynamic>{
            'request_reason': reason != null && reason.trim().isNotEmpty
                ? reason.trim()
                : 'I want to attend this event as a cross-circle member.',
          };
          if (couponCode != null && couponCode.trim().isNotEmpty) {
            reqPayload['coupon_code'] = couponCode.trim();
          }
          if (categoryId != null && categoryId.trim().isNotEmpty) {
            reqPayload['business_category_id'] = categoryId.trim();
            reqPayload['category_id'] = categoryId.trim();
            reqPayload['visitor_business_category_id'] = categoryId.trim();
          }

          final reqResponse = await dioClient.dio.post(
            ApiEndpoints.eventRegistrationRequest(eventId, effectiveOccurrenceId),
            data: reqPayload,
          );
          final reqData = reqResponse.data;
          if (reqData is Map<String, dynamic> && reqData['data'] is Map<String, dynamic>) {
            final inner = Map<String, dynamic>.from(reqData['data'] as Map<String, dynamic>);
            inner['event_id'] ??= eventId;
            inner['occurrence_id'] ??= effectiveOccurrenceId;
            inner['status'] ??= 'pending_approval';
            return EventRegistrationModel.fromJson(inner);
          }
          return EventRegistrationModel(
            registrationId: reqData?['data']?['request_id']?.toString() ?? '',
            eventId: eventId,
            occurrenceId: effectiveOccurrenceId,
            status: 'pending_approval',
            eventTitle: reqData?['message']?.toString() ?? 'Registration request submitted for admin approval.',
          );
        } catch (_) {}

        if (resData is Map<String, dynamic>) {
          final inner = resData['data'] is Map<String, dynamic>
              ? resData['data']
              : (resData['errors'] is Map<String, dynamic> ? resData['errors'] : {});
          final reqStatus = inner['request_status']?.toString();
          final reqId = inner['request_id']?.toString() ?? '';
          final isRequestRequired = inner['request_required'] == true ||
              (resData['errors'] is Map && resData['errors']['request_required'] == true);
          final msg = resData['message']?.toString() ??
              'Registration request submitted for admin approval.';

          if (reqStatus == 'pending' ||
              reqStatus == 'not_requested' ||
              isRequestRequired ||
              resData['success'] == false) {
            return EventRegistrationModel(
              registrationId: reqId,
              eventId: eventId,
              occurrenceId: effectiveOccurrenceId,
              status: 'pending_approval',
              eventTitle: msg,
            );
          }
        }
      }
      rethrow;
    }
  }

  @override
  Future<EventRegistrationModel> registerVisitorEvent({
    required String eventId,
    required String occurrenceId,
    required Map<String, dynamic> visitorData,
    String? couponCode,
  }) async {
    final effectiveOccurrenceId = await _resolveOccurrenceId(eventId, occurrenceId);
    final payload = Map<String, dynamic>.from(visitorData);
    payload['source'] = 'app';
    if (couponCode != null && couponCode.trim().isNotEmpty) {
      payload['coupon_code'] = couponCode.trim();
    }

    try {
      final response = await dioClient.dio.post(
        ApiEndpoints.eventVisitorRegister(eventId, effectiveOccurrenceId),
        data: payload,
      );

      final data = response.data;
      if (data is Map<String, dynamic> && data['data'] is Map<String, dynamic>) {
        return EventRegistrationModel.fromJson(data['data'] as Map<String, dynamic>);
      }
      return EventRegistrationModel.fromJson(data is Map<String, dynamic> ? data : {});
    } on DioException catch (e) {
      final resData = e.response?.data;
      if (e.response?.statusCode == 403 && resData is Map<String, dynamic>) {
        final inner = resData['data'] is Map<String, dynamic>
            ? resData['data']
            : (resData['errors'] is Map<String, dynamic> ? resData['errors'] : {});
        final reqStatus = inner['request_status']?.toString();
        final reqId = inner['request_id']?.toString() ?? '';
        final msg = resData['message']?.toString();
        if (reqStatus == 'pending' || resData['success'] == false) {
          return EventRegistrationModel(
            registrationId: reqId,
            eventId: eventId,
            occurrenceId: effectiveOccurrenceId,
            status: 'pending_approval',
            eventTitle: msg,
          );
        }
      }
      rethrow;
    }
  }

  @override
  Future<EventRegistrationModel> registerVisitorEventAsUser({
    required String eventId,
    required String occurrenceId,
    String? couponCode,
  }) async {
    final effectiveOccurrenceId =
        await _resolveOccurrenceId(eventId, occurrenceId);
    final payload = <String, dynamic>{
      'source': 'app',
    };
    if (couponCode != null && couponCode.trim().isNotEmpty) {
      payload['coupon_code'] = couponCode.trim();
    }

    final response = await dioClient.dio.post(
      ApiEndpoints.eventVisitorRegisterAsUser(eventId, effectiveOccurrenceId),
      data: payload,
    );

    final data = response.data;
    if (data is Map<String, dynamic> && data['data'] is Map<String, dynamic>) {
      final regData =
          Map<String, dynamic>.from(data['data'] as Map<String, dynamic>);
      regData['event_id'] ??= eventId;
      regData['occurrence_id'] ??= effectiveOccurrenceId;
      return EventRegistrationModel.fromJson(regData);
    }
    final map = data is Map<String, dynamic>
        ? Map<String, dynamic>.from(data)
        : <String, dynamic>{};
    map['event_id'] ??= eventId;
    map['occurrence_id'] ??= effectiveOccurrenceId;
    return EventRegistrationModel.fromJson(map);
  }

  @override
  Future<EventRegistrationModel> checkPaymentStatus(String registrationId) async {
    final response = await dioClient.dio.get(
      ApiEndpoints.eventPaymentStatus(registrationId),
    );
    final data = response.data;
    if (data is Map<String, dynamic> && data['data'] is Map<String, dynamic>) {
      return EventRegistrationModel.fromJson(data['data'] as Map<String, dynamic>);
    }
    throw DioException(
      requestOptions: response.requestOptions,
      error: 'Invalid response format for payment status.',
    );
  }

  @override
  Future<EventRegistrationModel> verifyRazorpayPayment({
    required String registrationId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    final payload = <String, dynamic>{
      'razorpay_order_id': razorpayOrderId,
      'razorpay_payment_id': razorpayPaymentId,
      'razorpay_signature': razorpaySignature,
    };

    final response = await dioClient.dio.post(
      ApiEndpoints.eventRazorpayVerify(registrationId),
      data: payload,
    );

    final data = response.data;
    if (data is Map<String, dynamic> && data['data'] is Map<String, dynamic>) {
      final regData =
          Map<String, dynamic>.from(data['data'] as Map<String, dynamic>);
      return EventRegistrationModel.fromJson(regData);
    }
    final map = data is Map<String, dynamic>
        ? Map<String, dynamic>.from(data)
        : <String, dynamic>{};
    return EventRegistrationModel.fromJson(map);
  }

  @override
  Future<List<EventRegistrationModel>> getMyEventsWithQr() async {
    try {
      final response = await dioClient.dio.get(
        ApiEndpoints.myRegistrations,
      );
      final data = response.data;
      List<dynamic> items = [];
      if (data is Map<String, dynamic>) {
        final inner = data['data'];
        if (inner is Map<String, dynamic>) {
          items = (inner['items'] ?? inner['registrations'] ?? inner['data']) as List<dynamic>? ?? [];
        } else if (inner is List) {
          items = inner;
        }
      } else if (data is List) {
        items = data;
      }
      return items
          .whereType<Map<String, dynamic>>()
          .map((e) => EventRegistrationModel.fromJson(e))
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<UserRegistrationInfo>> fetchMyRegistrations() async {
    try {
      final response = await dioClient.dio.get(ApiEndpoints.myRegistrations);
      final data = response.data;
      List<dynamic> list = [];
      if (data is Map<String, dynamic>) {
        final inner = data['data'];
        if (inner is List) {
          list = inner;
        } else if (inner is Map<String, dynamic>) {
          list = (inner['items'] ?? inner['registrations'] ?? inner['data']) as List<dynamic>? ?? [];
        }
      } else if (data is List) {
        list = data;
      }
      return list
          .whereType<Map<String, dynamic>>()
          .map((e) => UserRegistrationInfo.fromJson(e))
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<UserRegistrationInfo>> fetchMyRegistrationRequests() async {
    try {
      final response = await dioClient.dio.get(ApiEndpoints.myRegistrationRequests);
      final data = response.data;
      List<dynamic> list = [];
      if (data is Map<String, dynamic>) {
        final inner = data['data'];
        if (inner is List) {
          list = inner;
        } else if (inner is Map<String, dynamic>) {
          list = (inner['items'] ?? inner['requests'] ?? inner['data']) as List<dynamic>? ?? [];
        }
      } else if (data is List) {
        list = data;
      }
      return list
          .whereType<Map<String, dynamic>>()
          .map((e) => UserRegistrationInfo.fromJson(e))
          .toList();
    } catch (_) {
      return [];
    }
  }
}
