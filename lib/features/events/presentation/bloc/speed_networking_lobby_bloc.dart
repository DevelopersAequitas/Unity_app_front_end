import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories_impl/speed_networking_repository_impl.dart';
import '../../domain/repositories/speed_networking_repository.dart';
import '../../domain/usecases/get_active_speed_networking_event_usecase.dart';
import 'speed_networking_lobby_event.dart';
import 'speed_networking_lobby_state.dart';

class SpeedNetworkingLobbyBloc
    extends Bloc<SpeedNetworkingLobbyEvent, SpeedNetworkingLobbyState> {
  final GetActiveSpeedNetworkingEventUseCase getActiveEventUseCase;

  SpeedNetworkingLobbyBloc({required this.getActiveEventUseCase})
      : super(const SpeedNetworkingLobbyInitial()) {
    on<FetchActiveSpeedNetworkingEvent>(_onFetchActiveEvent);
  }

  factory SpeedNetworkingLobbyBloc.create({
    SpeedNetworkingRepository? repository,
  }) {
    final repo = repository ?? SpeedNetworkingRepositoryImpl();
    return SpeedNetworkingLobbyBloc(
      getActiveEventUseCase: GetActiveSpeedNetworkingEventUseCase(repo),
    );
  }

  Future<void> _onFetchActiveEvent(
    FetchActiveSpeedNetworkingEvent event,
    Emitter<SpeedNetworkingLobbyState> emit,
  ) async {
    emit(const SpeedNetworkingLobbyLoading());
    try {
      final activeEvent = await getActiveEventUseCase();
      if (activeEvent != null) {
        emit(SpeedNetworkingLobbyLoaded(activeEvent));
      } else {
        emit(const SpeedNetworkingLobbyEmpty());
      }
    } catch (e) {
      emit(SpeedNetworkingLobbyError('Failed to load active event: $e'));
    }
  }
}
