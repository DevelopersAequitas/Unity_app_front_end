import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_compress/video_compress.dart';
import 'package:video_player/video_player.dart';
import '../theme/app_color.dart';
import '../theme/app_typography.dart';

/// Interactive modal sheet to trim/select a 60-second window from a longer video.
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
      setState(() {
        _controller = controller;
        _isInitialized = true;
        _totalDurationSeconds = totalSec;
        _startSecond = 0.0;
        _endSecond = totalSec < widget.maxDurationSeconds
            ? totalSec.toDouble()
            : widget.maxDurationSeconds.toDouble();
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

    final currentPos = _controller!.value.position.inMilliseconds / 1000.0;
    final endSecond = _endSecond.clamp(
      0.0,
      _totalDurationSeconds.toDouble(),
    );

    // Loop back to startSecond when it reaches the end of the 60s window
    if (currentPos >= endSecond || currentPos < _startSecond) {
      _controller!.seekTo(
        Duration(milliseconds: (_startSecond * 1000).round()),
      );
      if (!_controller!.value.isPlaying) {
        _controller!.play();
      }
    }
    setState(() {});
  }

  @override
  void dispose() {
    _controller?.removeListener(_onPlayerTick);
    _controller?.dispose();
    super.dispose();
  }

  String _formatTime(double seconds) {
    final s = seconds.floor();
    final mins = s ~/ 60;
    final remSecs = s % 60;
    return '${mins.toString().padLeft(2, '0')}:${remSecs.toString().padLeft(2, '0')}';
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
      final info = await VideoCompress.compressVideo(
        widget.videoFile.path,
        quality: VideoQuality.MediumQuality,
        startTime: startSecInt > 0 ? startSecInt : null,
        duration: durationSecInt > 0 ? durationSecInt : null,
        deleteOrigin: false,
        includeAudio: true,
      );

      if (!mounted) return;

      if (info != null && info.file != null) {
        Navigator.of(context).pop(info.file);
      } else {
        // Fallback to original file if compression failed
        Navigator.of(context).pop(widget.videoFile);
      }
    } catch (e) {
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

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF14171F) : AppColor.lightSurface,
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
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white24 : AppColor.lightBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColor.primaryBlue.withValues(
                                  alpha: 0.12,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.cut_rounded,
                                color: AppColor.primaryBlue,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Select 60s Segment',
                              style: AppTypography.titleMedium.copyWith(
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? Colors.white
                                    : AppColor.lightTextPrimary,
                              ),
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

                  // Video Preview Section
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          color: Colors.black,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              if (_isInitialized && _controller != null)
                                AspectRatio(
                                  aspectRatio: _controller!.value.aspectRatio,
                                  child: VideoPlayer(_controller!),
                                )
                              else
                                const Center(
                                  child: CircularProgressIndicator(
                                    color: AppColor.primaryBlue,
                                  ),
                                ),

                              // Play / Pause Overlay on Tap
                              if (_isInitialized && _controller != null)
                                GestureDetector(
                                  behavior: HitTestBehavior.translucent,
                                  onTap: () {
                                    if (_controller!.value.isPlaying) {
                                      _controller!.pause();
                                    } else {
                                      _controller!.play();
                                    }
                                    setState(() {});
                                  },
                                  child: Container(
                                    color: Colors.transparent,
                                    child: Center(
                                      child: AnimatedOpacity(
                                        opacity: _controller!.value.isPlaying
                                            ? 0.0
                                            : 1.0,
                                        duration: const Duration(
                                          milliseconds: 200,
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: Colors.black54,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.play_arrow_rounded,
                                            color: Colors.white,
                                            size: 36,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                              // Duration Indicator Badge
                              Positioned(
                                top: 12,
                                left: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black87,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: Colors.white24,
                                      width: 0.8,
                                    ),
                                  ),
                                  child: Text(
                                    'Total: ${_formatTime(_totalDurationSeconds.toDouble())}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Trimming Range Control Panel
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Selected Window Info
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF1E222D)
                                : AppColor.lightBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isDark
                                  ? Colors.white12
                                  : AppColor.lightBorder,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Selected Window',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDark
                                          ? Colors.white54
                                          : AppColor.lightTextTertiary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${_formatTime(_startSecond)}  ➔  ${_formatTime(endSecond)}',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColor.primaryBlue,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  gradient: AppColor.brandGradient,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${(endSecond - _startSecond).round()}s Clip',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Timeline Slider
                        Text(
                          'Drag sliders to choose a segment (max ${widget.maxDurationSeconds}s):',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? Colors.white70
                                : AppColor.lightTextSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),

                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: AppColor.primaryBlue,
                            inactiveTrackColor: isDark
                                ? Colors.white12
                                : AppColor.lightBorder,
                            thumbColor: AppColor.primaryBlue,
                            overlayColor: AppColor.primaryBlue.withValues(
                              alpha: 0.15,
                            ),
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
                                        newEnd = newStart + widget.maxDurationSeconds.toDouble();
                                      } else {
                                        newStart = newEnd - widget.maxDurationSeconds.toDouble();
                                      }
                                    }

                                    // Clamp again just in case
                                    newStart = newStart.clamp(0.0, maxTotal);
                                    newEnd = newEnd.clamp(0.0, maxTotal);

                                    setState(() {
                                      _startSecond = newStart;
                                      _endSecond = newEnd;
                                    });
                                    _controller?.seekTo(
                                      Duration(
                                        milliseconds: (newStart * 1000).round(),
                                      ),
                                    );
                                  }
                                : null,
                          ),
                        ),

                        // Start / End limits text
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '00:00',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? Colors.white38
                                    : AppColor.lightTextTertiary,
                              ),
                            ),
                            Text(
                              _formatTime(_totalDurationSeconds.toDouble()),
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? Colors.white38
                                    : AppColor.lightTextTertiary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Confirm & Trim Button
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
                              children: const [
                                Icon(Icons.check_rounded, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'Use This 60 Seconds',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ],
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
