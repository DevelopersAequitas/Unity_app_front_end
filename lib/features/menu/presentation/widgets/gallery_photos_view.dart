import 'package:flutter/material.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/utils/media_url_utils.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../screens/event_gallery_detail_screen.dart';
import 'gallery_album_card.dart';

class GalleryPhotosView extends StatefulWidget {
  final bool onlyImages;

  const GalleryPhotosView({
    super.key,
    this.onlyImages = false,
  });

  @override
  State<GalleryPhotosView> createState() => _GalleryPhotosViewState();
}

class _GalleryPhotosViewState extends State<GalleryPhotosView> with AutomaticKeepAliveClientMixin {
  final DioClient _dio = DioClient();
  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _events = [];
  final Map<String, List<String>> _albumPreviews = {};

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _fetchGalleries();
  }

  int _parseCount(dynamic val) {
    if (val == null) return 0;
    if (val is num) return val.toInt();
    return int.tryParse(val.toString()) ?? 0;
  }

  int _getPhotoCount(Map<String, dynamic> item) {
    final counts = item['counts'] is Map ? item['counts'] as Map : {};
    final p = _parseCount(counts['images']) > 0
        ? _parseCount(counts['images'])
        : (_parseCount(counts['photos']) > 0
            ? _parseCount(counts['photos'])
            : (_parseCount(item['images_count']) > 0
                ? _parseCount(item['images_count'])
                : _parseCount(item['photos_count'])));
    if (p > 0) return p;
    final media = item['media'] ?? item['images'];
    if (media is List && media.isNotEmpty) {
      return media.where((m) {
        if (m is Map) {
          final type = (m['media_type'] ?? m['type'] ?? '').toString().toLowerCase();
          final url = (m['url'] ?? m['file_url'] ?? '').toString().toLowerCase();
          return type == 'image' || (!type.contains('video') && !MediaUrlUtils.isVideoUrl(url));
        }
        return true;
      }).length;
    }
    return 0;
  }

  int _getVideoCount(Map<String, dynamic> item) {
    final counts = item['counts'] is Map ? item['counts'] as Map : {};
    final v = _parseCount(counts['videos']) > 0
        ? _parseCount(counts['videos'])
        : _parseCount(item['videos_count']);
    if (v > 0) return v;
    final media = item['media'] ?? item['videos'];
    if (media is List && media.isNotEmpty) {
      return media.where((m) {
        if (m is Map) {
          final type = (m['media_type'] ?? m['type'] ?? '').toString().toLowerCase();
          final url = (m['url'] ?? m['file_url'] ?? '').toString().toLowerCase();
          return type == 'video' || MediaUrlUtils.isVideoUrl(url);
        }
        return false;
      }).length;
    }
    return 0;
  }

  Future<void> _fetchGalleries() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final res = await _dio.dio.get(ApiEndpoints.eventGalleries);
      final data = res.data;
      List<dynamic> raw = [];
      if (data is Map<String, dynamic>) {
        final inner = data['data'];
        if (inner is List) {
          raw = inner;
        } else if (inner is Map<String, dynamic>) {
          raw = (inner['items'] ?? inner['galleries'] ?? inner['data']) as List? ?? [];
        }
      } else if (data is List) {
        raw = data;
      }

      final parsed = raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      
      // Filter out empty sections that have no photos or videos.
      // If onlyImages is true, only include sections that have photos.
      final filtered = parsed.where((item) {
        final pCount = _getPhotoCount(item);
        final vCount = _getVideoCount(item);

        if (widget.onlyImages) {
          return pCount > 0;
        }

        // In Event Gallery (all albums), hide empty sections (0 photos and 0 videos)
        return pCount > 0 || vCount > 0;
      }).toList();

      if (mounted) {
        setState(() {
          _events = filtered;
          _isLoading = false;
        });
        _extractPreviews(_events);
      }
    } catch (e) {
      if (mounted) setState(() { _isLoading = false; _errorMessage = e.toString(); });
    }
  }

  String? _resolveMediaThumbnail(dynamic m) {
    if (m == null) return null;
    if (m is Map) {
      final thumb = (m['thumbnail_url'] ??
              m['thumb_url'] ??
              m['cover_url'] ??
              m['poster_url'] ??
              m['preview_url'])
          ?.toString();
      if (thumb != null && thumb.trim().isNotEmpty) {
        return MediaUrlUtils.resolve(thumb.trim());
      }
      final rawUrl = (m['url'] ?? m['file_url'] ?? m['video_url'] ?? '').toString();
      final yt = MediaUrlUtils.getYouTubeThumbnail(rawUrl);
      if (yt != null) return yt;
      final type = (m['media_type'] ?? m['type'] ?? '').toString().toLowerCase();
      final isVideo = type == 'video' || MediaUrlUtils.isVideoUrl(rawUrl);
      if (!isVideo && rawUrl.isNotEmpty) {
        return MediaUrlUtils.resolve(rawUrl);
      }
    } else if (m is String && m.isNotEmpty) {
      final yt = MediaUrlUtils.getYouTubeThumbnail(m);
      if (yt != null) return yt;
      if (!MediaUrlUtils.isVideoUrl(m)) {
        return MediaUrlUtils.resolve(m);
      }
    }
    return null;
  }

  Future<void> _extractPreviews(List<Map<String, dynamic>> items) async {
    for (final item in items) {
      final id = item['id']?.toString() ?? '';
      if (id.isEmpty) continue;

      final pCount = _getPhotoCount(item);
      final vCount = _getVideoCount(item);
      final mediaList = item['media'] ?? item['images'] ?? item['videos'] ?? item['items'];
      final List<String> urls = [];

      if (mediaList is List && mediaList.isNotEmpty) {
        for (final m in mediaList) {
          if (urls.length >= 4) break;
          final thumb = _resolveMediaThumbnail(m);
          if (thumb != null && thumb.isNotEmpty && !urls.contains(thumb)) {
            urls.add(thumb);
          }
        }
      }

      final coverUrl = item['cover_url']?.toString() ?? '';
      if (urls.isEmpty && coverUrl.isNotEmpty) {
        final resCover = MediaUrlUtils.resolve(coverUrl);
        if (resCover.isNotEmpty) urls.add(resCover);
      }

      if (urls.isNotEmpty) {
        _albumPreviews[id] = urls;
      } else if (vCount > 0 || pCount > 0) {
        _fetchMissingDetailPreview(id);
      }
    }
    if (mounted) setState(() {});
  }

  Future<void> _fetchMissingDetailPreview(String id) async {
    try {
      final res = await _dio.dio.get(ApiEndpoints.eventGalleryDetail(id));
      final data = res.data;
      final itemMap = data is Map<String, dynamic>
          ? (data['data'] is Map<String, dynamic> ? data['data'] as Map<String, dynamic> : data)
          : <String, dynamic>{};
      final mediaList = (itemMap['media'] as List? ??
          itemMap['images'] as List? ??
          itemMap['videos'] as List? ??
          []);
      final List<String> urls = [];

      final cover = itemMap['cover_url']?.toString() ?? '';
      if (cover.isNotEmpty) {
        final resCover = MediaUrlUtils.resolve(cover);
        if (resCover.isNotEmpty) urls.add(resCover);
      }

      for (final m in mediaList) {
        if (urls.length >= 4) break;
        final thumb = _resolveMediaThumbnail(m);
        if (thumb != null && thumb.isNotEmpty && !urls.contains(thumb)) {
          urls.add(thumb);
        }
      }

      if (urls.isNotEmpty && mounted) {
        setState(() {
          _albumPreviews[id] = urls;
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_isLoading) return _buildSkeleton();
    if (_errorMessage != null) return AppErrorView(message: _errorMessage!, onRetry: _fetchGalleries);
    if (_events.isEmpty) {
      return RefreshIndicator(
        onRefresh: _fetchGalleries,
        color: AppColor.primaryBlue,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 120),
            Center(child: Icon(widget.onlyImages ? Icons.photo_library_outlined : Icons.grid_view_outlined, size: 48, color: AppColor.lightTextDisabled)),
            const SizedBox(height: 12),
            Center(child: Text(widget.onlyImages ? 'No image albums found' : 'No event albums found', style: const TextStyle(color: AppColor.lightTextSecondary))),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchGalleries,
      color: AppColor.primaryBlue,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        physics: const AlwaysScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.74,
        ),
        itemCount: _events.length,
        itemBuilder: (context, index) {
          final item = _events[index];
          final id = item['id']?.toString() ?? '';
          final pCount = _getPhotoCount(item);
          final vCount = _getVideoCount(item);
          final isVideoOnly = pCount == 0 && vCount > 0;

          return GalleryAlbumCard(
            title: item['event_name']?.toString() ?? item['title']?.toString() ?? 'Event Gallery',
            coverUrl: item['cover_url']?.toString() ?? '',
            photoCount: pCount,
            videoCount: vCount,
            showPhotoCount: !isVideoOnly,
            showVideoCount: isVideoOnly || !widget.onlyImages,
            isVideoAlbum: isVideoOnly,
            eventDate: item['event_date']?.toString(),
            previewImages: _albumPreviews[id] ?? const [],
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => EventGalleryDetailScreen(
                    eventId: id,
                    title: item['event_name']?.toString() ?? 'Event Gallery',
                    mode: widget.onlyImages ? GalleryDetailMode.photosOnly : GalleryDetailMode.all,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSkeleton() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.74,
      ),
      itemCount: 6,
      itemBuilder: (_, _) => Container(
        decoration: BoxDecoration(color: AppColor.lightSurface, borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
