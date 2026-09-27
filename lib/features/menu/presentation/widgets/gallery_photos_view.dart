import 'package:flutter/material.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_color.dart';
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
      final filtered = widget.onlyImages
          ? parsed.where((item) {
              final counts = item['counts'] is Map ? item['counts'] as Map : {};
              final pCount = (counts['images'] as num?)?.toInt() ?? 0;
              return pCount > 0;
            }).toList()
          : parsed;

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

  void _extractPreviews(List<Map<String, dynamic>> items) {
    for (final item in items) {
      final id = item['id']?.toString() ?? '';
      if (id.isEmpty) continue;
      final mediaList = item['media'] ?? item['images'] ?? item['items'];
      if (mediaList is List && mediaList.isNotEmpty) {
        final urls = mediaList
            .map((m) => m is Map ? (m['url'] ?? m['thumbnail_url'] ?? m['file_url'] ?? '').toString() : m.toString())
            .where((u) => u.isNotEmpty).take(4).toList();
        if (urls.isNotEmpty) _albumPreviews[id] = urls;
      }
    }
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
          final counts = item['counts'] is Map ? item['counts'] as Map : {};
          final pCount = (counts['images'] as num?)?.toInt() ?? 0;
          final vCount = (counts['videos'] as num?)?.toInt() ?? 0;

          return GalleryAlbumCard(
            title: item['event_name']?.toString() ?? item['title']?.toString() ?? 'Event Gallery',
            coverUrl: item['cover_url']?.toString() ?? '',
            photoCount: pCount,
            videoCount: vCount,
            showPhotoCount: true,
            showVideoCount: !widget.onlyImages,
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
