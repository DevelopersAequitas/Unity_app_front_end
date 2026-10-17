import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'speed_networking_camera_off_placeholder.dart';

class SpeedNetworkingLocalHalfView extends StatefulWidget {
  final RtcEngine? engine;
  final int? localUid;
  final bool isEngineReady;
  final bool isVideoDisabled;

  const SpeedNetworkingLocalHalfView({
    super.key,
    required this.engine,
    this.localUid,
    required this.isEngineReady,
    required this.isVideoDisabled,
  });

  @override
  State<SpeedNetworkingLocalHalfView> createState() => _SpeedNetworkingLocalHalfViewState();
}

class _SpeedNetworkingLocalHalfViewState extends State<SpeedNetworkingLocalHalfView> {
  VideoViewController? _controller;

  @override
  void initState() {
    super.initState();
    _updateController();
  }

  @override
  void didUpdateWidget(covariant SpeedNetworkingLocalHalfView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.engine != widget.engine ||
        oldWidget.localUid != widget.localUid ||
        oldWidget.isEngineReady != widget.isEngineReady) {
      _updateController();
    }
  }

  void _updateController() {
    if (widget.isEngineReady && widget.engine != null) {
      if (_controller == null || _controller!.rtcEngine != widget.engine) {
        _controller?.dispose();
        _controller = VideoViewController(
          rtcEngine: widget.engine!,
          canvas: const VideoCanvas(
            uid: 0,
            renderMode: RenderModeType.renderModeHidden,
          ),
        );
      }
    } else {
      _controller?.dispose();
      _controller = null;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final show = widget.isEngineReady && widget.engine != null && !widget.isVideoDisabled && _controller != null;

    return Container(
      margin: const EdgeInsets.fromLTRB(8, 3, 8, 4),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (show)
            AgoraVideoView(
              key: const ValueKey('local_video_preview'),
              controller: _controller!,
            )
          else
            const SpeedNetworkingCameraOffPlaceholder(),
          Positioned(
            top: 10,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              ),
              child: const Text('You', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
