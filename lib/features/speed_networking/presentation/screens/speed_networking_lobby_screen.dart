import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:unity_app/features/profile/presentation/bloc/profile_bloc.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/razorpay_service.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/primary_pill_button.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../domain/entities/speed_networking_event_entity.dart';
import '../bloc/speed_networking_lobby_bloc.dart';
import '../bloc/speed_networking_lobby_event.dart';
import '../bloc/speed_networking_lobby_state.dart';
import '../widgets/speed_networking_empty_view.dart';
import '../widgets/speed_networking_lobby_card.dart';
import '../widgets/speed_networking_lobby_rules_card.dart';

class SpeedNetworkingLobbyScreen extends StatelessWidget {
  const SpeedNetworkingLobbyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AppDependencies.speedNetworkingLobbyBloc
        ..add(const FetchActiveSpeedNetworkingEvent()),
      child: const _SpeedNetworkingLobbyView(),
    );
  }
}

class _SpeedNetworkingLobbyView extends StatefulWidget {
  const _SpeedNetworkingLobbyView();

  @override
  State<_SpeedNetworkingLobbyView> createState() =>
      _SpeedNetworkingLobbyViewState();
}

class _SpeedNetworkingLobbyViewState extends State<_SpeedNetworkingLobbyView> {
  bool _isJoining = false;
  bool _isVerifyingPayment = false;
  Timer? _timeWatchTimer;

  @override
  void initState() {
    super.initState();
    _timeWatchTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timeWatchTimer?.cancel();
    super.dispose();
  }

