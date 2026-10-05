import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_error_handler.dart';
import '../../domain/entities/event_registration_entity.dart';
import '../../domain/usecases/check_payment_status_usecase.dart';
import '../../domain/usecases/get_event_detail_usecase.dart';
import '../../domain/usecases/register_event_usecase.dart';
import '../../domain/usecases/register_visitor_event_usecase.dart';
import '../../domain/usecases/register_visitor_event_as_user_usecase.dart';
import '../../domain/usecases/verify_event_payment_usecase.dart';
import 'event_detail_event.dart';
import 'event_detail_state.dart';

class EventDetailBloc extends Bloc<EventDetailEvent, EventDetailState> {
  final GetEventDetailUseCase getEventDetailUseCase;
  final RegisterEventUseCase registerEventUseCase;
  final RegisterVisitorEventUseCase registerVisitorEventUseCase;
  final RegisterVisitorEventAsUserUseCase registerVisitorEventAsUserUseCase;
  final VerifyEventPaymentUseCase verifyEventPaymentUseCase;
  final CheckPaymentStatusUseCase checkPaymentStatusUseCase;

  EventDetailBloc({
    required this.getEventDetailUseCase,
    required this.registerEventUseCase,
    required this.registerVisitorEventUseCase,
    required this.registerVisitorEventAsUserUseCase,
    required this.verifyEventPaymentUseCase,
    required this.checkPaymentStatusUseCase,
  }) : super(const EventDetailState()) {
    on<LoadEventDetailEvent>(_onLoadDetail);
    on<AttendEventEvent>(_onAttendEvent);
    on<RegisterVisitorEventEvent>(_onRegisterVisitor);
    on<RegisterVisitorEventAsUserEvent>(_onRegisterVisitorAsUser);
    on<VerifyEventPaymentEvent>(_onVerifyPayment);
    on<PollPaymentStatusEvent>(_onPollPaymentStatus);
  }

  String _resolveOccId(String occId, String eventId) {
    final trimmed = occId.trim();
    if (trimmed.isNotEmpty && trimmed != eventId) return trimmed;
    final stateOcc = state.event?.occurrenceId.trim() ?? '';
    return (stateOcc.isNotEmpty && stateOcc != eventId) ? stateOcc : trimmed;
  }

  void _emitRegistrationResult(
    EventRegistrationEntity reg,
    Emitter<EventDetailState> emit,
  ) {
    final isPaid = reg.paymentRequired &&
        (reg.razorpayPayload != null || reg.paymentUrl != null);
    final isPending = reg.isPendingApproval;
    emit(state.copyWith(
      status: isPaid
          ? EventDetailStatus.paymentRequired
          : (isPending
              ? EventDetailStatus.success
              : EventDetailStatus.registered),
      registration: reg,
      successMessage: isPaid
          ? 'Please complete payment'
          : (isPending
              ? (reg.eventTitle ?? 'Registration request submitted.')
              : 'Registration confirmed!'),
    ));
  }

  Future<void> _onLoadDetail(
    LoadEventDetailEvent event,
    Emitter<EventDetailState> emit,
  ) async {
    final isDiff = state.event?.eventId != event.eventId ||
        state.event?.occurrenceId != event.occurrenceId ||
        (state.registration != null &&
            state.registration?.occurrenceId != event.occurrenceId);
    if (!event.isRefresh) {
      emit(state.copyWith(
        status: EventDetailStatus.loading,
        clearRegistration: isDiff,
      ));
    }
    try {
      final detail = await getEventDetailUseCase(
        eventId: event.eventId,
        occurrenceId: event.occurrenceId,
      );
      emit(state.copyWith(
        status: EventDetailStatus.success,
        event: detail,
        clearRegistration: isDiff,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: EventDetailStatus.failure,
        errorMessage: AppErrorHandler.toUserFriendlyMessage(e),
      ));
    }
  }

  Future<void> _onAttendEvent(
    AttendEventEvent event,
    Emitter<EventDetailState> emit,
  ) async {
    emit(state.copyWith(status: EventDetailStatus.registering));
    try {
      final occId = _resolveOccId(event.occurrenceId, event.eventId);
      final reg = await registerEventUseCase(
        eventId: event.eventId,
        occurrenceId: occId,
        couponCode: event.couponCode,
        reason: event.reason,
        categoryId: event.categoryId,
      );
      _emitRegistrationResult(reg, emit);
    } catch (e) {
      emit(state.copyWith(
        status: EventDetailStatus.failure,
        errorMessage: AppErrorHandler.toUserFriendlyMessage(e),
      ));
    }
  }

  Future<void> _onRegisterVisitor(
    RegisterVisitorEventEvent event,
    Emitter<EventDetailState> emit,
  ) async {
    emit(state.copyWith(status: EventDetailStatus.registering));
    try {
      final occId = _resolveOccId(event.occurrenceId, event.eventId);
      final reg = await registerVisitorEventUseCase(
        eventId: event.eventId,
        occurrenceId: occId,
        visitorData: event.visitorData,
        couponCode: event.couponCode,
      );
      _emitRegistrationResult(reg, emit);
    } catch (e) {
      emit(state.copyWith(
        status: EventDetailStatus.failure,
        errorMessage: AppErrorHandler.toUserFriendlyMessage(e),
      ));
    }
  }

  Future<void> _onRegisterVisitorAsUser(
    RegisterVisitorEventAsUserEvent event,
    Emitter<EventDetailState> emit,
  ) async {
    emit(state.copyWith(status: EventDetailStatus.registering));
    try {
      final occId = _resolveOccId(event.occurrenceId, event.eventId);
      final reg = await registerVisitorEventAsUserUseCase(
        eventId: event.eventId,
        occurrenceId: occId,
        couponCode: event.couponCode,
      );
      _emitRegistrationResult(reg, emit);
    } catch (e) {
      emit(state.copyWith(
        status: EventDetailStatus.failure,
        errorMessage: AppErrorHandler.toUserFriendlyMessage(e),
      ));
    }
  }

  Future<void> _onVerifyPayment(
    VerifyEventPaymentEvent event,
    Emitter<EventDetailState> emit,
  ) async {
    emit(state.copyWith(status: EventDetailStatus.registering));
    try {
      final reg = await verifyEventPaymentUseCase(
        registrationId: event.registrationId,
        razorpayOrderId: event.orderId,
        razorpayPaymentId: event.paymentId,
        razorpaySignature: event.signature,
      );
      emit(state.copyWith(
        status: EventDetailStatus.registered,
        registration: reg,
        successMessage: 'Payment verified! Attendance confirmed.',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: EventDetailStatus.failure,
        errorMessage: AppErrorHandler.toUserFriendlyMessage(e),
      ));
    }
  }

  Future<void> _onPollPaymentStatus(
    PollPaymentStatusEvent event,
    Emitter<EventDetailState> emit,
  ) async {
    try {
      final updated = await checkPaymentStatusUseCase(event.registrationId);
      if (updated.isConfirmed) {
        emit(state.copyWith(
          status: EventDetailStatus.registered,
          registration: updated,
          successMessage: 'Payment verified! Attendance confirmed.',
        ));
      } else {
        emit(state.copyWith(registration: updated));
      }
    } catch (_) {}
  }
}
