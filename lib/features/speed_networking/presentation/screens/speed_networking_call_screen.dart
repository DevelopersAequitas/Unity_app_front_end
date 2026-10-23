import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/services/agora_rtc_service.dart';
import '../../../../core/services/razorpay_service.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../bloc/speed_networking_bloc.dart';
import '../bloc/speed_networking_event.dart';
import '../bloc/speed_networking_state.dart';
import '../widgets/speed_networking_active_viewport.dart';
import '../widgets/speed_networking_call_loading_view.dart';
import '../widgets/speed_networking_completed_view.dart';
import '../widgets/speed_networking_leave_sheet.dart';
import '../widgets/speed_networking_payment_pending_view.dart';
import '../widgets/speed_networking_restricted_view.dart';
import '../widgets/speed_networking_waiting_view.dart';

class SpeedNetworkingCallScreen extends StatelessWidget {
  final String eventId;
  final String eventTitle;

  const SpeedNetworkingCallScreen({
    super.key,
    required this.eventId,
    required this.eventTitle,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AppDependencies.speedNetworkingBloc
        ..add(JoinSpeedNetworkingSession(eventId)),
      child: _SpeedNetworkingCallView(
        eventId: eventId,
        agoraService: AppDependencies.instance.agoraRtcService,
      ),
    );
  }
}

class _SpeedNetworkingCallView extends StatelessWidget {
  final String eventId;
  final AgoraRtcService agoraService;

  const _SpeedNetworkingCallView({
    required this.eventId,
    required this.agoraService,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave(context);
      },
      child: Scaffold(
        backgroundColor: AppColor.darkBackground,
        body: SafeArea(
          top: false,
          bottom: false,
          child: BlocConsumer<SpeedNetworkingBloc, SpeedNetworkingState>(
            listener: (context, state) {
              if (state is SpeedNetworkingPaymentRequired) {
                _triggerPayment(context, state);
              }
            },
            builder: (context, state) {
              if (state is SpeedNetworkingLoading) {
                return SpeedNetworkingCallLoadingView(message: state.message);
              }
              if (state is SpeedNetworkingPaymentRequired) {
                return SpeedNetworkingPaymentPendingView(
                  message: state.message,
                  onRetryPayment: () => _triggerPayment(context, state),
                  onCancel: () => Navigator.of(context).pop(),
                );
              }
              if (state is SpeedNetworkingAccessRestricted) {
                return SpeedNetworkingRestrictedView(
                  message: state.message,
                  isCircleRestricted: state.isCircleRestricted,
                  onBack: () => Navigator.of(context).pop(),
                );
              }
              if (state is SpeedNetworkingWaitingRoom) {
                return SpeedNetworkingWaitingView(
                  attendeesCount: state.activeAttendeesCount,
                  message: state.message,
                  onLeave: () => _confirmLeave(context),
                );
              }
              if (state is SpeedNetworkingInCall) {
                return SpeedNetworkingActiveViewport(
                  state: state,
                  agoraService: agoraService,
                  onToggleMic: () => context.read<SpeedNetworkingBloc>().add(const ToggleMicrophone()),
                  onToggleVideo: () => context.read<SpeedNetworkingBloc>().add(const ToggleVideoCamera()),
                  onSwitchCamera: () => context.read<SpeedNetworkingBloc>().add(const SwitchCameraDevice()),
                  onNextPeer: () => context.read<SpeedNetworkingBloc>().add(const NextMatchRequested()),
                  onLeave: () => _confirmLeave(context),
                );
              }
              if (state is SpeedNetworkingCompleted) {
                return SpeedNetworkingCompletedView(
                  message: state.message,
                  roundsCompleted: state.roundsCompleted,
                  onExit: () => Navigator.of(context).pop(),
                );
              }
              if (state is SpeedNetworkingError) {
                return AppErrorView(
                  title: 'Connection Error',
                  message: state.message.contains('MissingPluginException')
                      ? 'The live video plugin requires a full app rebuild. Please stop the app and run it again (flutter run).'
                      : state.message,
                  onRetry: () => context.read<SpeedNetworkingBloc>().add(JoinSpeedNetworkingSession(eventId)),
                  screenName: 'SpeedNetworkingCall',
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  void _triggerPayment(BuildContext context, SpeedNetworkingPaymentRequired state) {
    final p = state.razorpayPayload;
    final orderId = p['order_id']?.toString() ?? '';
    final prefill = p['prefill'] is Map ? (p['prefill'] as Map) : null;

    RazorpayService.instance.openCheckout(
      key: p['key']?.toString() ?? '',
      amount: (p['amount'] as num?) ?? 0,
      name: p['name']?.toString() ?? 'Speed Networking',
      description: p['description']?.toString() ?? 'Session Entry Fee',
      orderId: orderId,
      prefillName: prefill?['name']?.toString(),
      prefillEmail: prefill?['email']?.toString(),
      prefillContact: prefill?['contact']?.toString(),
      onSuccess: (resp) {
        if (!context.mounted) return;
        context.read<SpeedNetworkingBloc>().add(
          VerifyPaymentAndJoin(
            eventId: state.eventId,
            orderId: resp.orderId ?? orderId,
            paymentId: resp.paymentId ?? '',
            signature: resp.signature ?? '',
          ),
        );
      },
      onError: (resp) {
        if (!context.mounted) return;
        AppSnackBar.showError(
          context,
          resp.message ?? 'Payment cancelled or failed. Please try again.',
        );
      },
    );
  }

  void _confirmLeave(BuildContext context) {
    SpeedNetworkingLeaveBottomSheet.show(context).then((confirmed) {
      if (confirmed == true && context.mounted) {
        context.read<SpeedNetworkingBloc>().add(const LeaveSpeedNetworkingSession());
        Navigator.of(context).pop();
      }
    });
  }
}
