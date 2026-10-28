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
                final status = event?.status.toLowerCase().trim() ?? '';
                final isEnded = status == 'completed' ||
                    status == 'ended' ||
                    status == 'closed' ||
                    status == 'cancelled';
                final isClosedAction =
                    event?.actionButtonType?.toUpperCase() == 'EVENT_CLOSED';

                if (event == null || isEnded || isClosedAction) {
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

  Widget _buildContent(SpeedNetworkingEventEntity event) {
    final isCircleRestricted = event.circleRestricted && !event.canJoin;
    final isPaymentNeeded = event.paymentRequired && !event.userHasPaid;

    final String buttonLabel;
    final IconData buttonIcon;
    if (_isVerifyingPayment) {
      buttonLabel = 'Verifying Payment...';
      buttonIcon = Icons.hourglass_top_rounded;
    } else if (_isJoining) {
      buttonLabel = 'Connecting...';
      buttonIcon = Icons.sync_rounded;
    } else if (isCircleRestricted) {
      buttonLabel = 'Circle Members Only';
      buttonIcon = Icons.lock_outline_rounded;
    } else if (event.actionButtonLabel != null && event.actionButtonLabel!.isNotEmpty) {
      buttonLabel = event.actionButtonLabel!;
      buttonIcon = isPaymentNeeded ? Icons.payment_rounded : Icons.bolt_rounded;
    } else if (isPaymentNeeded) {
      final formattedPrice = event.ticketPrice % 1 == 0
          ? event.ticketPrice.toInt().toString()
          : event.ticketPrice.toStringAsFixed(2);
      buttonLabel = 'Pay INR $formattedPrice to Join';
      buttonIcon = Icons.payment_rounded;
    } else {
      buttonLabel = '⚡ Join Speed Networking';
      buttonIcon = Icons.bolt_rounded;
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSecondary = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final helperText = event.actionButtonHelperText;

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
                onPressed: event.actionButtonEnabled ? () => _handleJoinTap(event) : null,
              ),
              if (helperText != null && helperText.isNotEmpty) ...[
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
    final isCircleRestricted = event.circleRestricted && !event.canJoin;
    if (isCircleRestricted) {
      _showCircleRestrictionNotice(event);
      return;
    }

    setState(() => _isJoining = true);

    // If action_type == 'PAY_AND_JOIN' or payment required and razorpay payload available
    final isActionPay = event.actionButtonType?.toUpperCase() == 'PAY_AND_JOIN';
    if ((isActionPay || event.paymentRequired || (event.isPaidEvent && !event.userHasPaid)) &&
        event.razorpayPayload != null) {
      _openRazorpayCheckout(event, event.razorpayPayload!);
      return;
    }

    try {
      // Step 2: Call join endpoint POST /api/v1/speed-networking/events/{eventId}/join
      final match = await AppDependencies.instance.joinSpeedNetworkingUseCase(event.id);

      if (!mounted) return;

      // Case A: If response['status'] == 'payment_required' or requires_payment == true
      if (match.requiresPayment || (!event.userHasPaid && event.ticketPrice > 0)) {
        final rz = match.razorpayPayload ?? event.razorpayPayload;
        if (rz != null) {
          _openRazorpayCheckout(event, rz);
          return;
        }
      }

      if (match.circleRestricted || !match.canJoin) {
        setState(() => _isJoining = false);
        _showCircleRestrictionNotice(event);
        return;
      }

      // Case B: If cleared to join (status == 'success')
      setState(() => _isJoining = false);
      AppRouter.toSpeedNetworkingCall(
        context,
        eventId: event.id,
        eventTitle: event.title,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isJoining = false);
      // Fallback: If event is paid and has razorpay payload cached
      if (event.ticketPrice > 0 && !event.userHasPaid && event.razorpayPayload != null) {
        _openRazorpayCheckout(event, event.razorpayPayload!);
      } else {
        AppSnackBar.showError(
          context,
          'Unable to join session: $e',
        );
      }
    }
  }

  void _openRazorpayCheckout(
    SpeedNetworkingEventEntity event,
    Map<String, dynamic> rz,
  ) {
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
        await _handlePaymentSuccess(event, paymentResp, orderId);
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
    String defaultOrderId,
  ) async {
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
        // Refresh active event in background so badges update
        context.read<SpeedNetworkingLobbyBloc>().add(
              const FetchActiveSpeedNetworkingEvent(),
            );
        // Proceed into call screen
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
