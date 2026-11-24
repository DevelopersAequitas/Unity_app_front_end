import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/media_url_utils.dart';
import 'gallery_album_collage.dart';

class GalleryAlbumCard extends StatelessWidget {
  final String title;
  final int photoCount;
  final int videoCount;
  final String? eventDate;
  final String coverUrl;
  final List<String> previewImages;
  final bool showPhotoCount;
  final bool showVideoCount;
  final bool isVideoAlbum;
  final VoidCallback onTap;

  const GalleryAlbumCard({
    super.key,
    required this.title,
    this.photoCount = 0,
    this.videoCount = 0,
    this.eventDate,
    required this.coverUrl,
    this.previewImages = const [],
    this.showPhotoCount = true,
    this.showVideoCount = true,
    this.isVideoAlbum = false,
    required this.onTap,
  });

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    try {
      final dt = DateTime.parse(raw).toLocal();
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return raw.split('T').first;
    }
  }

  List<String> _buildResolvedPreviews() {
    final list = <String>[];
    for (final raw in previewImages) {
      final res = MediaUrlUtils.resolve(raw);
      if (res.isNotEmpty && !list.contains(res)) list.add(res);
    }
    if (coverUrl.isNotEmpty) {
      final resCover = MediaUrlUtils.resolve(coverUrl);
      if (resCover.isNotEmpty && !list.contains(resCover)) list.insert(0, resCover);
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = _formatDate(eventDate);
    final validPreviews = _buildResolvedPreviews();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColor.lightSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColor.lightBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                    child: GalleryAlbumCollage(
                      images: validPreviews,
                      totalPhotos: isVideoAlbum ? videoCount : photoCount,
                      isVideo: isVideoAlbum,
                    ),
                  ),
                  if (isVideoAlbum)
                    Center(
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 24),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColor.lightTextPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (showPhotoCount && photoCount > 0)
                        _buildCountBadge(
                          icon: Icons.photo_library_outlined,
                          label: '$photoCount ${photoCount == 1 ? 'Photo' : 'Photos'}',
                          color: AppColor.primaryBlue,
                        ),
                      if (showPhotoCount && photoCount > 0 && showVideoCount && videoCount > 0)
                        const SizedBox(width: 4),
                      if (showVideoCount && videoCount > 0)
                        _buildCountBadge(
                          icon: Icons.videocam_outlined,
                          label: '$videoCount ${videoCount == 1 ? 'Video' : 'Videos'}',
                          color: AppColor.primaryPink,
                        ),
                    ],
                  ),
                  if (formattedDate.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      formattedDate,
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColor.lightTextTertiary,
                        fontSize: 10,
                      ),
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

  Widget _buildCountBadge({required IconData icon, required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 2),
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
