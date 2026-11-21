import '../utils/app_error_handler.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;
  final String? requestMethod;
  final String? requestUrl;

  const ApiException({
    required this.message,
    this.statusCode,
    this.data,
    this.requestMethod,
    this.requestUrl,
  });

  String toDevDetails() {
    final parts = <String>[];
    final prefixBits = <String>[];
    if (statusCode != null) prefixBits.add('$statusCode');
    if (requestMethod != null && requestMethod!.isNotEmpty) {
      prefixBits.add(requestMethod!);
    }
    if (requestUrl != null && requestUrl!.isNotEmpty) {
      final uri = Uri.tryParse(requestUrl!);
      prefixBits.add(uri != null && uri.path.isNotEmpty ? uri.path : requestUrl!);
    }
    if (prefixBits.isNotEmpty) {
      parts.add('[${prefixBits.join(' ')}]');
    }
    if (message.trim().isNotEmpty) {
      parts.add(message.trim());
    }
    if (data is Map) {
      final map = data as Map;
      final extra = <String>[];
      if (map['errors'] is Map && (map['errors'] as Map).isNotEmpty) {
        final errMap = map['errors'] as Map;
        for (final entry in errMap.entries) {
          final v = entry.value;
          final valText = v is List ? v.join(', ') : v.toString();
          if (!message.contains(valText)) {
            extra.add('${entry.key}: $valText');
          }
        }
      }
      if (map['exception'] != null) {
        extra.add('exception=${map['exception']}');
      }
      if (map['file'] != null && map['line'] != null) {
        extra.add('${map['file']}:${map['line']}');
      }
      if (extra.isNotEmpty) {
        parts.add('(${extra.join(' | ')})');
      }
    } else if (data is String && data.toString().trim().isNotEmpty) {
      final raw = data.toString().trim();
      if (!message.contains(raw) && !raw.toLowerCase().startsWith('<!doctype')) {
        parts.add(raw.length > 220 ? '${raw.substring(0, 220)}...' : raw);
      }
    }
    return parts.isEmpty ? message : parts.join(' ');
  }

  @override
  String toString() {
    if (AppErrorHandler.shouldExposeRawDevError) {
      return toDevDetails();
    }
    return message;
  }
}

class NetworkException extends ApiException {
  const NetworkException([
    String message = 'Network connection failed',
    String? requestMethod,
    String? requestUrl,
  ]) : super(
         message: message,
         requestMethod: requestMethod,
         requestUrl: requestUrl,
       );
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException([
    String message = 'Unauthorized request',
    int? code,
    dynamic data,
    String? requestMethod,
    String? requestUrl,
  ]) : super(
         message: message,
         statusCode: code ?? 401,
         data: data,
         requestMethod: requestMethod,
         requestUrl: requestUrl,
       );
}

class ServerException extends ApiException {
  const ServerException([
    String message = 'Internal server error',
    int? code,
    dynamic data,
    String? requestMethod,
    String? requestUrl,
  ]) : super(
         message: message,
         statusCode: code ?? 500,
         data: data,
         requestMethod: requestMethod,
         requestUrl: requestUrl,
       );
}
