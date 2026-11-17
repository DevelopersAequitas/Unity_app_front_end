import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_active_speed_networking_event_usecase.dart';
import '../../domain/usecases/get_speed_networking_event_details_usecase.dart';
import 'speed_networking_lobby_event.dart';
import 'speed_networking_lobby_state.dart';

class SpeedNetworkingLobbyBloc
    extends Bloc<SpeedNetworkingLobbyEvent, SpeedNetworkingLobbyState> {
  final GetActiveSpeedNetworkingEventUseCase getActiveEventUseCase;
  final GetSpeedNetworkingEventDetailsUseCase getEventDetailsUseCase;

  SpeedNetworkingLobbyBloc({
    required this.getActiveEventUseCase,
    required this.getEventDetailsUseCase,
  }) : super(const SpeedNetworkingLobbyInitial()) {
    on<FetchActiveSpeedNetworkingEvent>(_onFetchActiveEvent);
    on<FetchSpeedNetworkingEventDetails>(_onFetchEventDetails);
  }

  Future<void> _onFetchActiveEvent(
    FetchActiveSpeedNetworkingEvent event,
    Emitter<SpeedNetworkingLobbyState> emit,
  ) async {
    emit(const SpeedNetworkingLobbyLoading());
    try {
      final activeEvent = await getActiveEventUseCase();
      emit(SpeedNetworkingLobbyLoaded(activeEvent));
    } catch (e) {
      emit(SpeedNetworkingLobbyError(e.toString()));
    }
  }

  Future<void> _onFetchEventDetails(
    FetchSpeedNetworkingEventDetails event,
    Emitter<SpeedNetworkingLobbyState> emit,
  ) async {
    emit(const SpeedNetworkingLobbyLoading());
    final requestedId = event.eventId.trim();
    try {
      final detail = await getEventDetailsUseCase(requestedId);
      if (detail != null) {
        emit(SpeedNetworkingLobbyLoaded(detail));
        return;
      }
      final activeEvent = await getActiveEventUseCase();
      if (activeEvent != null &&
          (requestedId.isEmpty || activeEvent.id == requestedId)) {
        emit(SpeedNetworkingLobbyLoaded(activeEvent));
      } else {
        emit(const SpeedNetworkingLobbyLoaded(null));
      }
    } catch (e) {
      try {
        final activeEvent = await getActiveEventUseCase();
        if (activeEvent != null &&
            (requestedId.isEmpty || activeEvent.id == requestedId)) {
          emit(SpeedNetworkingLobbyLoaded(activeEvent));
          return;
        }
      } catch (_) {}
      emit(SpeedNetworkingLobbyError(e.toString()));
    }
  }
}
