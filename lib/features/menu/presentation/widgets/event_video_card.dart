import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/media_url_utils.dart';

class EventVideoCard extends StatefulWidget {
  final String title;
  final String? subtitle;
  final String videoUrl;
  final String? thumbUrl;
  final VoidCallback onPlay;

  const EventVideoCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.videoUrl,
    this.thumbUrl,
    required this.onPlay,
  });

  @override
  State<EventVideoCard> createState() => _EventVideoCardState();
}

class _EventVideoCardState extends State<EventVideoCard> {
  VideoPlayerController? _controller;
  bool _initialized = false;

  String? get _effectiveThumbUrl {
    final explicit = widget.thumbUrl?.trim();
    if (explicit != null && explicit.isNotEmpty) return explicit;
    final regExp = RegExp(r'(?:youtube\.com\/(?:[^\/\n\s]+\/\S+\/|(?:v|e(?:mbed)?)\/|\S*?[?&]v=)|youtu\.be\/)([a-zA-Z0-9_-]{11})');
    final id = regExp.firstMatch(widget.videoUrl)?.group(1);
    return id != null ? 'https://img.youtube.com/vi/$id/hqdefault.jpg' : null;
  }

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  @override
  void didUpdateWidget(covariant EventVideoCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl || oldWidget.thumbUrl != widget.thumbUrl) {
      _disposeController();
      _initVideo();
    }
  }

  void _initVideo() {
    if (_effectiveThumbUrl == null && widget.videoUrl.isNotEmpty && !widget.videoUrl.contains('youtube')) {
      try {
        final uri = Uri.parse(MediaUrlUtils.resolve(widget.videoUrl.trim()));
        _controller = VideoPlayerController.networkUrl(
          uri,
          httpHeaders: MediaUrlUtils.authHeaders ?? const {},
        )..initialize().then((_) async {
            if (_controller != null && mounted) {
              final dur = _controller!.value.duration;
              final target = dur > const Duration(milliseconds: 1000)
                  ? const Duration(milliseconds: 1000)
                  : (dur > const Duration(milliseconds: 300)
                      ? const Duration(milliseconds: 300)
                      : Duration.zero);
              if (target > Duration.zero) {
                await _controller!.seekTo(target);
                await _controller!.pause();
              }
              if (mounted) setState(() => _initialized = true);
            }
          }).catchError((_) {});
      } catch (_) {}
    }
  }

  void _disposeController() {
    _controller?.dispose();
    _controller = null;
    _initialized = false;
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final thumb = _effectiveThumbUrl;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppColor.darkBorder : AppColor.lightBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onPlay,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 180,
              width: double.infinity,
              color: const Color(0xFF10121A),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (thumb != null && thumb.isNotEmpty)
                    Positioned.fill(
                      child: CachedNetworkImage(
                        imageUrl: thumb,
                        httpHeaders: MediaUrlUtils.authHeaders,
                        fit: BoxFit.cover,
                        errorWidget: (_, _, _) => const Icon(Icons.videocam_outlined, size: 40, color: Colors.white38),
                      ),
                    )
                  else if (_initialized && _controller != null)
                    Positioned.fill(
                      child: FittedBox(
                        fit: BoxFit.cover,
                        clipBehavior: Clip.hardEdge,
                        child: SizedBox(
                          width: _controller!.value.size.width > 0 ? _controller!.value.size.width : 16,
                          height: _controller!.value.size.height > 0 ? _controller!.value.size.height : 9,
                          child: VideoPlayer(_controller!),
                        ),
                      ),
                    )
                  else
                    const Center(child: Icon(Icons.videocam_outlined, size: 44, color: Colors.white30)),
                  Positioned.fill(
                    child: Container(color: Colors.black.withValues(alpha: 0.3)),
                  ),
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.8), width: 1.5),
                    ),
                    child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 30),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: AppTypography.bodyLarge.copyWith(
                      fontWeight: FontWeight.w500,
                      color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (widget.subtitle?.isNotEmpty ?? false) ...[
                    const SizedBox(height: 4),
                    Text(
                      widget.subtitle!,
                      style: AppTypography.bodySmall.copyWith(
                        color: isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
