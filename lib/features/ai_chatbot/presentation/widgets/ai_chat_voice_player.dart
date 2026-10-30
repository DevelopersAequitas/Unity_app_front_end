import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';

class AiChatVoicePlayer extends StatefulWidget {
  final String? audioSource;
  final bool isUser;

  const AiChatVoicePlayer({
    super.key,
    required this.audioSource,
    this.isUser = true,
  });

  @override
  State<AiChatVoicePlayer> createState() => _AiChatVoicePlayerState();
}

class _AiChatVoicePlayerState extends State<AiChatVoicePlayer> {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _player.onPlayerStateChanged.listen((s) {
      if (mounted) setState(() => _isPlaying = s == PlayerState.playing);
    });
    _player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });
    _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _player.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _position = Duration.zero;
        });
      }
    });
    _preloadDuration();
  }

  Future<void> _preloadDuration() async {
    final src = widget.audioSource;
    if (src == null || src.isEmpty) return;
    try {
      if (src.startsWith('http')) {
        await _player.setSourceUrl(src);
      } else if (File(src).existsSync()) {
        await _player.setSourceDeviceFile(src);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    final src = widget.audioSource;
    if (src == null || src.isEmpty) return;
    try {
      if (_isPlaying) {
        await _player.pause();
      } else {
        if (src.startsWith('http')) {
          await _player.play(UrlSource(src));
        } else if (File(src).existsSync()) {
          await _player.play(DeviceFileSource(src));
        }
      }
    } catch (_) {}
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final fg = widget.isUser ? AppColor.white : AppColor.primaryBlue;
    final totalMs = _duration.inMilliseconds;
    final progress = totalMs > 0
        ? (_position.inMilliseconds / totalMs).clamp(0.0, 1.0)
        : 0.0;
    return SizedBox(
      width: 210,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: _togglePlay,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: fg.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: fg,
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 4,
                    backgroundColor: fg.withValues(alpha: 0.25),
                    valueColor: AlwaysStoppedAnimation<Color>(fg),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _isPlaying || _position > Duration.zero
                          ? _fmt(_position)
                          : (_duration > Duration.zero ? _fmt(_duration) : 'Voice Note'),
                      style: AppTypography.bodySmall.copyWith(color: fg, fontSize: 11),
                    ),
                    Icon(Icons.graphic_eq_rounded, size: 15, color: fg),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

