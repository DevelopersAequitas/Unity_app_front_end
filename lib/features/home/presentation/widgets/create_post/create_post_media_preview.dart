import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../../../../core/theme/app_color.dart';
import '../../../../../core/theme/app_typography.dart';

class CreatePostMediaPreview extends StatelessWidget {
  final File file;
  final String mediaType;
  final VideoPlayerController? videoPlayerController;
  final Duration? videoDuration;
  final bool isSubmitting;
  final bool isDark;
  final VoidCallback onRemove;
  final VoidCallback? onToggleVideoPlayback;
  final VoidCallback? onRotate;
  final VoidCallback? onRotateLeft;
  final int rotationQuarterTurns;

  const CreatePostMediaPreview({
    super.key,
    required this.file,
    required this.mediaType,
    required this.videoPlayerController,
    required this.videoDuration,
    required this.isSubmitting,
    required this.isDark,
    required this.onRemove,
    this.onToggleVideoPlayback,
    this.onRotate,
    this.onRotateLeft,
    this.rotationQuarterTurns = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: AspectRatio(
        aspectRatio: 4 / 5,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (mediaType == 'image')
              Container(
                color: Colors.black,
                width: double.infinity,
                height: double.infinity,
                alignment: Alignment.center,
                child: RotatedBox(
                  quarterTurns: rotationQuarterTurns,
                  child: Image.file(
                    file,
                    key: ValueKey(file.path),
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.contain,
                    alignment: Alignment.center,
                  ),
                ),
              )
            else if (videoPlayerController != null &&
                videoPlayerController!.value.isInitialized)
              GestureDetector(
                onTap: onToggleVideoPlayback,
                child: Container(
                  color: Colors.black,
                  width: double.infinity,
                  height: double.infinity,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.expand(
                        child: FittedBox(
                          fit: BoxFit.contain,
                          clipBehavior: Clip.hardEdge,
                          child: SizedBox(
                            width: videoPlayerController!.value.size.width > 0
                                ? videoPlayerController!.value.size.width
                                : 400,
                            height: videoPlayerController!.value.size.height > 0
                                ? videoPlayerController!.value.size.height
                                : 500,
                            child: VideoPlayer(videoPlayerController!),
                          ),
                        ),
                      ),
                      if (!videoPlayerController!.value.isPlaying)
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.6),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                    ],
                  ),
                ),
              )
            else
              Container(
                color: Colors.black87,
                child: const Center(
                  child: Icon(
                    Icons.videocam_rounded,
                    color: Colors.white70,
                    size: 40,
                  ),
                ),
              ),

            // Duration Badge
            if (mediaType == 'video' && videoDuration != null)
              Positioned(
                bottom: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.videocam_rounded,
                        color: Colors.white,
                        size: 12,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${videoDuration!.inMinutes}:${(videoDuration!.inSeconds % 60).toString().padLeft(2, '0')}',
                        style: AppTypography.labelSmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Top-Right Close Button
            Positioned(
              top: 10,
              right: 10,
              child: Tooltip(
                message: 'Remove',
                child: InkWell(
                  onTap: isSubmitting ? null : onRemove,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white24, width: 0.8),
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                      size: 17,
                    ),
                  ),
                ),
              ),
            ),

            // Bottom Rotate Buttons
            if (mediaType == 'image' &&
                (onRotate != null || onRotateLeft != null))
              Positioned(
                bottom: 12,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white24, width: 0.8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (onRotateLeft != null) ...[
                        Tooltip(
                          message: 'Rotate Left',
                          child: InkWell(
                            onTap: isSubmitting ? null : onRotateLeft,
                            borderRadius: BorderRadius.circular(24),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              child: Icon(
                                Icons.rotate_left_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                        if (onRotate != null)
                          Container(
                            width: 1,
                            height: 18,
                            color: Colors.white24,
                          ),
                      ],
                      if (onRotate != null)
                        Tooltip(
                          message: 'Rotate Right',
                          child: InkWell(
                            onTap: isSubmitting ? null : onRotate,
                            borderRadius: BorderRadius.circular(24),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.rotate_right_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  const Text(
                                    'Rotate',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if ((rotationQuarterTurns % 4) != 0) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColor.primaryBlue,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        '${(rotationQuarterTurns % 4) * 90}°',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        )
                      else if ((rotationQuarterTurns % 4) != 0)
                        Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColor.primaryBlue,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${(rotationQuarterTurns % 4) * 90}°',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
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
}
