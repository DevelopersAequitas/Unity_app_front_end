import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/services/agora_rtc_service.dart';
import '../../../../core/services/razorpay_service.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/gst_prompt_sheet.dart';
import 'package:unity_app/features/profile/presentation/bloc/profile_bloc.dart';
import '../bloc/speed_networking_bloc.dart';
import '../bloc/speed_networking_event.dart';
import '../bloc/speed_networking_state.dart';
import '../widgets/speed_networking_active_viewport.dart';
import '../widgets/speed_networking_blocked_peers_sheet.dart';
import '../widgets/speed_networking_call_loading_view.dart';
import '../widgets/speed_networking_completed_view.dart';
// import '../widgets/speed_networking_break_view.dart';
import '../widgets/speed_networking_leave_sheet.dart';
import '../widgets/speed_networking_match_preview_view.dart';
import '../widgets/speed_networking_payment_pending_view.dart';
import '../widgets/speed_networking_restricted_view.dart';
import '../widgets/speed_networking_round_finished_view.dart';
import '../widgets/speed_networking_waiting_view.dart';

class SpeedNetworkingCallScreen extends StatefulWidget {
  final String eventId;
  final String eventTitle;

  const SpeedNetworkingCallScreen({
    super.key,
    required this.eventId,
    required this.eventTitle,
  });

  @override
  State<SpeedNetworkingCallScreen> createState() =>
      _SpeedNetworkingCallScreenState();
}

