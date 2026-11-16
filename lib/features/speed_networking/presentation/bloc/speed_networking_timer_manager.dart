import 'dart:async';

class SpeedNetworkingTimerManager {
  Timer? _heartbeatTimer;
  Timer? _callTimer;
  Timer? _callSyncTimer;
  Timer? _breakTimer;
  Timer? _previewTimer;

  void startHeartbeat(
    void Function() onTick, {
    int intervalSeconds = 2,
    bool fireImmediately = false,
  }) {
    _heartbeatTimer?.cancel();
    if (fireImmediately) {
      onTick();
    }
    _heartbeatTimer =
        Timer.periodic(Duration(seconds: intervalSeconds), (_) => onTick());
  }

  void startCallCountdown(void Function() onTick) {
    _callTimer?.cancel();
    _callTimer = Timer.periodic(const Duration(seconds: 1), (_) => onTick());
  }

  void startCallSync(void Function() onTick) {
    _callSyncTimer?.cancel();
    _callSyncTimer =
        Timer.periodic(const Duration(seconds: 3), (_) => onTick());
  }

  void startBreakCountdown(void Function() onTick) {
    _breakTimer?.cancel();
    _breakTimer = Timer.periodic(const Duration(seconds: 1), (_) => onTick());
  }

  void stopBreakCountdown() {
    _breakTimer?.cancel();
    _breakTimer = null;
  }

  void startPreviewCountdown(void Function() onTick) {
    _previewTimer?.cancel();
    _previewTimer = Timer.periodic(const Duration(seconds: 1), (_) => onTick());
  }

  void stopPreviewCountdown() {
    _previewTimer?.cancel();
    _previewTimer = null;
  }

  void stopAll() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    _callTimer?.cancel();
    _callTimer = null;
    _callSyncTimer?.cancel();
    _callSyncTimer = null;
    _breakTimer?.cancel();
    _breakTimer = null;
    _previewTimer?.cancel();
    _previewTimer = null;
  }
}

