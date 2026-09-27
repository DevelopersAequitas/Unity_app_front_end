import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/media_url_utils.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../profile/presentation/widgets/intro_video_player_dialog.dart';
import '../widgets/event_video_card.dart';

enum GalleryDetailMode { all, photosOnly, videosOnly }

class EventGalleryDetailScreen extends StatefulWidget {
  final String eventId;
  final String title;
  final GalleryDetailMode mode;

  const EventGalleryDetailScreen({
    super.key,
    required this.eventId,
    required this.title,
    this.mode = GalleryDetailMode.all,
  });

  @override
  State<EventGalleryDetailScreen> createState() => _EventGalleryDetailScreenState();
}

class _EventGalleryDetailScreenState extends State<EventGalleryDetailScreen> {
  final DioClient _dio = DioClient();
  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _photos = [];
  List<Map<String, dynamic>> _videos = [];
  late int _selectedFilter;

  @override
  void initState() {
    super.initState();
    if (widget.mode == GalleryDetailMode.photosOnly) {
      _selectedFilter = 1;
    } else if (widget.mode == GalleryDetailMode.videosOnly) {
      _selectedFilter = 2;
    } else {
      _selectedFilter = 0;
    }
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final res = await _dio.dio.get(ApiEndpoints.eventGalleryDetail(widget.eventId));
      final data = res.data;
      Map<String, dynamic> itemMap = {};
      if (data is Map<String, dynamic>) {
        itemMap = (data['data'] is Map<String, dynamic>) ? data['data'] as Map<String, dynamic> : data;
      }

      final mediaList = (itemMap['media'] as List? ?? itemMap['images'] as List? ?? []).whereType<Map>().toList();
      final List<Map<String, dynamic>> parsedPhotos = [];
      final List<Map<String, dynamic>> parsedVideos = [];

      for (final m in mediaList) {
        final type = (m['media_type'] ?? m['type'] ?? 'image').toString().toLowerCase();
        final rawUrl = (m['url'] ?? m['file_url'] ?? m['image_url'] ?? '').toString();
        final resolvedUrl = MediaUrlUtils.resolve(rawUrl);
        if (resolvedUrl.isEmpty) continue;

        if (type == 'video' || rawUrl.endsWith('.mp4') || rawUrl.contains('.mp4') || rawUrl.contains('youtube')) {
          parsedVideos.add({
            'title': m['caption']?.toString() ?? widget.title,
            'video_url': resolvedUrl,
            'thumbnail_url': MediaUrlUtils.resolve((m['thumbnail_url'] ?? itemMap['cover_url'] ?? '').toString()),
          });
        } else {
          parsedPhotos.add({
            'url': resolvedUrl,
            'caption': m['caption']?.toString(),
          });
        }
      }

      if (mounted) {
        setState(() {
          _photos = parsedPhotos;
          _videos = parsedVideos;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Unable to load album media.';
          _isLoading = false;
        });
      }
    }
  }

  void _openFullPhoto(int initialIndex) {
    final photoUrls = _photos.map((p) => p['url'].toString()).toList();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            iconTheme: const IconThemeData(color: Colors.white),
            elevation: 0,
          ),
          body: PageView.builder(
            controller: PageController(initialPage: initialIndex),
            itemCount: photoUrls.length,
            itemBuilder: (_, index) => Center(
              child: CachedNetworkImage(
                imageUrl: photoUrls[index],
                httpHeaders: MediaUrlUtils.authHeaders,
                fit: BoxFit.contain,
                placeholder: (_, _) => const Center(child: CircularProgressIndicator(color: AppColor.primaryBlue)),
                errorWidget: (_, _, _) => const Icon(Icons.broken_image_outlined, color: Colors.white54, size: 48),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _playVideo(String rawUrl, String title) {
    final resolved = MediaUrlUtils.resolve(rawUrl);
    if (resolved.contains('youtube.com') || resolved.contains('youtu.be')) {
      launchUrl(Uri.parse(resolved), mode: LaunchMode.externalApplication);
    } else {
      IntroVideoPlayerDialog.show(context, videoUrl: resolved, title: title);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasBoth = widget.mode == GalleryDetailMode.all && _photos.isNotEmpty && _videos.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColor.lightScaffoldBg,
      appBar: AppBar(
        title: Text(
          widget.title,
          style: AppTypography.titleMedium.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColor.lightTextPrimary,
          ),
        ),
        backgroundColor: AppColor.lightSurface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColor.lightTextPrimary),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColor.primaryBlue))
          : _errorMessage != null
              ? AppErrorView(
                  title: 'Unable to Load Media',
                  message: _errorMessage,
                  onRetry: _fetchDetail,
                  screenName: 'Album Detail',
                )
              : Column(
                  children: [
                    if (hasBoth) _buildFilterChips(),
                    Expanded(child: _buildContent()),
                  ],
                ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: AppColor.lightSurface,
      child: Row(
        children: [
          _buildChip('All (${_photos.length + _videos.length})', 0),
          const SizedBox(width: 8),
          _buildChip('Photos (${_photos.length})', 1),
          const SizedBox(width: 8),
          _buildChip('Videos (${_videos.length})', 2),
        ],
      ),
    );
  }

  Widget _buildChip(String label, int index) {
    final isSelected = _selectedFilter == index;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _selectedFilter = index),
      selectedColor: AppColor.primaryBlue,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColor.lightTextSecondary,
        fontWeight: FontWeight.w500,
        fontSize: 12.5,
      ),
    );
  }

  Widget _buildContent() {
    final showPhotos = widget.mode == GalleryDetailMode.photosOnly || (widget.mode == GalleryDetailMode.all && (_selectedFilter == 0 || _selectedFilter == 1));
    final showVideos = widget.mode == GalleryDetailMode.videosOnly || (widget.mode == GalleryDetailMode.all && (_selectedFilter == 0 || _selectedFilter == 2));

    if ((showPhotos && _photos.isEmpty) && (showVideos && _videos.isEmpty)) {
      return Center(
        child: Text(
          'No media available in this album.',
          style: AppTypography.bodyMedium.copyWith(color: AppColor.lightTextSecondary),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (showPhotos && _photos.isNotEmpty) ...[
          if (showVideos && _videos.isNotEmpty && widget.mode == GalleryDetailMode.all) ...[
            Text('Photos (${_photos.length})', style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),
          ],
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: _photos.length,
            itemBuilder: (context, index) {
              final url = _photos[index]['url'].toString();
              return InkWell(
                onTap: () => _openFullPhoto(index),
                borderRadius: BorderRadius.circular(8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: url,
                    httpHeaders: MediaUrlUtils.authHeaders,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => Container(color: AppColor.lightSurfaceSubtle),
                    errorWidget: (_, _, _) => Container(
                      color: AppColor.lightSurfaceSubtle,
                      child: const Icon(Icons.broken_image_outlined, color: AppColor.lightTextDisabled),
                    ),
                  ),
                ),
              );
            },
          ),
          if (showVideos && _videos.isNotEmpty && widget.mode == GalleryDetailMode.all) const SizedBox(height: 24),
        ],
        if (showVideos && _videos.isNotEmpty) ...[
          if (showPhotos && _photos.isNotEmpty && widget.mode == GalleryDetailMode.all) ...[
            Text('Videos (${_videos.length})', style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),
          ],
          ...List.generate(_videos.length, (index) {
            final v = _videos[index];
            final vUrl = v['video_url'].toString();
            final vTitle = v['title']?.toString() ?? widget.title;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: EventVideoCard(
                title: vTitle,
                videoUrl: vUrl,
                thumbUrl: v['thumbnail_url']?.toString(),
                onPlay: () => _playVideo(vUrl, vTitle),
              ),
            );
          }),
        ],
      ],
    );
  }
}
