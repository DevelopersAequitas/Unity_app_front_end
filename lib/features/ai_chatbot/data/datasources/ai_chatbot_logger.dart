import 'dart:convert';
import 'package:flutter/foundation.dart';

class AiChatbotLogger {
  AiChatbotLogger._();

  static const String _reset = '\x1B[0m';
  static const String _cyan = '\x1B[36m';
  static const String _green = '\x1B[32m';
  static const String _yellow = '\x1B[33m';
  static const String _magenta = '\x1B[35m';
  static const String _red = '\x1B[31m';

  static void bloc(String action, [Map<String, dynamic>? meta]) {
    _print(_cyan, '🧞 [PG_GENIE_BLOC]', action, meta);
  }

  static void request(String method, String url, [dynamic payload]) {
    _print(_yellow, '📤 [PG_GENIE_REQ] ', '$method $url', payload);
  }

  static void response(String url, int? statusCode, [dynamic data]) {
    _print(_green, '📥 [PG_GENIE_RES] ', '[$statusCode] $url', data);
  }

  static void state(String summary, [Map<String, dynamic>? details]) {
    _print(_magenta, '✨ [PG_GENIE_STATE]', summary, details);
  }

  static void error(String where, Object error, [StackTrace? stackTrace]) {
    _print(_red, '❌ [PG_GENIE_ERR] ', '$where -> $error', stackTrace?.toString());
  }

  static void _print(String color, String tag, String message, [dynamic extra]) {
    if (!kDebugMode) return;
    final buffer = StringBuffer('$color$tag $message$_reset');
    if (extra != null) {
      String formatted;
      try {
        formatted = extra is String
            ? extra
            : const JsonEncoder.withIndent('  ').convert(extra);
      } catch (_) {
        formatted = extra.toString();
      }
      if (formatted.length > 900) {
        formatted = '${formatted.substring(0, 900)}... [truncated]';
      }
      buffer.write('\n$color$formatted$_reset');
    }
    debugPrint(buffer.toString());
  }
}

