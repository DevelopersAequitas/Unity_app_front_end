import 'package:hive_flutter/hive_flutter.dart';
import '../cache/app_cache_keys.dart';
import '../constants/api_endpoints.dart';
import '../constants/app_environment.dart';

/// Central utility to resolve relative media paths from backend to full HTTPS URLs
class MediaUrlUtils {
  MediaUrlUtils._();

  static String get baseDomain {
    try {
      final uri = Uri.parse(ApiEndpoints.baseUrl);
      if (uri.scheme.isNotEmpty && uri.authority.isNotEmpty) {
        if (!AppEnvironment.isDevEnvironmentActive &&
            uri.authority.contains(AppEnvironment.defaultDevDomain)) {
          return 'https://${AppEnvironment.defaultProdDomain}';
        }
        return '${uri.scheme}://${uri.authority}';
      }
    } catch (_) {}
    return 'https://${AppEnvironment.defaultProdDomain}';
  }

  static String? _inMemoryToken;
  static void setAuthToken(String? token) {
    _inMemoryToken = token;
  }

  static void clearAuthToken() {
    _inMemoryToken = null;
  }

  /// Returns authentication headers for network image/video loaders
  static Map<String, String>? get authHeaders {
    try {
      String? token = _inMemoryToken;
      if ((token == null || token.isEmpty) &&
          Hive.isBoxOpen(AppCacheBoxes.authBox)) {
        token = Hive.box(
          AppCacheBoxes.authBox,
        ).get(AppCacheKeys.authToken)?.toString();
        if (token != null && token.isNotEmpty) {
          _inMemoryToken = token;
        }
      }
      if (token != null && token.isNotEmpty) {
        return {'Authorization': 'Bearer $token'};
      }
    } catch (_) {}
    return null;
  }

  /// Converts relative media URLs (e.g. `/api/v1/files/uuid` or `files/uuid`) to an absolute URL.
  static String resolve(String? url) {
    if (url == null) return '';
    String raw = url.trim().replaceAll('"', '').replaceAll("'", '');
    if (raw.isEmpty) return '';
    final lower = raw.toLowerCase();
    if (lower == 'null' ||
        lower == 'undefined' ||
        lower == 'none' ||
        lower == 'nil' ||
        lower == 'false' ||
        lower == 'true' ||
        lower == '{}' ||
        lower == '[]' ||
        lower == 'n/a' ||
        lower == 'na') {
      return '';
    }
    raw = raw.replaceAll('\\', '/');

    if (raw.startsWith('data:image')) {
      return raw;
    }

    // If raw contains localhost or 127.0.0.1 from local db seeds, replace with baseDomain
    if (raw.contains('localhost') || raw.contains('127.0.0.1')) {
      if (!baseDomain.contains('localhost') &&
          !baseDomain.contains('127.0.0.1')) {
        raw = raw.replaceAll(
          RegExp(r'https?:\/\/(localhost|127\.0\.0\.1)(:\d+)?'),
          baseDomain,
        );
      }
    }

    // Convert http to https
    if (raw.startsWith('http://')) {
      raw = raw.replaceFirst('http://', 'https://');
    }

    if (raw.startsWith('https://')) {
      return raw;
    }

    if (raw.startsWith('assets/') ||
        raw.startsWith('asset://') ||
        raw.startsWith('file://')) {
      return raw;
    }

    if (raw.startsWith('/api/')) {
      return '$baseDomain$raw';
    }

    if (raw.startsWith('api/')) {
      return '$baseDomain/$raw';
    }

    if (raw.startsWith('/files/')) {
      return '$baseDomain/api/v1$raw';
    }

    if (raw.startsWith('files/')) {
      return '$baseDomain/api/v1/$raw';
    }

    if (raw.startsWith('/')) {
      return '$baseDomain$raw';
    }

    // UUID or alphanumeric file ID
    if (RegExp(r'^[a-fA-F0-9-]{20,}$').hasMatch(raw)) {
      return '$baseDomain/api/v1/files/$raw';
    }

    return '$baseDomain/$raw';
  }

  /// Extracts a high-quality YouTube thumbnail if the URL is a YouTube link.
  static String? getYouTubeThumbnail(String? url) {
    if (url == null || url.trim().isEmpty) return null;
    final regExp = RegExp(
      r'(?:youtube\.com\/(?:[^\/\n\s]+\/\S+\/|(?:v|e(?:mbed)?)\/|\S*?[?&]v=)|youtu\.be\/)([a-zA-Z0-9_-]{11})',
      caseSensitive: false,
    );
    final match = regExp.firstMatch(url.trim());
    final id = match?.group(1);
    return id != null ? 'https://img.youtube.com/vi/$id/hqdefault.jpg' : null;
  }

  /// Checks whether a media URL points to a video file or streaming service.
  static bool isVideoUrl(String? url) {
    if (url == null) return false;
    final lower = url.trim().toLowerCase();
    return lower.endsWith('.mp4') ||
        lower.endsWith('.mov') ||
        lower.endsWith('.webm') ||
        lower.endsWith('.mkv') ||
        lower.endsWith('.avi') ||
        lower.contains('.mp4?') ||
        lower.contains('youtube.com') ||
        lower.contains('youtu.be');
  }
}
