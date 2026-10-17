import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../bloc/speed_networking_lobby_bloc.dart';
import '../bloc/speed_networking_lobby_event.dart';
import '../bloc/speed_networking_lobby_state.dart';
import '../widgets/speed_networking/speed_networking_empty_view.dart';
import '../widgets/speed_networking/speed_networking_event_card.dart';

class SpeedNetworkingLobbyScreen extends StatelessWidget {
  const SpeedNetworkingLobbyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SpeedNetworkingLobbyBloc.create()
        ..add(const FetchActiveSpeedNetworkingEvent()),
      child: const _SpeedNetworkingLobbyView(),
    );
  }
}

class _SpeedNetworkingLobbyView extends StatelessWidget {
  const _SpeedNetworkingLobbyView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Speed Networking',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.textPrimary),
            onPressed: () {
              context
                  .read<SpeedNetworkingLobbyBloc>()
                  .add(const FetchActiveSpeedNetworkingEvent());
            },
          ),
        ],
      ),
      body: BlocConsumer<SpeedNetworkingLobbyBloc, SpeedNetworkingLobbyState>(
        listener: (context, state) {},
        builder: (context, state) {
          if (state is SpeedNetworkingLobbyLoading ||
              state is SpeedNetworkingLobbyInitial) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (state is SpeedNetworkingLobbyLoaded) {
            return SpeedNetworkingEventCard(
              event: state.event,
              onJoin: () {
                AppRouter.toSpeedNetworkingCall(
                  context,
                  eventId: state.event.id,
                  eventTitle: state.event.title,
                  roundDurationSeconds: state.event.roundDurationSeconds,
                );
              },
            );
          }

          if (state is SpeedNetworkingLobbyError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 40, color: AppColors.error),
                    const SizedBox(height: 12),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context
                            .read<SpeedNetworkingLobbyBloc>()
                            .add(const FetchActiveSpeedNetworkingEvent());
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          return SpeedNetworkingEmptyView(
            onRefresh: () {
              context
                  .read<SpeedNetworkingLobbyBloc>()
                  .add(const FetchActiveSpeedNetworkingEvent());
            },
          );
        },
      ),
    );
  }
}
