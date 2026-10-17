import 'dart:async';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import '../constants/agora_constants.dart';

class AgoraRtcService {
  RtcEngine? _engine;
  bool _isInitialized = false;

  RtcEngine? get engine => _engine;
  bool get isInitialized => _isInitialized;

  /// Request microphone and camera permissions required for Agora RTC
  static Future<bool> requestPermissions() async {
    final statuses = await [
      Permission.camera,
      Permission.microphone,
    ].request();

    final micGranted = statuses[Permission.microphone]?.isGranted ?? false;
    final camGranted = statuses[Permission.camera]?.isGranted ?? false;
    return micGranted && camGranted;
  }

  /// Initialize Agora RTC Engine with configured App ID
  Future<RtcEngine> initialize({
    String? appId,
    required RtcEngineEventHandler eventHandler,
  }) async {
    if (_engine != null && _isInitialized) {
      await dispose();
    }

    final targetAppId = appId ?? AgoraConstants.appId;
    _engine = createAgoraRtcEngine();

    await _engine!.initialize(
      RtcEngineContext(
        appId: targetAppId,
        channelProfile: ChannelProfileType.channelProfileCommunication,
      ),
    );

    _engine!.registerEventHandler(eventHandler);

    // Enable both video and audio explicitly
    await _engine!.enableVideo();
    await _engine!.enableAudio();
    await _engine!.enableLocalAudio(true);
    await _engine!.enableLocalVideo(true);
    await _engine!.setDefaultAudioRouteToSpeakerphone(true);
    await _engine!.startPreview();

    _isInitialized = true;
    return _engine!;
  }

  /// Join a video/audio channel
  Future<void> joinChannel({
    required String channelId,
    String? token,
    int uid = 0,
    ClientRoleType role = ClientRoleType.clientRoleBroadcaster,
  }) async {
    if (_engine == null) {
      throw StateError('Agora engine is not initialized');
    }

    await _engine!.joinChannel(
      token: token ?? '',
      channelId: channelId,
      uid: uid,
      options: ChannelMediaOptions(
        clientRoleType: role,
        channelProfile: ChannelProfileType.channelProfileCommunication,
        publishCameraTrack: true,
        publishMicrophoneTrack: true,
        autoSubscribeAudio: true,
        autoSubscribeVideo: true,
      ),
    );
  }

  /// Leave the current channel
  Future<void> leaveChannel() async {
    if (_engine != null) {
      try {
        await _engine!.leaveChannel();
      } catch (e) {
        debugPrint('Agora leaveChannel error: $e');
      }
    }
  }

  /// Switch between front and back camera
  Future<void> switchCamera() async {
    if (_engine != null) {
      await _engine!.switchCamera();
    }
  }

  /// Toggle mute/unmute microphone
  Future<void> toggleMuteAudio(bool isMuted) async {
    if (_engine != null) {
      await _engine!.muteLocalAudioStream(isMuted);
    }
  }

  /// Toggle camera on/off
  Future<void> toggleMuteVideo(bool isVideoDisabled) async {
    if (_engine != null) {
      await _engine!.muteLocalVideoStream(isVideoDisabled);
    }
  }

  /// Release and clean up engine
  Future<void> dispose() async {
    if (_engine != null) {
      try {
        await _engine!.stopPreview();
        await _engine!.leaveChannel();
        await _engine!.release();
      } catch (e) {
        debugPrint('Agora dispose error: $e');
      } finally {
        _engine = null;
        _isInitialized = false;
      }
    }
  }
}
