import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/get_store_membership_plans_usecase.dart';
import '../../../domain/usecases/get_store_membership_quote_usecase.dart';
import '../../../domain/usecases/get_store_membership_status_usecase.dart';
import '../../../domain/usecases/renew_store_membership_usecase.dart';
import 'store_membership_event.dart';
import 'store_membership_state.dart';

class StoreMembershipBloc
    extends Bloc<StoreMembershipEvent, StoreMembershipState> {
  final GetStoreMembershipStatusUseCase getStoreMembershipStatusUseCase;
  final GetStoreMembershipPlansUseCase getStoreMembershipPlansUseCase;
  final GetStoreMembershipQuoteUseCase getStoreMembershipQuoteUseCase;
  final RenewStoreMembershipUseCase renewStoreMembershipUseCase;

  StoreMembershipBloc({
    required this.getStoreMembershipStatusUseCase,
    required this.getStoreMembershipPlansUseCase,
    required this.getStoreMembershipQuoteUseCase,
    required this.renewStoreMembershipUseCase,
  }) : super(const StoreMembershipState()) {
    on<StoreMembershipFetchRequested>(_onFetch);
    on<StoreMembershipQuoteRequested>(_onQuote);
    on<StoreMembershipRenewRequested>(_onRenew);
    on<StoreMembershipResetRequested>(_onReset);
  }

  Future<void> _onFetch(
    StoreMembershipFetchRequested event,
    Emitter<StoreMembershipState> emit,
  ) async {
    emit(state.copyWith(status: StoreMembershipStatus.loading));
    try {
      final status = await getStoreMembershipStatusUseCase();
      final plans = await getStoreMembershipPlansUseCase();
      final selected = (event.preferredPlanId != null
              ? plans.where((p) => p.id == event.preferredPlanId).firstOrNull
              : null) ??
          (event.preferredDurationMonths != null
              ? plans.where((p) => p.durationMonths == event.preferredDurationMonths).firstOrNull
              : null) ??
          (event.preferredDurationMonths == null && plans.isNotEmpty ? plans.first : null);
      emit(state.copyWith(
        status: StoreMembershipStatus.success,
        membershipStatus: status,
        plans: plans,
        selectedPlan: selected,
      ));
      if (selected != null) {
        add(StoreMembershipQuoteRequested(selected.id));
      }
    } catch (e) {
      emit(state.copyWith(
        status: StoreMembershipStatus.failure,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  Future<void> _onQuote(
    StoreMembershipQuoteRequested event,
    Emitter<StoreMembershipState> emit,
  ) async {
    emit(state.copyWith(status: StoreMembershipStatus.quoting));
    try {
      final quote = await getStoreMembershipQuoteUseCase(event.planId);
      final plan = state.plans.cast().firstWhere(
            (p) => p.id == event.planId,
            orElse: () => null,
          );
      emit(state.copyWith(
        status: StoreMembershipStatus.success,
        selectedPlan: plan ?? state.selectedPlan,
        quote: quote,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: StoreMembershipStatus.failure,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  Future<void> _onRenew(
    StoreMembershipRenewRequested event,
    Emitter<StoreMembershipState> emit,
  ) async {
    emit(state.copyWith(status: StoreMembershipStatus.renewing));
    try {
      final result = await renewStoreMembershipUseCase(event.planId, event.coins);
      emit(state.copyWith(
        status: StoreMembershipStatus.renewed,
        renewResult: result,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: StoreMembershipStatus.failure,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  void _onReset(
    StoreMembershipResetRequested event,
    Emitter<StoreMembershipState> emit,
  ) {
    emit(const StoreMembershipState());
  }
}
