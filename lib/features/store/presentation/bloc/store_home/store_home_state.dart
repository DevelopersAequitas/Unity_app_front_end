import 'package:equatable/equatable.dart';
import '../../../domain/entities/store_home_data_entity.dart';

enum StoreHomeStatus { initial, loading, success, failure }

class StoreHomeState extends Equatable {
  final StoreHomeStatus status;
  final StoreHomeDataEntity? data;
  final String? errorMessage;

  const StoreHomeState({
    this.status = StoreHomeStatus.initial,
    this.data,
    this.errorMessage,
  });

  StoreHomeState copyWith({
    StoreHomeStatus? status,
    StoreHomeDataEntity? data,
    String? errorMessage,
  }) {
    return StoreHomeState(
      status: status ?? this.status,
      data: data ?? this.data,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, data, errorMessage];
}