class _SpeedNetworkingCallScreenState extends State<SpeedNetworkingCallScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _keepScreenAwake(true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _keepScreenAwake(true);
    }
  }

  Future<void> _keepScreenAwake(bool enable) async {
    try {
      if (enable) {
        await WakelockPlus.enable();
      } else {
        await WakelockPlus.disable();
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _keepScreenAwake(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          AppDependencies.speedNetworkingBloc
            ..add(JoinSpeedNetworkingSession(widget.eventId)),
      child: _SpeedNetworkingCallView(
        eventId: widget.eventId,
        eventTitle: widget.eventTitle,
        agoraService: AppDependencies.instance.agoraRtcService,
      ),
    );
  }
}

class _SpeedNetworkingCallView extends StatelessWidget {
  final String eventId;
  final String eventTitle;
  final AgoraRtcService agoraService;

  const _SpeedNetworkingCallView({
    required this.eventId,
    required this.eventTitle,
    required this.agoraService,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          final currentState = context.read<SpeedNetworkingBloc>().state;
          if (currentState is SpeedNetworkingCompleted) {
            Navigator.of(context).pop();
            return;
          }
          _confirmLeave(context);
        }
      },
      child: Scaffold(
        backgroundColor: AppColor.darkBackground,
        body: SafeArea(
          top: false,
          bottom: false,
          child: BlocConsumer<SpeedNetworkingBloc, SpeedNetworkingState>(
            listener: (context, state) {
              try {
                WakelockPlus.enable();
              } catch (_) {}
              if (state is SpeedNetworkingPaymentRequired) {
                _triggerPayment(context, state);
              }
              if (state is SpeedNetworkingLoading &&
                  state.message.contains('skipped')) {
                AppSnackBar.showInfo(context, state.message);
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
                  onOpenBlockedPeers: () => _openBlockedPeers(context),
                  onLeave: () => _confirmLeave(context),
                );
              }
              if (state is SpeedNetworkingMatchPreview) {
                return SpeedNetworkingMatchPreviewView(
                  peer: state.peer,
                  secondsRemaining: state.secondsRemaining,
                  isAcceptedByMe: state.isAcceptedByMe,
                  peerAccepted: state.peerAccepted,
                  onAccept: () => context.read<SpeedNetworkingBloc>().add(
                    const AcceptMatchedPeer(),
                  ),
                  onDecline: () => context.read<SpeedNetworkingBloc>().add(
                    const DeclineMatchedPeer(),
                  ),
                  onBlock: () {
                    context.read<SpeedNetworkingBloc>().add(
                      BlockAndSkipPeer(peer: state.peer),
                    );
                    AppSnackBar.showSuccess(
                      context,
                      '${state.peer.name} blocked for Speed Collaboration events.',
                    );
                  },
                  onOpenBlockedPeers: () => _openBlockedPeers(context),
                  onLeave: () => _confirmLeave(context),
                );
              }
              if (state is SpeedNetworkingInCall) {
                return SpeedNetworkingActiveViewport(
                  state: state,
                  agoraService: agoraService,
                  onToggleMic: () => context.read<SpeedNetworkingBloc>().add(
                    const ToggleMicrophone(),
                  ),
                  onToggleVideo: () => context.read<SpeedNetworkingBloc>().add(
                    const ToggleVideoCamera(),
                  ),
                  onSwitchCamera: () => context.read<SpeedNetworkingBloc>().add(
                    const SwitchCameraDevice(),
                  ),
                  onNextPeer: () => context.read<SpeedNetworkingBloc>().add(
                    const RoundEnded(),
                  ),
                  onLeave: () => _confirmLeave(context),
                );
              }
              if (state is SpeedNetworkingRoundFinished) {
                return SpeedNetworkingRoundFinishedView(
                  lastMetPeer: state.lastMetPeer,
                  currentRound: state.currentRound,
                  totalRounds: state.totalRounds,
                  onFindNextMatch: () => context
                      .read<SpeedNetworkingBloc>()
                      .add(const NextMatchRequested()),
                  onTakeBreak: (mins) => context
                      .read<SpeedNetworkingBloc>()
                      .add(StartBreak(durationMinutes: mins)),
                  onLeave: () => _confirmLeave(context),
                );
              }
              /* Commented out break flow for now
              if (state is SpeedNetworkingOnBreak) {
                return SpeedNetworkingBreakView(
                  secondsRemaining: state.secondsRemaining,
                  totalDurationSeconds: state.totalDurationSeconds,
                  incomingPeer: state.incomingPeer,
                  onResumeEarly: () => context.read<SpeedNetworkingBloc>().add(
                    const EndBreakEarly(),
                  ),
                  onAcceptIncoming: () => context
                      .read<SpeedNetworkingBloc>()
                      .add(const AcceptIncomingMatch()),
                  onDeclineIncoming: () => context
                      .read<SpeedNetworkingBloc>()
                      .add(const DeclineIncomingMatch()),
                  onLeave: () => _confirmLeave(context),
                );
              }
              */
              if (state is SpeedNetworkingOnBreak) {
                return SpeedNetworkingWaitingView(
                  attendeesCount: 0,
                  message: 'Waiting for next available peer...',
                  onOpenBlockedPeers: () => _openBlockedPeers(context),
                  onLeave: () => _confirmLeave(context),
                );
              }
              if (state is SpeedNetworkingCompleted) {
                return SpeedNetworkingCompletedView(
                  eventId: state.eventId.isNotEmpty ? state.eventId : eventId,
                  eventTitle: eventTitle,
                  message: state.message,
                  roundsCompleted: state.roundsCompleted,
                  interactedPeers: state.interactedPeers,
                  onExit: () => Navigator.of(context).pop(),
                );
              }
              if (state is SpeedNetworkingError) {
                return AppErrorView(
                  isDark: true,
                  title: 'Connection Error',
                  message: state.message.contains('MissingPluginException')
                      ? 'The live video plugin requires a full app rebuild. Please stop the app and run it again (flutter run).'
                      : state.message,
                  onRetry: () => context.read<SpeedNetworkingBloc>().add(
                    JoinSpeedNetworkingSession(eventId),
                  ),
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

  void _triggerPayment(
    BuildContext context,
    SpeedNetworkingPaymentRequired state,
  ) {
    final p = state.razorpayPayload;
    final orderId = p['order_id']?.toString() ?? '';
    final key = p['key_id']?.toString() ?? p['key']?.toString() ?? '';
    final amount = (p['amount'] as num?) ?? 0;

    GstPromptSheet.ensureGstNumber(
      context,
      amount: amount > 0 ? amount : null,
      onProceed: (_) {
        if (!context.mounted) return;
        final profile = context.read<ProfileBloc>().state.profile;
        final prefill = p['prefill'] is Map ? (p['prefill'] as Map) : null;

        RazorpayService.instance.openCheckout(
          key: key,
          amount: amount,
          name: p['name']?.toString() ?? 'Peers Global Unity',
          description:
              p['description']?.toString() ??
              'Speed Collaboration Event Fee - $eventTitle',
          orderId: orderId,
          prefillName: prefill?['name']?.toString() ?? profile?.displayName,
          prefillEmail: prefill?['email']?.toString() ?? profile?.email,
          prefillContact: prefill?['contact']?.toString() ?? profile?.phone,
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
      },
    );
  }

  Future<void> _openBlockedPeers(BuildContext context) async {
    await SpeedNetworkingBlockedPeersSheet.show(
      context,
      onPeerUnblocked: (peerId) {
        if (context.mounted) {
          context.read<SpeedNetworkingBloc>().add(
            UnblockPeerFromMatching(peerId),
          );
        }
      },
    );
    if (context.mounted) {
      context.read<SpeedNetworkingBloc>().add(const SyncBlockedPeers());
    }
  }

  void _confirmLeave(BuildContext context) {
    SpeedNetworkingLeaveBottomSheet.show(context).then((confirmed) {
      if (confirmed == true && context.mounted) {
        context.read<SpeedNetworkingBloc>().add(
          const LeaveSpeedNetworkingSession(),
        );
        Navigator.of(context).pop();
      }
    });
  }
}
