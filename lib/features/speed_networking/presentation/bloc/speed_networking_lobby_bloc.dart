import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_active_speed_networking_event_usecase.dart';
import 'speed_networking_lobby_event.dart';
import 'speed_networking_lobby_state.dart';

class SpeedNetworkingLobbyBloc
    extends Bloc<SpeedNetworkingLobbyEvent, SpeedNetworkingLobbyState> {
  final GetActiveSpeedNetworkingEventUseCase getActiveEventUseCase;

  SpeedNetworkingLobbyBloc({
    required this.getActiveEventUseCase,
  }) : super(const SpeedNetworkingLobbyInitial()) {
    on<FetchActiveSpeedNetworkingEvent>(_onFetchActiveEvent);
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
}
