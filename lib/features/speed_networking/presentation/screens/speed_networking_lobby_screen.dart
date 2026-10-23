import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/primary_pill_button.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../domain/entities/speed_networking_event_entity.dart';
import '../bloc/speed_networking_lobby_bloc.dart';
import '../bloc/speed_networking_lobby_event.dart';
import '../bloc/speed_networking_lobby_state.dart';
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

class _SpeedNetworkingLobbyView extends StatelessWidget {
  const _SpeedNetworkingLobbyView();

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
                if (event == null) {
                  return AppErrorView(
                    title: 'No Active Event',
                    message: 'There are no active speed networking sessions scheduled right now.',
                    onRetry: () => context
                        .read<SpeedNetworkingLobbyBloc>()
                        .add(const FetchActiveSpeedNetworkingEvent()),
                    screenName: 'SpeedNetworkingLobby',
                  );
                }
                return _buildContent(context, event);
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, SpeedNetworkingEventEntity event) {
    final isCircleRestricted = event.circleRestricted && !event.canJoin;
    final isPaymentNeeded = event.paymentRequired && !event.isPaid && event.ticketPrice > 0;

    final String buttonLabel;
    final IconData buttonIcon;
    if (isCircleRestricted) {
      buttonLabel = 'Circle Members Only';
      buttonIcon = Icons.lock_outline_rounded;
    } else if (isPaymentNeeded) {
      buttonLabel = 'Pay ₹${event.ticketPrice.toInt()} & Join';
      buttonIcon = Icons.payment_rounded;
    } else {
      buttonLabel = 'Join Speed Networking';
      buttonIcon = Icons.bolt_rounded;
    }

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
          padding: const EdgeInsets.all(16),
          child: PrimaryPillButton(
            label: buttonLabel,
            iconData: buttonIcon,
            height: 48,
            onPressed: () {
              if (isCircleRestricted) {
                _showCircleRestrictionNotice(context, event);
              } else {
                AppRouter.toSpeedNetworkingCall(
                  context,
                  eventId: event.id,
                  eventTitle: event.title,
                );
              }
            },
          ),
        ),
      ],
    );
  }

  void _showCircleRestrictionNotice(BuildContext context, SpeedNetworkingEventEntity event) {
    final circle = event.circleName?.isNotEmpty == true ? event.circleName! : 'this Circle';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Circle Exclusive', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        content: Text(
          'This speed networking session is exclusive to active members of $circle. Please join the circle to participate.',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Understood', style: TextStyle(fontWeight: FontWeight.w500, color: AppColor.primaryBlue)),
          ),
        ],
      ),
    );
  }
}
