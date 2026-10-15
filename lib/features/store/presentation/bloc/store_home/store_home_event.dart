import 'package:equatable/equatable.dart';

abstract class StoreHomeEvent extends Equatable {
  const StoreHomeEvent();

  @override
  List<Object?> get props => [];
}

class StoreHomeFetchRequested extends StoreHomeEvent {
  const StoreHomeFetchRequested();
}

class StoreHomeRefreshRequested extends StoreHomeEvent {
  const StoreHomeRefreshRequested();
}
