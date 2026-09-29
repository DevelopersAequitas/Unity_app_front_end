import '../../../../core/utils/media_url_utils.dart';
import '../../domain/entities/timeline_media_entity.dart';

class TimelineMediaModel {
  final String url;
  final MediaType type;
  final String? mimeType;
  final String? fileId;
  final int? width;
  final int? height;

  const TimelineMediaModel({
    required this.url,
    this.type = MediaType.image,
    this.mimeType,
    this.fileId,
    this.width,
    this.height,
  });

  factory TimelineMediaModel.fromJson(Map<String, dynamic> json) {
    final rawType = (json['type'] ?? json['media_type'] ?? '').toString().toLowerCase();
    final mimeType = json['mime_type'] as String?;

    String rawUrl = '';
    final urlCandidates = [
      json['url'],
      json['file_url'],
      json['creative_url'],
      json['image'],
      json['image_url'],
      json['media_url'],
      json['path'],
      json['file_path'],
      json['src'],
      json['link'],
      json['file_id'],
      json['media_file_id'],
      json['creative_file_id'],
      json['id'],
    ];

    for (final candidate in urlCandidates) {
      if (candidate != null) {
        if (candidate is String && candidate.trim().isNotEmpty) {
          rawUrl = candidate.trim();
          break;
        } else if (candidate is Map) {
          final nestedUrl = (candidate['url'] ??
                  candidate['file_url'] ??
                  candidate['path'] ??
                  candidate['id'] ??
                  candidate['file_id'])
              ?.toString()
              .trim();
          if (nestedUrl != null && nestedUrl.isNotEmpty) {
            rawUrl = nestedUrl;
            break;
          }
        }
      }
    }

    final resolvedUrl = MediaUrlUtils.resolve(rawUrl);

    MediaType resolvedType;
    if (rawType == 'video' ||
        (mimeType != null && mimeType.startsWith('video/'))) {
      resolvedType = MediaType.video;
    } else if (rawType == 'image' ||
        (mimeType != null && mimeType.startsWith('image/'))) {
      resolvedType = MediaType.image;
    } else {
      // Fallback: sniff from URL extension
      final lower = resolvedUrl.toLowerCase();
      if (lower.contains('.mp4') || lower.contains('.mov') || lower.contains('.m3u8')) {
        resolvedType = MediaType.video;
      } else {
        resolvedType = MediaType.image;
      }
    }

    return TimelineMediaModel(
      url: resolvedUrl,
      type: resolvedType,
      mimeType: mimeType,
      fileId: (json['file_id'] ?? json['id'] ?? json['media_file_id'] ?? json['creative_file_id'])?.toString(),
      width: json['width'] is num ? (json['width'] as num).toInt() : null,
      height: json['height'] is num ? (json['height'] as num).toInt() : null,
    );
  }

  TimelineMediaEntity toEntity() {
    return TimelineMediaEntity(
      url: url,
      type: type,
      mimeType: mimeType,
      fileId: fileId,
      width: width,
      height: height,
    );
  }
}
