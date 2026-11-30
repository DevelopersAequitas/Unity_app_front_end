import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import '../../../../core/services/agora_rtc_service.dart';
import 'speed_networking_state.dart';

class SpeedNetworkingCallCoordinator {
  final AgoraRtcService agoraService;

  SpeedNetworkingCallCoordinator(this.agoraService);

  Future<void> init({
    String? appId,
    required void Function(int uid) onUserJoined,
    required void Function() onUserLeft,
    required void Function(int uid, bool muted) onRemoteVideoMuted,
    void Function(int uid, bool muted)? onRemoteAudioMuted,
  }) async {
    await agoraService.initialize(
      appId: appId,
      eventHandler: RtcEngineEventHandler(
        onUserJoined: (_, uid, _) => onUserJoined(uid),
        onUserOffline: (_, _, _) => onUserLeft(),
        onUserMuteAudio: (_, uid, muted) => onRemoteAudioMuted?.call(uid, muted),
        onRemoteAudioStateChanged: (_, uid, state, reason, _) {
          if (state == RemoteAudioState.remoteAudioStateStopped ||
              reason == RemoteAudioStateReason.remoteAudioReasonRemoteMuted) {
            onRemoteAudioMuted?.call(uid, true);
          } else if (state == RemoteAudioState.remoteAudioStateDecoding ||
              state == RemoteAudioState.remoteAudioStateStarting) {
            onRemoteAudioMuted?.call(uid, false);
          }
        },
        onUserMuteVideo: (_, uid, muted) => onRemoteVideoMuted(uid, muted),
        onRemoteVideoStateChanged: (_, uid, state, reason, _) {
          if (state == RemoteVideoState.remoteVideoStateStopped ||
              reason ==
                  RemoteVideoStateReason.remoteVideoStateReasonRemoteMuted) {
            onRemoteVideoMuted(uid, true);
          } else if (state == RemoteVideoState.remoteVideoStateDecoding ||
              state == RemoteVideoState.remoteVideoStateStarting) {
            onRemoteVideoMuted(uid, false);
          }
        },
      ),
    );
  }

  Future<void> join(String channelId, String token) =>
      agoraService.joinChannel(channelId: channelId, token: token);

  Future<void> leave() => agoraService.leaveChannel();

  Future<SpeedNetworkingInCall> toggleMicState(SpeedNetworkingInCall cur) async {
    final next = !cur.isMicMuted;
    await agoraService.toggleMuteAudio(next);
    return cur.copyWith(isMicMuted: next);
  }

  Future<SpeedNetworkingInCall> toggleVideoState(SpeedNetworkingInCall cur) async {
    final next = !cur.isVideoDisabled;
    await agoraService.toggleMuteVideo(next);
    return cur.copyWith(isVideoDisabled: next);
  }

  Future<SpeedNetworkingInCall> switchCamState(SpeedNetworkingInCall cur) async {
    await agoraService.switchCamera();
    return cur.copyWith(isFrontCamera: !cur.isFrontCamera);
  }

  void dispose() => agoraService.dispose();
}
