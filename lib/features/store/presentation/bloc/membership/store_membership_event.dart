import 'package:equatable/equatable.dart';

abstract class StoreMembershipEvent extends Equatable {
  const StoreMembershipEvent();

  @override
  List<Object?> get props => [];
}

class StoreMembershipFetchRequested extends StoreMembershipEvent {
  final String? preferredPlanId;
  final int? preferredDurationMonths;

  const StoreMembershipFetchRequested({
    this.preferredPlanId,
    this.preferredDurationMonths,
  });

  @override
  List<Object?> get props => [preferredPlanId, preferredDurationMonths];
}

class StoreMembershipQuoteRequested extends StoreMembershipEvent {
  final String planId;

  const StoreMembershipQuoteRequested(this.planId);

  @override
  List<Object?> get props => [planId];
}

class StoreMembershipRenewRequested extends StoreMembershipEvent {
  final String planId;
  final int? coins;

  const StoreMembershipRenewRequested(this.planId, {this.coins});

  @override
  List<Object?> get props => [planId, coins];
}

class StoreMembershipResetRequested extends StoreMembershipEvent {
  const StoreMembershipResetRequested();
}
