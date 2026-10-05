import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_compress/video_compress.dart';
import 'package:video_player/video_player.dart';
import '../theme/app_color.dart';
import '../theme/app_typography.dart';

/// Interactive modal sheet to trim/select a 60-second window from a longer video
/// with rich playback controls, start-point guidance, fine-tuning nudge tools,
/// and smooth real-time scrubbing.
class VideoTrimmerSheet extends StatefulWidget {
  final File videoFile;
  final int maxDurationSeconds;

  const VideoTrimmerSheet({
    super.key,
    required this.videoFile,
    this.maxDurationSeconds = 60,
  });

  /// Opens the trimmer modal and returns the trimmed [File], or null if canceled.
  static Future<File?> show(
    BuildContext context, {
    required File videoFile,
    int maxDurationSeconds = 60,
  }) {
    return showModalBottomSheet<File>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: false,
      isDismissible: false,
      builder: (ctx) => VideoTrimmerSheet(
        videoFile: videoFile,
        maxDurationSeconds: maxDurationSeconds,
      ),
    );
  }

  @override
  State<VideoTrimmerSheet> createState() => _VideoTrimmerSheetState();
}

class _VideoTrimmerSheetState extends State<VideoTrimmerSheet> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isProcessing = false;
  String _processingStatus = '';

  int _totalDurationSeconds = 0;
  double _startSecond = 0.0;
  double _endSecond = 60.0;
  double _currentPositionSecond = 0.0;

  bool _isPlaying = false;
  bool _isMuted = false;
  bool _isDraggingSlider = false;
  DateTime _lastSeekTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    try {
      final controller = VideoPlayerController.file(widget.videoFile);
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }

      final totalSec = controller.value.duration.inSeconds;
      final initialEnd = totalSec < widget.maxDurationSeconds
          ? totalSec.toDouble()
          : widget.maxDurationSeconds.toDouble();

      setState(() {
        _controller = controller;
        _isInitialized = true;
        _totalDurationSeconds = totalSec;
        _startSecond = 0.0;
        _endSecond = initialEnd;
        _currentPositionSecond = 0.0;
        _isPlaying = true;
      });

      _controller!.addListener(_onPlayerTick);
      _controller!.play();
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop(null);
      }
    }
  }

  void _onPlayerTick() {
    if (!mounted || _controller == null || !_controller!.value.isInitialized) {
      return;
    }

    if (_isDraggingSlider) return;

    final currentPos = _controller!.value.position.inMilliseconds / 1000.0;
    final endSec = _endSecond.clamp(0.0, _totalDurationSeconds.toDouble());

    // Loop back to startSecond when it reaches the end of the selected segment window
    if (currentPos >= endSec || currentPos < _startSecond - 0.5) {
      _controller!.seekTo(
        Duration(milliseconds: (_startSecond * 1000).round()),
      );
      if (!_controller!.value.isPlaying) {
        _controller!.play();
      }
    }

    if (mounted) {
      setState(() {
        _currentPositionSecond = currentPos;
        _isPlaying = _controller!.value.isPlaying;
      });
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_onPlayerTick);
    _controller?.dispose();
    super.dispose();
  }

  String _formatTime(double seconds) {
    final s = seconds.clamp(0.0, 86400.0).floor();
    final mins = s ~/ 60;
    final remSecs = s % 60;
    return '${mins.toString().padLeft(2, '0')}:${remSecs.toString().padLeft(2, '0')}';
  }

  void _togglePlayPause() {
    if (_controller == null || !_controller!.value.isInitialized) return;
    setState(() {
      if (_controller!.value.isPlaying) {
        _controller!.pause();
        _isPlaying = false;
      } else {
        final currentPos = _controller!.value.position.inMilliseconds / 1000.0;
        if (currentPos >= _endSecond || currentPos < _startSecond) {
          _controller!.seekTo(
            Duration(milliseconds: (_startSecond * 1000).round()),
          );
        }
        _controller!.play();
        _isPlaying = true;
      }
    });
  }

  void _toggleMute() {
    if (_controller == null) return;
    setState(() {
      _isMuted = !_isMuted;
      _controller!.setVolume(_isMuted ? 0.0 : 1.0);
    });
  }

  void _jumpToStartAndPlay({bool autoPlay = true}) {
    if (_controller == null || !_controller!.value.isInitialized) return;
    _controller!.seekTo(
      Duration(milliseconds: (_startSecond * 1000).round()),
    );
    if (autoPlay) {
      _controller!.play();
      setState(() => _isPlaying = true);
    } else {
      _controller!.pause();
      setState(() => _isPlaying = false);
    }
  }

  void _seekToThrottled(double seconds) {
    final now = DateTime.now();
    if (now.difference(_lastSeekTime).inMilliseconds > 70) {
      _lastSeekTime = now;
      _controller?.seekTo(
        Duration(milliseconds: (seconds * 1000).round()),
      );
    }
  }

  void _nudgeStart(double deltaSeconds) {
    final maxTotal = _totalDurationSeconds.toDouble();
    if (maxTotal <= 0) return;

    final windowLen = (_endSecond - _startSecond).clamp(
      1.0,
      widget.maxDurationSeconds.toDouble(),
    );

    double newStart = (_startSecond + deltaSeconds).clamp(
      0.0,
      (maxTotal - 1.0).clamp(0.0, maxTotal),
    );

    double newEnd = newStart + windowLen;
    if (newEnd > maxTotal) {
      newEnd = maxTotal;
      newStart = (newEnd - windowLen).clamp(0.0, maxTotal);
    }

    setState(() {
      _startSecond = newStart;
      _endSecond = newEnd;
    });

    _jumpToStartAndPlay(autoPlay: false);
  }

  void _applyPreset(String type) {
    final maxTotal = _totalDurationSeconds.toDouble();
    if (maxTotal <= 0) return;

    final windowLen = widget.maxDurationSeconds.toDouble().clamp(1.0, maxTotal);
    double newStart = 0.0;
    double newEnd = windowLen;

    if (type == 'start') {
      newStart = 0.0;
      newEnd = windowLen;
    } else if (type == 'middle') {
      newStart = ((maxTotal - windowLen) / 2).clamp(0.0, maxTotal);
      newEnd = (newStart + windowLen).clamp(newStart + 1.0, maxTotal);
    } else if (type == 'end') {
      newStart = (maxTotal - windowLen).clamp(0.0, maxTotal);
      newEnd = maxTotal;
    }

    setState(() {
      _startSecond = newStart;
      _endSecond = newEnd;
    });

    _jumpToStartAndPlay(autoPlay: false);
  }

  Future<void> _trimAndConfirm() async {
    if (_isProcessing) return;

    final startSecInt = _startSecond.round();
    final endSecInt = _endSecond.round();
    final durationSecInt = endSecInt - startSecInt;

    setState(() {
      _isProcessing = true;
      _processingStatus = 'Trimming video to ${durationSecInt}s...';
    });

    _controller?.pause();

    try {
      // Clear old compression cache to prevent stale video file collisions
      await VideoCompress.deleteAllCache();

      // Retrieve accurate total video duration
      int totalSec = _totalDurationSeconds;
      try {
        final mediaInfo = await VideoCompress.getMediaInfo(widget.videoFile.path);
        if (mediaInfo.duration != null && mediaInfo.duration! > 0) {
          totalSec = (mediaInfo.duration! / 1000).round();
        }
      } catch (_) {}

      // On Android, VideoCompressPlugin.kt passes the "duration" argument directly
      // into Transcoder's TrimDataSource(source, trimStartUs, trimEndUs).
      // In TrimDataSource, the 3rd parameter is "trimEndUs" (how much to trim off
      // the END of the media), NOT the clip length!
      // When 60s was passed directly on Android, it trimmed 60s off the END,
      // which reduced the output video to 1 second!
      // To get a clip from startSecInt to endSecInt on Android:
      // trimEndFromBack = totalDuration - endSecInt
      // On iOS, SwiftVideoCompressPlugin.swift expects duration to be the clip length.
      int? durationToPass;
      if (Platform.isAndroid) {
        final trimEndFromBack = totalSec - endSecInt;
        durationToPass = trimEndFromBack > 0 ? trimEndFromBack : null;
      } else {
        durationToPass = durationSecInt > 0 ? durationSecInt : null;
      }

      final info = await VideoCompress.compressVideo(
        widget.videoFile.path,
        quality: VideoQuality.MediumQuality,
        startTime: startSecInt > 0 ? startSecInt : null,
        duration: durationToPass,
        deleteOrigin: false,
        includeAudio: true,
      );

      if (!mounted) return;

      if (info != null && info.file != null) {
        final file = info.file!;
        final exists = await file.exists();
        final length = exists ? await file.length() : 0;
        if (mounted && exists && length > 0) {
          Navigator.of(context).pop(file);
          return;
        }
      }

      if (!mounted) return;
      // Fallback to original file if compression failed
      Navigator.of(context).pop(widget.videoFile);
    } catch (e) {
      debugPrint('[VideoTrimmerSheet] Compression error: $e');
      if (!mounted) return;
      // Fallback
      Navigator.of(context).pop(widget.videoFile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final maxTotal = _totalDurationSeconds.toDouble();
    final endSecond = _endSecond.clamp(0.0, maxTotal);
    final clipDuration = (endSecond - _startSecond).round();

    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF11141C) : AppColor.lightSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: _isProcessing
            ? _buildProcessingView()
            : Column(
                children: [
                  // Top Handle & Header
                  const SizedBox(height: 12),
                  Container(
                    width: 42,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white24 : AppColor.lightBorder,
                      borderRadius: BorderRadius.circular(2.5),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Header bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: AppColor.primaryBlue.withValues(
                                  alpha: 0.12,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.movie_edit,
                                color: AppColor.primaryBlue,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Select 60s Segment',
                                  style: AppTypography.titleMedium.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                    color: isDark
                                        ? Colors.white
                                        : AppColor.lightTextPrimary,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  'Choose where your intro video starts',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark
                                        ? Colors.white60
                                        : AppColor.lightTextTertiary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(null),
                          icon: Icon(
                            Icons.close_rounded,
                            color: isDark
                                ? Colors.white70
                                : AppColor.lightTextSecondary,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),

                  // Video Preview Section with Embedded Controls
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: _buildVideoPlayerArea(isDark, maxTotal, endSecond),
                  ),

                  // Trimming Range & Start-Point Details Controls Panel
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. "Video Starts From Here" Highlight Card
                          _buildStartPointCallout(isDark, endSecond, clipDuration),
                          const SizedBox(height: 12),

                          // 2. Timeline Range Slider with Labels
                          _buildTimelineSlider(isDark, maxTotal),
                          const SizedBox(height: 12),

                          // 3. Fine-Tune Nudge & Quick Presets
                          _buildFineTuneAndPresets(isDark),
                          const SizedBox(height: 16),

                          // 4. Confirm & Trim Button
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _isInitialized ? _trimAndConfirm : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColor.primaryBlue,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.check_circle_rounded, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Use This ${clipDuration}s Clip (${_formatTime(_startSecond)} - ${_formatTime(endSecond)})',
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  /// Interactive Video Player preview with on-screen controls, mute toggle,
  /// segment progress bar, play/pause and replay controls.
  Widget _buildVideoPlayerArea(bool isDark, double maxTotal, double endSecond) {
    final segmentDuration = (endSecond - _startSecond).clamp(1.0, 86400.0);
    final relativePosition =
        (_currentPositionSecond - _startSecond).clamp(0.0, segmentDuration);
    final segmentProgress = (relativePosition / segmentDuration).clamp(0.0, 1.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 220,
        width: double.infinity,
        color: Colors.black,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Video view
            if (_isInitialized && _controller != null)
              Center(
                child: AspectRatio(
                  aspectRatio: _controller!.value.aspectRatio > 0
                      ? _controller!.value.aspectRatio
                      : (16 / 9),
                  child: VideoPlayer(_controller!),
                ),
              )
            else
              const Center(
                child: CircularProgressIndicator(
                  color: AppColor.primaryBlue,
                ),
              ),

            // Tap gesture over whole video to toggle play/pause
            if (_isInitialized && _controller != null)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _togglePlayPause,
                  child: Center(
                    child: AnimatedOpacity(
                      opacity: _isPlaying ? 0.0 : 1.0,
                      duration: const Duration(milliseconds: 180),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.4),
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 38,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // Top Bar: Total Duration + Audio Mute Toggle
            Positioned(
              top: 10,
              left: 10,
              right: 10,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.70),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.20),
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.timer_outlined,
                          color: Colors.white70,
                          size: 13,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Total: ${_formatTime(maxTotal)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Mute / Unmute Toggle Button
                  GestureDetector(
                    onTap: _toggleMute,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.70),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.20),
                          width: 0.8,
                        ),
                      ),
                      child: Icon(
                        _isMuted
                            ? Icons.volume_off_rounded
                            : Icons.volume_up_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom Control Strip Overlaid on Video
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.85),
                      Colors.black.withValues(alpha: 0.40),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Segment Progress Bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: segmentProgress,
                        minHeight: 3,
                        backgroundColor: Colors.white24,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColor.primaryBlue,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Controls Row
                    Row(
                      children: [
                        // Play/Pause icon button
                        GestureDetector(
                          onTap: _togglePlayPause,
                          child: Icon(
                            _isPlaying
                                ? Icons.pause_circle_filled_rounded
                                : Icons.play_circle_fill_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Replay from start of segment
                        GestureDetector(
                          onTap: () => _jumpToStartAndPlay(autoPlay: true),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.replay_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Time position inside segment
                        Text(
                          '${_formatTime(relativePosition)} / ${_formatTime(segmentDuration)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '(at ${_formatTime(_currentPositionSecond)})',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.60),
                            fontSize: 10.5,
                          ),
                        ),
                        const Spacer(),

                        // "Intro Preview" indicator badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColor.primaryBlue.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColor.primaryBlue.withValues(alpha: 0.6),
                              width: 0.8,
                            ),
                          ),
                          child: const Text(
                            'Previewing',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Prominent Card showing where the video will start, with explanation
  /// and an instant "Preview from Start" action button.
  Widget _buildStartPointCallout(
    bool isDark,
    double endSecond,
    int clipDuration,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1E222D)
            : AppColor.primaryBlue.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColor.primaryBlue.withValues(alpha: 0.30),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: AppColor.brandGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 15,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Video Starts At: ',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? Colors.white70
                                : AppColor.lightTextSecondary,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColor.primaryBlue,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _formatTime(_startSecond),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '➔ ${_formatTime(endSecond)}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? Colors.white60
                                : AppColor.lightTextTertiary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  gradient: AppColor.brandGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${clipDuration}s Clip',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 14,
                color: AppColor.primaryBlue,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Your intro video will begin playing right here at ${_formatTime(_startSecond)}. Preview frame above shows this opening moment.',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.3,
                    color: isDark
                        ? Colors.white70
                        : AppColor.lightTextSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              // Direct button to preview from start
              GestureDetector(
                onTap: () => _jumpToStartAndPlay(autoPlay: true),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.primaryBlue.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColor.primaryBlue.withValues(alpha: 0.35),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.play_arrow_rounded,
                        size: 13,
                        color: AppColor.primaryBlue,
                      ),
                      SizedBox(width: 3),
                      Text(
                        'Play Start',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColor.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Timeline Slider with start/end thumbs and active window highlight
  Widget _buildTimelineSlider(bool isDark, double maxTotal) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Drag handles to choose segment window:',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white70 : AppColor.lightTextSecondary,
              ),
            ),
            Text(
              'Max ${widget.maxDurationSeconds}s',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColor.primaryBlue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),

        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColor.primaryBlue,
            inactiveTrackColor:
                isDark ? Colors.white12 : AppColor.lightBorder,
            thumbColor: AppColor.primaryBlue,
            overlayColor: AppColor.primaryBlue.withValues(alpha: 0.15),
            trackHeight: 6,
            rangeThumbShape: const RoundRangeSliderThumbShape(
              enabledThumbRadius: 10,
            ),
          ),
          child: RangeSlider(
            values: RangeValues(
              _startSecond.clamp(0.0, maxTotal),
              _endSecond.clamp(0.0, maxTotal),
            ),
            min: 0.0,
            max: maxTotal > 0 ? maxTotal : 1.0,
            divisions: maxTotal > 0 ? maxTotal.toInt() : 1,
            onChangeStart: (_) {
              setState(() => _isDraggingSlider = true);
            },
            onChanged: maxTotal > 0
                ? (val) {
                    double newStart = val.start;
                    double newEnd = val.end;

                    // Enforce minimum distance of 1s
                    if (newEnd - newStart < 1.0) {
                      if (newStart != _startSecond) {
                        newStart = newEnd - 1.0;
                      } else {
                        newEnd = newStart + 1.0;
                      }
                    }

                    // Enforce max duration limit
                    if (newEnd - newStart > widget.maxDurationSeconds) {
                      if (newStart != _startSecond) {
                        newEnd =
                            newStart + widget.maxDurationSeconds.toDouble();
                      } else {
                        newStart =
                            newEnd - widget.maxDurationSeconds.toDouble();
                      }
                    }

                    newStart = newStart.clamp(0.0, maxTotal);
                    newEnd = newEnd.clamp(0.0, maxTotal);

                    setState(() {
                      _startSecond = newStart;
                      _endSecond = newEnd;
                    });

                    // Live smooth seek while sliding
                    _seekToThrottled(newStart);
                  }
                : null,
            onChangeEnd: (_) {
              setState(() => _isDraggingSlider = false);
              // Pause and lock preview frame on the selected start point
              _jumpToStartAndPlay(autoPlay: false);
            },
          ),
        ),

        // Start / End limits timestamps
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '00:00',
              style: TextStyle(
                fontSize: 11,
                color: isDark ? Colors.white38 : AppColor.lightTextTertiary,
              ),
            ),
            Text(
              'Starts: ${_formatTime(_startSecond)}',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColor.primaryBlue,
              ),
            ),
            Text(
              _formatTime(maxTotal),
              style: TextStyle(
                fontSize: 11,
                color: isDark ? Colors.white38 : AppColor.lightTextTertiary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Fine-Tune Nudge buttons and Quick Preset chips to adjust the start frame effortlessly.
  Widget _buildFineTuneAndPresets(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Fine-tune Start Frame:',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white60 : AppColor.lightTextTertiary,
              ),
            ),
            Text(
              'Quick Presets:',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white60 : AppColor.lightTextTertiary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            // Nudge -5s
            _buildNudgeChip('-5s', () => _nudgeStart(-5.0), isDark),
            const SizedBox(width: 5),
            // Nudge -1s
            _buildNudgeChip('-1s', () => _nudgeStart(-1.0), isDark),
            const SizedBox(width: 5),
            // Nudge +1s
            _buildNudgeChip('+1s', () => _nudgeStart(1.0), isDark),
            const SizedBox(width: 5),
            // Nudge +5s
            _buildNudgeChip('+5s', () => _nudgeStart(5.0), isDark),

            const Spacer(),

            // Preset: First 60s
            _buildPresetChip('First 60s', () => _applyPreset('start'), isDark),
            const SizedBox(width: 5),
            // Preset: Middle
            _buildPresetChip('Middle', () => _applyPreset('middle'), isDark),
          ],
        ),
      ],
    );
  }

  Widget _buildNudgeChip(String label, VoidCallback onTap, bool isDark) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E222D) : AppColor.lightBackground,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDark ? Colors.white12 : AppColor.lightBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white70 : AppColor.lightTextPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildPresetChip(String label, VoidCallback onTap, bool isDark) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: AppColor.primaryBlue.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppColor.primaryBlue.withValues(alpha: 0.30),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColor.primaryBlue,
          ),
        ),
      ),
    );
  }

  Widget _buildProcessingView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColor.primaryBlue),
            const SizedBox(height: 20),
            Text(
              _processingStatus,
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Optimizing and cutting selected clip. Please wait...',
              style: AppTypography.bodySmall.copyWith(
                color: AppColor.lightTextTertiary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
