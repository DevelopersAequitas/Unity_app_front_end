import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Service managing native Android Picture-in-Picture (PiP) mode during Speed Networking calls.
class SpeedNetworkingPipService {
  SpeedNetworkingPipService._() {
    _channel.setMethodCallHandler(_handleNativeCall);
  }

  static final SpeedNetworkingPipService instance =
      SpeedNetworkingPipService._();

  static const MethodChannel _channel =
      MethodChannel('com.peers.peersunity/pip');

  final ValueNotifier<bool> isInPipNotifier = ValueNotifier<bool>(false);

  bool get isInPip => isInPipNotifier.value;

  Future<dynamic> _handleNativeCall(MethodCall call) async {
    if (call.method == 'onPipModeChanged') {
      final inPip = call.arguments as bool? ?? false;
      if (isInPipNotifier.value != inPip) {
        isInPipNotifier.value = inPip;
        debugPrint('[PiP] Mode changed: $inPip');
      }
    }
    return null;
  }

  /// Checks if the device and OS support Picture-in-Picture.
  Future<bool> isPipSupported() async {
    if (!Platform.isAndroid) return false;
    try {
      final supported = await _channel.invokeMethod<bool>('isPipSupported');
      return supported ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Enables auto-entering PiP when the user presses Home or swipes to leave the app.
  Future<void> enableAutoPip() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('enableAutoPip');
      debugPrint('[PiP] Auto-PiP enabled');
    } catch (e) {
      debugPrint('[PiP] Failed to enable auto-PiP: $e');
    }
  }

  /// Disables auto-entering PiP (e.g. when call ends, preview, or waiting room).
  Future<void> disableAutoPip() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('disableAutoPip');
      isInPipNotifier.value = false;
      debugPrint('[PiP] Auto-PiP disabled');
    } catch (e) {
      debugPrint('[PiP] Failed to disable auto-PiP: $e');
    }
  }

  /// Manually triggers entering PiP mode (e.g. from an in-call PiP button).
  Future<bool> enterPip() async {
    if (!Platform.isAndroid) return false;
    try {
      final entered = await _channel.invokeMethod<bool>('enterPip');
      return entered ?? false;
    } catch (e) {
      debugPrint('[PiP] Failed to enter PiP: $e');
      return false;
    }
  }
}