  void _navigateToEvents() {
    bool poppedToEvents = false;
    Navigator.of(context).popUntil((route) {
      if (route.settings.name == AppRoutes.events ||
          route.settings.name == '/events') {
        poppedToEvents = true;
        return true;
      }
      return route.isFirst;
    });

    if (!poppedToEvents) {
      Navigator.of(context).pushNamed(AppRoutes.events);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppCommonBar(
          title: 'Speed Networking',
          showBack: true,
          onBackTap: () => Navigator.of(context).pop(),
          showSearch: false,
          showChat: false,
          showNotifications: false,
          showProfile: false,
          actions: [
            IconButton(
              icon: const Icon(Icons.history_rounded),
              tooltip: 'Past Sessions History',
              onPressed: () => AppRouter.toSpeedNetworkingHistory(context),
            ),
          ],
        ),
        body: ResponsiveContainer(
          child: BlocBuilder<SpeedNetworkingLobbyBloc, SpeedNetworkingLobbyState>(
            builder: (context, state) {
              if (state is SpeedNetworkingLobbyLoading) {
                return const Center(child: CircularProgressIndicator(strokeWidth: 2));
              }
              if (state is SpeedNetworkingLobbyError) {
                final msgLower = state.message.toLowerCase();
                final isNotFound = msgLower.contains('404') ||
                    msgLower.contains('not found') ||
                    msgLower.contains('no active') ||
                    msgLower.contains('no event') ||
                    msgLower.contains('null');
                if (isNotFound) {
                  return SpeedNetworkingEmptyView(
                    onRefresh: () => context
                        .read<SpeedNetworkingLobbyBloc>()
                        .add(const FetchActiveSpeedNetworkingEvent()),
                    onBack: _navigateToEvents,
                  );
                }
                return AppErrorView(
                  title: 'Unable to Load Event',
                  message: state.message,
                  onRetry: () => context
                      .read<SpeedNetworkingLobbyBloc>()
                      .add(const FetchActiveSpeedNetworkingEvent()),
                  screenName: 'SpeedNetworkingLobby',
                );
              }
              if (state is SpeedNetworkingLobbyLoaded) {
                final event = state.event;
                if (event == null || event.isEndedByTimeOrStatus) {
                  return SpeedNetworkingEmptyView(
                    onRefresh: () => context
                        .read<SpeedNetworkingLobbyBloc>()
                        .add(const FetchActiveSpeedNetworkingEvent()),
                    onBack: _navigateToEvents,
                  );
                }
                return _buildContent(event);
              }
              return const SizedBox.shrink();
            },
          ),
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
    final isPaymentNeeded = event.paymentRequired && !event.userHasPaid;
    final isEnded = event.isEndedByTimeOrStatus;

    final String buttonLabel;
    final IconData buttonIcon;
    if (isEnded) {
      buttonLabel = 'Event Ended';
      buttonIcon = Icons.event_busy_rounded;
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
      if (isRegistered) {
        buttonLabel = '✓ Registered (${_formatShortTime(scheduledTime)})';
        buttonIcon = Icons.check_circle_outline_rounded;
        isButtonEnabled = false;
        helperText = 'You are registered for this session. Direct join will unlock automatically once live!';
      } else if (isPaymentNeeded) {
        buttonLabel = 'Register & Pre-Pay INR $formattedPrice';
        buttonIcon = Icons.how_to_reg_rounded;
        helperText = 'Pre-register now to secure your spot. Attendees count scales automatically!';
      } else {
        buttonLabel = 'Register for Free';
        buttonIcon = Icons.how_to_reg_rounded;
        helperText = 'Pre-register now to receive notification and join directly when the session goes live.';
      }
    } else {
      // Event is LIVE
      if (isRegistered) {
        buttonLabel = '⚡ Join Live Session Now';
        buttonIcon = Icons.bolt_rounded;
        helperText = 'Session is live now! Tap to directly enter the matchmaking pool.';
      } else if (isPaymentNeeded) {
        buttonLabel = 'Pay INR $formattedPrice & Join Live';
        buttonIcon = Icons.payment_rounded;
        helperText = 'Session is live! Complete ticket fee to enter immediately.';
      } else {
        buttonLabel = '⚡ Join Live Session';
        buttonIcon = Icons.bolt_rounded;
        helperText = 'Session is live! Tap to start meeting peers right away.';
      }
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSecondary = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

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
                onPressed: (!isEnded && event.actionButtonEnabled)
                    ? () => _handleJoinTap(event)
                    : null,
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
    if (event.isEndedByTimeOrStatus) {
      AppSnackBar.showInfo(context, 'This virtual event has ended.');
      setState(() {});
      return;
    }

    final isCircleRestricted = event.circleRestricted && !event.canJoin;
    if (isCircleRestricted) {
      _showCircleRestrictionNotice(event);
      return;
    }

    setState(() => _isJoining = true);

    final isActionPay = event.actionButtonType?.toUpperCase() == 'PAY_AND_JOIN';
    if ((isActionPay || event.paymentRequired || (event.isPaidEvent && !event.userHasPaid)) &&
        event.razorpayPayload != null) {
      _openRazorpayCheckout(event, event.razorpayPayload!);
      return;
    }

    try {
      final match = await AppDependencies.instance.joinSpeedNetworkingUseCase(event.id);

      if (!mounted) return;

      if (match.requiresPayment || (!event.userHasPaid && event.ticketPrice > 0)) {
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
      if (event.ticketPrice > 0 && !event.userHasPaid && event.razorpayPayload != null) {
        _openRazorpayCheckout(event, event.razorpayPayload!, isUpcoming: isUpcoming);
      } else {
        AppSnackBar.showError(
          context,
          isUpcoming ? 'Unable to register: $e' : 'Unable to join session: $e',
        );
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
        'Speed Networking Event Fee - ${event.title}';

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
        await _handlePaymentSuccess(event, paymentResp, orderId, isUpcoming: isUpcoming);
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
        AppSnackBar.showSuccess(
          context,
          'Payment verified successfully. Entering session...',
        );
        context.read<SpeedNetworkingLobbyBloc>().add(
              const FetchActiveSpeedNetworkingEvent(),
            );
        AppRouter.toSpeedNetworkingCall(
          context,
          eventId: event.id,
          eventTitle: event.title,
        );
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
    final circle =
        event.circleName?.isNotEmpty == true ? event.circleName! : 'this Circle';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Circle Exclusive',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        content: Text(
          'This speed networking session is exclusive to active members of $circle. Please join the circle to participate.',
          style: const TextStyle(
              fontSize: 14, fontWeight: FontWeight.w400, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Understood',
                style: TextStyle(
                    fontWeight: FontWeight.w500, color: AppColor.primaryBlue)),
          ),
        ],
      ),
    );
  }
}
