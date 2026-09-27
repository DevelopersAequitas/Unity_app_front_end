import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../widgets/event_video_card.dart';

class EventVideosScreen extends StatefulWidget {
  const EventVideosScreen({super.key});

  @override
  State<EventVideosScreen> createState() => _EventVideosScreenState();
}

class _EventVideosScreenState extends State<EventVideosScreen> {
  final DioClient _dio = DioClient();
  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _videos = [];

  @override
  void initState() {
    super.initState();
    _fetchVideos();
  }

  Future<void> _fetchVideos() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final List<Map<String, dynamic>> combined = [];

      // 1. Fetch from /activities/videos
      try {
        final res = await _dio.dio.get(ApiEndpoints.eventVideos);
        final data = res.data;
        List<dynamic> raw = [];
        if (data is Map<String, dynamic>) {
          final inner = data['data'];
          if (inner is List) {
            raw = inner;
          } else if (inner is Map<String, dynamic>) {
            raw = (inner['items'] ?? inner['videos'] ?? inner['data']) as List? ?? [];
          } else if (data['items'] is List) {
            raw = data['items'] as List;
          }
        } else if (data is List) {
          raw = data;
        }

        for (final item in raw.whereType<Map>()) {
          final map = Map<String, dynamic>.from(item);
          if (map['video_url'] != null && map['video_url'].toString().isNotEmpty) {
            combined.add(map);
          }
        }
      } catch (e) {
        debugPrint('[EventVideosScreen] Note fetching activity videos: $e');
      }

      // 2. Fetch from /event-galleries (videos inside event galleries)
      try {
        final galleryRes = await _dio.dio.get(ApiEndpoints.eventGalleries);
        final gData = galleryRes.data;
        List<dynamic> galleryList = [];
        if (gData is Map<String, dynamic>) {
          final inner = gData['data'];
          if (inner is List) {
            galleryList = inner;
          } else if (inner is Map<String, dynamic>) {
            galleryList = (inner['items'] ?? inner['galleries'] ?? inner['data']) as List? ?? [];
          } else if (gData['items'] is List) {
            galleryList = gData['items'] as List;
          }
        } else if (gData is List) {
          galleryList = gData;
        }

        for (final g in galleryList.whereType<Map>()) {
          final gMap = Map<String, dynamic>.from(g);
          final gId = gMap['id']?.toString() ?? '';
          final gName = gMap['event_name']?.toString() ?? gMap['title']?.toString() ?? 'Event';
          final counts = gMap['counts'];
          final vCount = counts is Map ? (counts['videos'] as num?)?.toInt() ?? 0 : 0;

          // If gallery has media or indicates videos, fetch detail to get video URLs
          if (vCount > 0 || gMap['media'] != null) {
            try {
              final detailRes = await _dio.dio.get(ApiEndpoints.eventGalleryDetail(gId));
              final dData = detailRes.data;
              final dMap = dData is Map<String, dynamic>
                  ? (dData['data'] is Map<String, dynamic> ? dData['data'] as Map<String, dynamic> : dData)
                  : <String, dynamic>{};
              final mediaList = dMap['media'] as List? ?? [];
              for (final m in mediaList.whereType<Map>()) {
                final mMap = Map<String, dynamic>.from(m);
                final mType = mMap['media_type']?.toString().toLowerCase() ?? '';
                final mUrl = mMap['url']?.toString() ?? '';
                if (mType == 'video' && mUrl.isNotEmpty) {
                  combined.add({
                    'activity_name': mMap['caption']?.toString().isNotEmpty == true
                        ? mMap['caption'].toString()
                        : '$gName Video',
                    'event_name': gName,
                    'video_url': mUrl,
                    'thumbnail_url': mMap['thumbnail_url']?.toString() ?? gMap['cover_url']?.toString(),
                    'description': gMap['description']?.toString(),
                  });
                }
              }
            } catch (_) {}
          }
        }
      } catch (e) {
        debugPrint('[EventVideosScreen] Note fetching gallery videos: $e');
      }

      // 3. Fallback to /intro-videos if no event videos exist yet
      if (combined.isEmpty) {
        try {
          final introRes = await _dio.dio.get(ApiEndpoints.introVideos);
          final iData = introRes.data;
          List<dynamic> iList = [];
          if (iData is Map<String, dynamic>) {
            final inner = iData['data'];
            if (inner is List) {
              iList = inner;
            } else if (inner is Map<String, dynamic>) {
              iList = (inner['items'] ?? inner['videos'] ?? inner['data']) as List? ?? [];
            } else if (iData['items'] is List) {
              iList = iData['items'] as List;
            }
          } else if (iData is List) {
            iList = iData;
          }

          for (final item in iList.whereType<Map>()) {
            final map = Map<String, dynamic>.from(item);
            if ((map['intro_video_url'] ?? map['video_url']) != null) {
              combined.add(map);
            }
          }
        } catch (_) {}
      }

      if (mounted) {
        setState(() {
          _videos = combined;
          _isLoading = false;
        });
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

  Future<void> _playVideo(String url) async {
    if (url.isEmpty) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.lightScaffoldBg,
      appBar: AppBar(
        title: Text(
          'Event Videos',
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
      body: RefreshIndicator(
        onRefresh: _fetchVideos,
        color: AppColor.primaryBlue,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 3,
        separatorBuilder: (context, index) => const SizedBox(height: 16),
        itemBuilder: (context, index) => Container(
          height: 180,
          decoration: BoxDecoration(
            color: AppColor.lightSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColor.lightBorder),
          ),
        ),
      );
    }

    if (_errorMessage != null && _videos.isEmpty) {
      return AppErrorView(
        title: 'Unable to Load Videos',
        message: _errorMessage,
        onRetry: _fetchVideos,
        screenName: 'Event Videos',
      );
    }

    if (_videos.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColor.primaryPink.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.play_circle_outline_rounded, size: 28, color: AppColor.primaryPink),
              ),
              const SizedBox(height: 16),
              Text(
                'No Event Videos Yet',
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColor.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Recordings and highlight reels will appear here.',
                style: AppTypography.bodySmall.copyWith(color: AppColor.lightTextSecondary),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _videos.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final item = _videos[index];
        final title = item['activity_name']?.toString() ??
            item['event_name']?.toString() ??
            item['title']?.toString() ??
            item['display_name']?.toString() ??
            item['name']?.toString() ??
            'Event Video';
        final subtitle = item['activity_id']?.toString() ??
            item['description']?.toString();
        final videoUrl = item['video_url']?.toString() ??
            item['intro_video_url']?.toString() ??
            item['url']?.toString() ??
            '';
        final thumbUrl = item['thumbnail_url']?.toString() ??
            item['cover_url']?.toString() ??
            item['profile_photo_url']?.toString();

        return EventVideoCard(
          title: title,
          subtitle: subtitle,
          videoUrl: videoUrl,
          thumbUrl: thumbUrl,
          onPlay: () => _playVideo(videoUrl),
        );
      },
    );
  }
}

