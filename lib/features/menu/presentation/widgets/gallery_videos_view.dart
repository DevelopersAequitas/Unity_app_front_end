import 'package:flutter/material.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../screens/event_gallery_detail_screen.dart';
import 'gallery_album_card.dart';

class GalleryVideosView extends StatefulWidget {
  const GalleryVideosView({super.key});

  @override
  State<GalleryVideosView> createState() => _GalleryVideosViewState();
}

class _GalleryVideosViewState extends State<GalleryVideosView> with AutomaticKeepAliveClientMixin {
  final DioClient _dio = DioClient();
  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _videoAlbums = [];
  final Map<String, List<String>> _albumPreviews = {};

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _fetchVideoAlbums();
  }

  Future<void> _fetchVideoAlbums() async {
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
      final videoAlbums = parsed.where((item) {
        final counts = item['counts'] is Map ? item['counts'] as Map : {};
        final vCount = (counts['videos'] as num?)?.toInt() ?? 0;
        return vCount > 0;
      }).toList();

      if (mounted) {
        setState(() {
          _videoAlbums = videoAlbums;
          _isLoading = false;
        });
        _extractPreviews(videoAlbums);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString();
        });
      }
    }
  }

  void _extractPreviews(List<Map<String, dynamic>> items) {
    for (final item in items) {
      final id = item['id']?.toString() ?? '';
      if (id.isEmpty) continue;
      final mediaList = item['media'] ?? item['videos'] ?? item['items'];
      if (mediaList is List && mediaList.isNotEmpty) {
        final urls = mediaList
            .map((m) => m is Map ? (m['thumbnail_url'] ?? m['cover_url'] ?? m['url'] ?? '').toString() : m.toString())
            .where((u) => u.isNotEmpty).take(4).toList();
        if (urls.isNotEmpty) _albumPreviews[id] = urls;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_isLoading) return _buildSkeleton();
    if (_errorMessage != null && _videoAlbums.isEmpty) {
      return AppErrorView(message: _errorMessage!, onRetry: _fetchVideoAlbums);
    }
    if (_videoAlbums.isEmpty) {
      return RefreshIndicator(
        onRefresh: _fetchVideoAlbums,
        color: AppColor.primaryBlue,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 120),
            Center(child: Icon(Icons.videocam_outlined, size: 48, color: AppColor.lightTextDisabled)),
            SizedBox(height: 12),
            Center(child: Text('No video albums found', style: TextStyle(color: AppColor.lightTextSecondary))),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchVideoAlbums,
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
        itemCount: _videoAlbums.length,
        itemBuilder: (context, index) {
          final item = _videoAlbums[index];
          final id = item['id']?.toString() ?? '';
          final counts = item['counts'] is Map ? item['counts'] as Map : {};
          final vCount = (counts['videos'] as num?)?.toInt() ?? 0;

          return GalleryAlbumCard(
            title: item['event_name']?.toString() ?? item['title']?.toString() ?? 'Video Album',
            coverUrl: item['cover_url']?.toString() ?? '',
            photoCount: 0,
            videoCount: vCount,
            showPhotoCount: false,
            showVideoCount: true,
            isVideoAlbum: true,
            eventDate: item['event_date']?.toString(),
            previewImages: _albumPreviews[id] ?? const [],
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => EventGalleryDetailScreen(
                    eventId: id,
                    title: item['event_name']?.toString() ?? 'Video Album',
                    mode: GalleryDetailMode.videosOnly,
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
      itemCount: 4,
      itemBuilder: (_, _) => Container(
        decoration: BoxDecoration(color: AppColor.lightSurface, borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
