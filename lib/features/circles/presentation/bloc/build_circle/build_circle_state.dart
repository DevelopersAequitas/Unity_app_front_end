import 'package:equatable/equatable.dart';
import '../../../domain/entities/user_circle_request_entity.dart';

enum BuildCircleStatus {
  initial,
  loading,
  submitting,
  success,
  updatingPeers,
  error,
}

class BuildCircleState extends Equatable {
  final BuildCircleStatus status;
  final UserCircleRequestConfigEntity? config;
  final List<UserCircleRequestEntity> myRequests;
  final UserCircleRequestEntity? activeRequest;
  final UserCircleRequestEntity? detailRequest;
  final String? errorMessage;
  final String? successMessage;
  final String? submittedRequestId;

  const BuildCircleState({
    this.status = BuildCircleStatus.initial,
    this.config,
    this.myRequests = const [],
    this.activeRequest,
    this.detailRequest,
    this.errorMessage,
    this.successMessage,
    this.submittedRequestId,
  });

  BuildCircleState copyWith({
    BuildCircleStatus? status,
    UserCircleRequestConfigEntity? config,
    List<UserCircleRequestEntity>? myRequests,
    UserCircleRequestEntity? activeRequest,
    UserCircleRequestEntity? detailRequest,
    String? errorMessage,
    String? successMessage,
    String? submittedRequestId,
    bool clearActiveRequest = false,
    bool clearDetail = false,
    bool clearError = false,
    bool clearSuccess = false,
    bool clearSubmittedRequestId = false,
  }) {
    return BuildCircleState(
      status: status ?? this.status,
      config: config ?? this.config,
      myRequests: myRequests ?? this.myRequests,
      activeRequest:
          clearActiveRequest ? null : (activeRequest ?? this.activeRequest),
      detailRequest:
          clearDetail ? null : (detailRequest ?? this.detailRequest),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
      submittedRequestId: clearSubmittedRequestId
          ? null
          : (submittedRequestId ?? this.submittedRequestId),
    );
  }

  @override
  List<Object?> get props => [
        status,
        config,
        myRequests,
        activeRequest,
        detailRequest,
        errorMessage,
        successMessage,
        submittedRequestId,
      ];
}
