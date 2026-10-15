import 'package:equatable/equatable.dart';
import '../../../domain/entities/store_membership_entity.dart';

enum StoreMembershipStatus { initial, loading, success, quoting, renewing, renewed, failure }

class StoreMembershipState extends Equatable {
  final StoreMembershipStatus status;
  final StoreMembershipStatusEntity? membershipStatus;
  final List<StoreMembershipPlanEntity> plans;
  final StoreMembershipPlanEntity? selectedPlan;
  final StoreMembershipQuoteEntity? quote;
  final StoreMembershipRenewResultEntity? renewResult;
  final String? errorMessage;

  const StoreMembershipState({
    this.status = StoreMembershipStatus.initial,
    this.membershipStatus,
    this.plans = const [],
    this.selectedPlan,
    this.quote,
    this.renewResult,
    this.errorMessage,
  });

  bool get isLoading => status == StoreMembershipStatus.loading;
  bool get isRenewing => status == StoreMembershipStatus.renewing;
  bool get isRenewed => status == StoreMembershipStatus.renewed;

  StoreMembershipState copyWith({
    StoreMembershipStatus? status,
    StoreMembershipStatusEntity? membershipStatus,
    List<StoreMembershipPlanEntity>? plans,
    StoreMembershipPlanEntity? selectedPlan,
    StoreMembershipQuoteEntity? quote,
    StoreMembershipRenewResultEntity? renewResult,
    String? errorMessage,
  }) {
    return StoreMembershipState(
      status: status ?? this.status,
      membershipStatus: membershipStatus ?? this.membershipStatus,
      plans: plans ?? this.plans,
      selectedPlan: selectedPlan ?? this.selectedPlan,
      quote: quote ?? this.quote,
      renewResult: renewResult ?? this.renewResult,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        membershipStatus,
        plans,
        selectedPlan,
        quote,
        renewResult,
        errorMessage,
      ];
}
