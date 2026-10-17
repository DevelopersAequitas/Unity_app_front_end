import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/agora_constants.dart';
import '../../domain/entities/speed_networking_match_entity.dart';
import '../bloc/speed_networking_bloc.dart';
import '../bloc/speed_networking_event.dart';
import '../widgets/speed_networking/speed_networking_call_body.dart';

class SpeedNetworkingCallScreen extends StatelessWidget {
  final String eventId;
  final String eventTitle;
  final String initialChannelId;
  final String? token;
  final int roundDurationSeconds;
  final SpeedNetworkingMatchEntity? initialMatch;

  const SpeedNetworkingCallScreen({
    super.key,
    required this.eventId,
    required this.eventTitle,
    required this.initialChannelId,
    this.token,
    this.roundDurationSeconds = AgoraConstants.defaultRoundDurationSeconds,
    this.initialMatch,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SpeedNetworkingBloc.create(initialMatch: initialMatch)
        ..add(JoinSpeedNetworkingEvent(eventId: eventId)),
      child: SpeedNetworkingCallBody(
        eventId: eventId,
        fallbackChannelId: initialChannelId,
        fallbackToken: token,
        fallbackDuration: roundDurationSeconds,
      ),
    );
  }
}
