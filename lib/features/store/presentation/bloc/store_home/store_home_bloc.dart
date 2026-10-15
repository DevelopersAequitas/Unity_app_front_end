import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/get_store_home_data_usecase.dart';
import 'store_home_event.dart';
import 'store_home_state.dart';

class StoreHomeBloc extends Bloc<StoreHomeEvent, StoreHomeState> {
  final GetStoreHomeDataUseCase getStoreHomeDataUseCase;

  StoreHomeBloc({required this.getStoreHomeDataUseCase})
      : super(const StoreHomeState()) {
    on<StoreHomeFetchRequested>(_onFetchRequested);
    on<StoreHomeRefreshRequested>(_onRefreshRequested);
  }

  Future<void> _onFetchRequested(
    StoreHomeFetchRequested event,
    Emitter<StoreHomeState> emit,
  ) async {
    emit(state.copyWith(status: StoreHomeStatus.loading));
    try {
      final homeData = await getStoreHomeDataUseCase();
      emit(state.copyWith(
        status: StoreHomeStatus.success,
        data: homeData,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: StoreHomeStatus.failure,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  Future<void> _onRefreshRequested(
    StoreHomeRefreshRequested event,
    Emitter<StoreHomeState> emit,
  ) async {
    try {
      final homeData = await getStoreHomeDataUseCase();
      emit(state.copyWith(
        status: StoreHomeStatus.success,
        data: homeData,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: StoreHomeStatus.failure,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }
}
