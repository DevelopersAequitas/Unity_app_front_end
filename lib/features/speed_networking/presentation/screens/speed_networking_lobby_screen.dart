import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/razorpay_service.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/primary_pill_button.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../domain/entities/speed_networking_event_entity.dart';
import '../bloc/speed_networking_lobby_bloc.dart';
import '../bloc/speed_networking_lobby_event.dart';
import '../bloc/speed_networking_lobby_state.dart';
import '../widgets/speed_networking_blocked_peers_sheet.dart';
import '../widgets/speed_networking_lobby_card.dart';
import '../widgets/speed_networking_lobby_rules_card.dart';

class SpeedNetworkingLobbyScreen extends StatefulWidget {
  final String? eventId;
  final SpeedNetworkingEventEntity? initialEvent;

  const SpeedNetworkingLobbyScreen({
    super.key,
    this.eventId,
    this.initialEvent,
  });

  @override
  State<SpeedNetworkingLobbyScreen> createState() =>
      _SpeedNetworkingLobbyScreenState();
}

class _SpeedNetworkingLobbyScreenState
    extends State<SpeedNetworkingLobbyScreen> {
  late final SpeedNetworkingLobbyBloc _lobbyBloc;
  bool _isJoining = false;
  bool _isVerifyingPayment = false;
  Timer? _expiryCheckTimer;

  @override
  void initState() {
    super.initState();
    try {
      WakelockPlus.enable();
    } catch (_) {}
    _lobbyBloc = AppDependencies.speedNetworkingLobbyBloc;
    _fetchLobbyEvent();
    _expiryCheckTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  void _fetchLobbyEvent() {
    final id = widget.eventId?.trim() ?? '';
    if (id.isNotEmpty) {
      _lobbyBloc.add(FetchSpeedNetworkingEventDetails(id));
    } else {
      _lobbyBloc.add(const FetchActiveSpeedNetworkingEvent());
    }
  }

  @override
  void dispose() {
    _expiryCheckTimer?.cancel();
    _lobbyBloc.close();
    try {
      WakelockPlus.disable();
    } catch (_) {}
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;

    return BlocProvider<SpeedNetworkingLobbyBloc>.value(
      value: _lobbyBloc,
      child: AppGradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppCommonBar(
            title: 'Speed Collaboration',
            showBack: true,
            showSearch: false,
            showFilter: false,
            showChat: false,
            showNotifications: false,
            showProfile: false,
            actions: [
              IconButton(
                onPressed: () => SpeedNetworkingBlockedPeersSheet.show(context),
                tooltip: 'Blocked Peers',
                icon: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppColor.error.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.block_outlined,
                    size: 18,
                    color: AppColor.error,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => AppRouter.toSpeedNetworkingHistory(context),
                tooltip: 'Past Collaboration History',
                icon: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppColor.primaryBlue.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.history_rounded,
                    size: 18,
                    color: AppColor.primaryBlue,
                  ),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: BlocBuilder<SpeedNetworkingLobbyBloc,
                SpeedNetworkingLobbyState>(
              bloc: _lobbyBloc,
              builder: (context, state) {
                if (state is SpeedNetworkingLobbyLoading ||
                    state is SpeedNetworkingLobbyInitial) {
                  if (widget.initialEvent != null) {
                    return _buildContent(widget.initialEvent!);
                  }
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: AppColor.primaryBlue,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Loading speed collaboration session...',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: textPrimary,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (state is SpeedNetworkingLobbyError) {
                  return AppErrorView(
                    message: state.message,
                    onRetry: _fetchLobbyEvent,
                  );
                }

                if (state is SpeedNetworkingLobbyLoaded) {
                  final event = state.event;
                  if (event == null || event.isEndedByTimeOrStatus) {
                    return _buildEmptyView(
                      context,
                      message: event != null
                          ? 'This speed collaboration session has ended. Stay tuned for upcoming sessions!'
                          : 'No active speed collaboration session at the moment. Stay tuned for upcoming rounds!',
                    );
                  }
                  return _buildContent(event);
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyView(BuildContext context, {required String message}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: AppColor.primaryBlue.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.event_busy_rounded,
                size: 32,
                color: AppColor.primaryBlue,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No Live Session Right Now',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(
                fontSize: 13.5,
                color: textSecondary,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () {
                _lobbyBloc.add(const FetchActiveSpeedNetworkingEvent());
              },
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Refresh'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColor.primaryBlue,
                side: BorderSide(
                  color: AppColor.primaryBlue.withValues(alpha: 0.5),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatShortTime(DateTime dt) {
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $ampm';
  }

  Widget _buildContent(SpeedNetworkingEventEntity event) {
    final isCircleRestricted = event.circleRestricted && !event.canJoin;
    final isPaymentNeeded =
        (event.paymentRequired || event.isPaidEvent) && !event.userHasPaid;
    final isEnded = event.isEndedByTimeOrStatus;
    final scheduledTime = event.startDateTime;
    final isUpcoming = !isEnded && !event.isStartedByTime;
    final isRegistered =
        event.isPaidEvent ? (event.isRegistered && event.userHasPaid) : event.isRegistered;
    final formattedPrice = event.ticketPrice % 1 == 0
        ? event.ticketPrice.toInt().toString()
        : event.ticketPrice.toStringAsFixed(2);
    bool isButtonEnabled = !isEnded && event.actionButtonEnabled;
    String helperText = event.actionButtonHelperText ?? '';

    final String buttonLabel;
    final IconData buttonIcon;
    if (isEnded) {
      buttonLabel = 'Event Ended';
      buttonIcon = Icons.event_busy_rounded;
      isButtonEnabled = false;
    } else if (_isVerifyingPayment) {
      buttonLabel = 'Verifying Payment...';
      buttonIcon = Icons.hourglass_top_rounded;
    } else if (_isJoining) {
      buttonLabel = isUpcoming ? 'Registering...' : 'Connecting...';
      buttonIcon = Icons.sync_rounded;
    } else if (isCircleRestricted) {
      buttonLabel = 'Circle Members Only';
      buttonIcon = Icons.lock_outline_rounded;
      isButtonEnabled = true;
    } else if (isUpcoming) {
      if (isPaymentNeeded) {
        buttonLabel = scheduledTime != null
            ? 'Pre-Register (${_formatShortTime(scheduledTime)})'
            : 'Pre-Register';
        buttonIcon = Icons.how_to_reg_rounded;
        isButtonEnabled = true;
        helperText =
            'Pre-register now to secure your spot. Attendees count scales automatically!';
      } else if (isRegistered) {
        buttonLabel = scheduledTime != null
            ? '✓ Registered (${_formatShortTime(scheduledTime)})'
            : '✓ Registered';
        buttonIcon = Icons.check_circle_outline_rounded;
        isButtonEnabled = false;
        helperText =
            'You are registered for this session. Direct join will unlock automatically once live!';
      } else {
        buttonLabel = scheduledTime != null
            ? 'Register (${_formatShortTime(scheduledTime)})'
            : 'Register';
        buttonIcon = Icons.how_to_reg_rounded;
        helperText =
            'Pre-register now to receive notification and join directly when the session goes live.';
      }
    } else {
      // Event is LIVE
      if (isPaymentNeeded) {
        buttonLabel = 'Join Live Session Now';
        buttonIcon = Icons.payment_rounded;
        isButtonEnabled = true;
        helperText =
            'Session is live! Tap to enter immediately.';
      } else if (isRegistered) {
        buttonLabel = '⚡ Join Live Session Now';
        buttonIcon = Icons.bolt_rounded;
        helperText =
            'Session is live now! Tap to directly enter the matchmaking pool.';
      } else {
        buttonLabel = '⚡ Join Live Session';
        buttonIcon = Icons.bolt_rounded;
        helperText = 'Session is live! Tap to start meeting peers right away.';
      }
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            children: [
              SpeedNetworkingLobbyCard(event: event),
              const SizedBox(height: 16),
              const SpeedNetworkingLobbyRulesCard(),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PrimaryPillButton(
                label: buttonLabel,
                iconData: buttonIcon,
                height: 48,
                isLoading: _isJoining || _isVerifyingPayment,
                onPressed:
                    isButtonEnabled ? () => _handleJoinTap(event) : null,
              ),
              if (helperText.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  helperText,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: textSecondary,
                    height: 1.3,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _handleJoinTap(SpeedNetworkingEventEntity event) async {
    final isEnded = event.isEndedByTimeOrStatus;
    if (isEnded) {
      AppSnackBar.showInfo(context, 'This virtual event has ended.');
      setState(() {});
      return;
    }

    final isUpcoming = !isEnded && !event.isStartedByTime;

    final isCircleRestricted = event.circleRestricted && !event.canJoin;
    if (isCircleRestricted) {
      _showCircleRestrictionNotice(event);
      return;
    }

    setState(() => _isJoining = true);

    final isActionPay = event.actionButtonType?.toUpperCase() == 'PAY_AND_JOIN';
    if ((isActionPay ||
            event.paymentRequired ||
            (event.isPaidEvent && !event.userHasPaid)) &&
        event.razorpayPayload != null) {
      _openRazorpayCheckout(
        event,
        event.razorpayPayload!,
        isUpcoming: isUpcoming,
      );
      return;
    }

    if (isUpcoming) {
      try {
        final regResult = await AppDependencies.instance
            .registerSpeedNetworkingUseCase(event.id);
        if (!mounted) return;
        setState(() => _isJoining = false);

        final data = regResult['data'] is Map<String, dynamic>
            ? regResult['data'] as Map<String, dynamic>
            : regResult;
        Map<String, dynamic>? rz = data['razorpay'] is Map<String, dynamic>
            ? Map<String, dynamic>.from(data['razorpay'] as Map)
            : event.razorpayPayload;
        if (rz == null &&
            (data['razorpay_order_id'] != null || data['order_id'] != null)) {
          rz = <String, dynamic>{
            'order_id':
                (data['razorpay_order_id'] ?? data['order_id']).toString(),
            if (data['razorpay_key'] != null || data['key_id'] != null || data['key'] != null)
              'key_id': (data['razorpay_key'] ?? data['key_id'] ?? data['key']).toString(),
            if (data['amount'] != null) 'amount': data['amount'],
          };
        }

        final needsPay = data['requires_payment'] == true ||
            data['payment_required'] == true ||
            data['status']?.toString().toLowerCase() == 'pending_payment' ||
            (event.isPaidEvent && !event.userHasPaid);

        if (needsPay) {
          if (rz != null) {
            _openRazorpayCheckout(event, rz, isUpcoming: true);
            return;
          }
          // Try fetching Razorpay order via join endpoint if not included in register response
          try {
            final match = await AppDependencies.instance
                .joinSpeedNetworkingUseCase(event.id);
            if (!mounted) return;
            if (match.razorpayPayload != null) {
              _openRazorpayCheckout(
                event,
                match.razorpayPayload!,
                isUpcoming: true,
              );
              return;
            }
          } catch (_) {}
          AppSnackBar.showError(
            context,
            'Payment is required for this event, but payment order could not be initialized.',
          );
          return;
        }

        AppSnackBar.showSuccess(
          context,
          'Successfully registered for this session!',
        );
        if (event.id.isNotEmpty) {
          _lobbyBloc.add(FetchSpeedNetworkingEventDetails(event.id));
        } else {
          _fetchLobbyEvent();
        }
        return;
      } catch (e) {
        if (!mounted) return;
        setState(() => _isJoining = false);
        AppSnackBar.showError(context, e);
        return;
      }
    }

    try {
      final match =
          await AppDependencies.instance.joinSpeedNetworkingUseCase(event.id);

      if (!mounted) return;

      if (match.requiresPayment ||
          (!event.userHasPaid && event.ticketPrice > 0)) {
        final rz = match.razorpayPayload ?? event.razorpayPayload;
        if (rz != null) {
          _openRazorpayCheckout(event, rz, isUpcoming: isUpcoming);
          return;
        }
      }

      if (match.circleRestricted || !match.canJoin) {
        setState(() => _isJoining = false);
        _showCircleRestrictionNotice(event);
        return;
      }

      setState(() => _isJoining = false);

      // If event is live, proceed into call screen directly
      AppRouter.toSpeedNetworkingCall(
        context,
        eventId: event.id,
        eventTitle: event.title,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isJoining = false);
      if (event.ticketPrice > 0 &&
          !event.userHasPaid &&
          event.razorpayPayload != null) {
        _openRazorpayCheckout(
          event,
          event.razorpayPayload!,
          isUpcoming: isUpcoming,
        );
      } else {
        AppSnackBar.showError(context, e);
      }
    }
  }

  void _openRazorpayCheckout(
    SpeedNetworkingEventEntity event,
    Map<String, dynamic> rz, {
    bool isUpcoming = false,
  }) {
    setState(() => _isJoining = false);

    final key = rz['key_id']?.toString() ?? rz['key']?.toString() ?? '';
    final orderId = rz['order_id']?.toString() ?? '';
    final amount = (rz['amount'] as num?) ?? (event.ticketPrice * 100).toInt();
    final name = rz['name']?.toString() ?? 'Peers Global Unity';
    final desc = rz['description']?.toString() ??
        'Speed Collaboration Event Fee - ${event.title}';

    final profile = context.read<ProfileBloc>().state.profile;

    RazorpayService.instance.openCheckout(
      key: key,
      amount: amount,
      name: name,
      description: desc,
      orderId: orderId,
      prefillName: profile?.displayName,
      prefillEmail: profile?.email,
      prefillContact: profile?.phone,
      onSuccess: (paymentResp) async {
        if (!mounted) return;
        await _handlePaymentSuccess(
          event,
          paymentResp,
          orderId,
          isUpcoming: isUpcoming,
        );
      },
      onError: (errResp) {
        if (!mounted) return;
        AppSnackBar.showError(
          context,
          errResp.message ?? 'Payment cancelled or failed. Please try again.',
        );
      },
    );
  }

  Future<void> _handlePaymentSuccess(
    SpeedNetworkingEventEntity event,
    PaymentSuccessResponse response,
    String defaultOrderId, {
    bool isUpcoming = false,
  }) async {
    setState(() => _isVerifyingPayment = true);

    try {
      final ok =
          await AppDependencies.instance.verifySpeedNetworkingPaymentUseCase(
        eventId: event.id,
        razorpayOrderId: response.orderId ?? defaultOrderId,
        razorpayPaymentId: response.paymentId ?? '',
        razorpaySignature: response.signature ?? '',
      );

      if (!mounted) return;
      setState(() => _isVerifyingPayment = false);

      if (ok) {
        if (event.id.isNotEmpty) {
          _lobbyBloc.add(FetchSpeedNetworkingEventDetails(event.id));
        } else {
          _fetchLobbyEvent();
        }
        if (isUpcoming) {
          AppSnackBar.showSuccess(
            context,
            'Payment verified! You are registered for this session.',
          );
        } else {
          AppSnackBar.showSuccess(
            context,
            'Payment verified successfully. Entering session...',
          );
          AppRouter.toSpeedNetworkingCall(
            context,
            eventId: event.id,
            eventTitle: event.title,
          );
        }
      } else {
        AppSnackBar.showError(
          context,
          'Payment verification failed. Please contact support.',
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isVerifyingPayment = false);
      AppSnackBar.showError(context, 'Error verifying payment: $e');
    }
  }

  void _showCircleRestrictionNotice(SpeedNetworkingEventEntity event) {
    final circle = event.circleName?.isNotEmpty == true
        ? event.circleName!
        : 'this Circle';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Circle Exclusive',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        content: Text(
          'This speed collaboration session is exclusive to active members of $circle. Please join the circle to participate.',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Understood',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: AppColor.primaryBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
