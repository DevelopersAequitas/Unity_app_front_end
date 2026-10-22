import 'dart:async';

class SpeedNetworkingTimerManager {
  Timer? _heartbeatTimer;
  Timer? _callTimer;
  Timer? _callSyncTimer;

  void startHeartbeat(void Function() onTick) {
    _heartbeatTimer?.cancel();
    onTick();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 2), (_) => onTick());
  }

  void startCallCountdown(void Function() onTick) {
    _callTimer?.cancel();
    _callTimer = Timer.periodic(const Duration(seconds: 1), (_) => onTick());
  }

  void startCallSync(void Function() onTick) {
    _callSyncTimer?.cancel();
    _callSyncTimer = Timer.periodic(const Duration(seconds: 3), (_) => onTick());
  }

  void stopAll() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    _callTimer?.cancel();
    _callTimer = null;
    _callSyncTimer?.cancel();
    _callSyncTimer = null;
  }
}

