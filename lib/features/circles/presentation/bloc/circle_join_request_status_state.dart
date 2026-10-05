import 'package:equatable/equatable.dart';
import '../../domain/entities/circle_join_request_entity.dart';
import '../../domain/entities/circle_payment_order_entity.dart';

enum CircleJoinRequestStatusStateStatus {
  initial,
  loading,
  success,
  cancelling,
  cancelled,
  error
}

class CircleJoinRequestStatusState extends Equatable {
  final CircleJoinRequestStatusStateStatus status;
  final CircleJoinRequestEntity? request;
  final CirclePaymentOrderEntity? paymentOrder;
  final bool isGeneratingCheckout;
  final String? paymentLaunchUrl;
  final String? errorMessage;

  const CircleJoinRequestStatusState({
    this.status = CircleJoinRequestStatusStateStatus.initial,
    this.request,
    this.paymentOrder,
    this.isGeneratingCheckout = false,
    this.paymentLaunchUrl,
    this.errorMessage,
  });

  CircleJoinRequestStatusState copyWith({
    CircleJoinRequestStatusStateStatus? status,
    CircleJoinRequestEntity? request,
    CirclePaymentOrderEntity? paymentOrder,
    bool clearPaymentOrder = false,
    bool? isGeneratingCheckout,
    String? paymentLaunchUrl,
    bool clearPaymentLaunchUrl = false,
    String? errorMessage,
  }) {
    return CircleJoinRequestStatusState(
      status: status ?? this.status,
      request: request ?? this.request,
      paymentOrder: clearPaymentOrder ? null : (paymentOrder ?? this.paymentOrder),
      isGeneratingCheckout: isGeneratingCheckout ?? this.isGeneratingCheckout,
      paymentLaunchUrl: clearPaymentLaunchUrl
          ? null
          : (paymentLaunchUrl ?? this.paymentLaunchUrl),
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        request,
        paymentOrder,
        isGeneratingCheckout,
        paymentLaunchUrl,
        errorMessage,
      ];
}

