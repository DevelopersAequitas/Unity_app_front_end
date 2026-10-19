import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/features/events/domain/entities/speed_networking_match_entity.dart';
import 'speed_networking_connecting_placeholder.dart';
import 'speed_networking_peer_quick_sheet.dart';

class SpeedNetworkingPeerHalfView extends StatefulWidget {
  final RtcEngine? engine;
  final int? remoteUid;
  final int? localUid;
  final bool isSwitching;
  final String channelId;
  final SpeedNetworkingMatchEntity match;

  const SpeedNetworkingPeerHalfView({
    super.key,
    required this.engine,
    required this.remoteUid,
    this.localUid,
    required this.isSwitching,
    required this.channelId,
    required this.match,
  });

  @override
  State<SpeedNetworkingPeerHalfView> createState() => _SpeedNetworkingPeerHalfViewState();
}

class _SpeedNetworkingPeerHalfViewState extends State<SpeedNetworkingPeerHalfView> {
  VideoViewController? _controller;

  @override
  void initState() {
    super.initState();
    _updateController();
  }

  @override
  void didUpdateWidget(covariant SpeedNetworkingPeerHalfView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.engine != widget.engine ||
        oldWidget.remoteUid != widget.remoteUid ||
        oldWidget.localUid != widget.localUid ||
        oldWidget.channelId != widget.channelId ||
        oldWidget.isSwitching != widget.isSwitching) {
      _updateController();
    }
  }

  void _updateController() {
    final canRender = widget.remoteUid != null && widget.engine != null && !widget.isSwitching;
    if (canRender) {
      if (_controller == null ||
          _controller!.canvas.uid != widget.remoteUid ||
          _controller!.connection.channelId != widget.channelId ||
          _controller!.connection.localUid != widget.localUid) {
        _controller?.dispose();
        _controller = VideoViewController.remote(
          rtcEngine: widget.engine!,
          canvas: VideoCanvas(
            uid: widget.remoteUid!,
            renderMode: RenderModeType.renderModeHidden,
          ),
          connection: RtcConnection(
            channelId: widget.channelId,
            localUid: widget.localUid,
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
    final subtitle = [widget.match.peer?.designation, widget.match.peer?.company].whereType<String>().where((s) => s.isNotEmpty).join(' • ');

    return Container(
      margin: const EdgeInsets.fromLTRB(8, 4, 8, 3),
      decoration: BoxDecoration(
        color: const Color(0xFF131B2E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_controller != null)
            AgoraVideoView(
              key: ValueKey('peer_video_${widget.remoteUid}_${widget.channelId}_${widget.localUid}'),
              controller: _controller!,
            )
          else
            SpeedNetworkingConnectingPlaceholder(
              peerName: widget.match.peer?.name ?? 'Connecting Peer...',
              avatarUrl: widget.match.peer?.avatarUrl,
              subtitle: subtitle.isNotEmpty ? subtitle : null,
              isSwitching: widget.isSwitching,
            ),
          if (widget.match.peer != null)
            Positioned(
              bottom: 10,
              left: 12,
              right: 12,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () => SpeedNetworkingPeerQuickSheet.show(
                      context: context,
                      peer: widget.match.peer!,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.person_rounded, size: 13, color: Colors.white70),
                          const SizedBox(width: 5),
                          Text(
                            widget.match.peer!.name,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.info_outline_rounded, size: 13, color: AppColor.primaryPink),
                        ],
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => SpeedNetworkingPeerQuickSheet.show(
                      context: context,
                      peer: widget.match.peer!,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        gradient: AppColor.brandGradient,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColor.primaryPink.withValues(alpha: 0.35),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.person_add_alt_1_rounded, size: 12, color: Colors.white),
                          SizedBox(width: 4),
                          Text(
                            'Connect',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
