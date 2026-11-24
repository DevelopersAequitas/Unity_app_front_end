import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/media_url_utils.dart';

class GalleryAlbumCollage extends StatelessWidget {
  final List<String> images;
  final int totalPhotos;
  final bool isVideo;

  const GalleryAlbumCollage({
    super.key,
    required this.images,
    required this.totalPhotos,
    this.isVideo = false,
  });

  @override
  Widget build(BuildContext context) {
    if (images.length >= 4) {
      return Row(
        children: [
          Expanded(
            child: Column(
              children: [
                Expanded(child: _buildTile(images[0])),
                const SizedBox(height: 2),
                Expanded(child: _buildTile(images[2])),
              ],
            ),
          ),
          const SizedBox(width: 2),
          Expanded(
            child: Column(
              children: [
                Expanded(child: _buildTile(images[1])),
                const SizedBox(height: 2),
                Expanded(
                  child: _buildTile(
                    images[3],
                    overlay: (totalPhotos > 4)
                        ? Container(
                            color: Colors.black.withValues(alpha: 0.55),
                            alignment: Alignment.center,
                            child: Text(
                              '+${totalPhotos - 3}',
                              style: AppTypography.labelLarge.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    } else if (images.length == 3) {
      return Row(
        children: [
          Expanded(child: _buildTile(images[0])),
          const SizedBox(width: 2),
          Expanded(
            child: Column(
              children: [
                Expanded(child: _buildTile(images[1])),
                const SizedBox(height: 2),
                Expanded(child: _buildTile(images[2])),
              ],
            ),
          ),
        ],
      );
    } else if (images.length == 2) {
      return Row(
        children: [
          Expanded(child: _buildTile(images[0])),
          const SizedBox(width: 2),
          Expanded(child: _buildTile(images[1])),
        ],
      );
    } else if (images.length == 1) {
      return _buildTile(images[0]);
    }

    if (isVideo) {
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
          ),
        ),
        child: Center(
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.35),
                width: 1.5,
              ),
            ),
            child: const Icon(
              Icons.play_arrow_rounded,
              size: 28,
              color: Colors.white,
            ),
          ),
        ),
      );
    }

    return Container(
      color: AppColor.lightSurfaceSubtle,
      child: const Center(
        child: Icon(Icons.photo_library_outlined, size: 28, color: AppColor.lightTextDisabled),
      ),
    );
  }

  Widget _buildTile(String url, {Widget? overlay}) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CachedNetworkImage(
          imageUrl: url,
          httpHeaders: MediaUrlUtils.authHeaders,
          fit: BoxFit.cover,
          placeholder: (_, _) => Container(color: AppColor.lightSurfaceSubtle),
          errorWidget: (_, _, _) => Container(
            color: AppColor.lightSurfaceSubtle,
            child: const Icon(Icons.image_outlined, size: 20, color: AppColor.lightTextDisabled),
          ),
        ),
        ?overlay,
      ],
    );
  }
}
