import 'package:equatable/equatable.dart';

/// Model representing application maintenance status, window, and display messages.
class MaintenanceModel extends Equatable {
  final String status;
  final bool isMaintenance;
  final String title;
  final String message;
  final DateTime? startTime;
  final DateTime? endTime;
  final int? durationMinutes;
  final String supportEmail;

  const MaintenanceModel({
    required this.status,
    required this.isMaintenance,
    required this.title,
    required this.message,
    this.startTime,
    this.endTime,
    this.durationMinutes,
    this.supportEmail = 'support@peersglobal.com',
  });

  /// True if maintenance is currently active and requires locking user navigation.
  bool get isMaintenanceActive {
    final s = status.trim().toLowerCase();
    if (isMaintenance || s == 'active' || s == 'enabled' || s == '1' || s == 'true') {
      return true;
    }
    // Auto-transition from scheduled if scheduled start time has arrived
    if ((s == 'scheduled' || s == 'pending') && startTime != null) {
      return !DateTime.now().isBefore(startTime!);
    }
    return false;
  }

  /// True if maintenance is scheduled for the future and hasn't started yet.
  bool get isScheduled {
    final s = status.trim().toLowerCase();
    if ((s == 'scheduled' || s == 'pending') && !isMaintenanceActive) {
      if (startTime != null) {
        return DateTime.now().isBefore(startTime!);
      }
      return true;
    }
    return false;
  }

  /// True if maintenance is completed, disabled, or normal operation.
  bool get isCompletedOrNone => !isMaintenanceActive && !isScheduled;

  /// Remaining countdown duration for active maintenance (until [endTime]).
  Duration get remainingActiveTime {
    final targetEnd = endTime ??
        (startTime != null && (durationMinutes ?? 0) > 0
            ? startTime!.add(Duration(minutes: durationMinutes!))
            : null);

    if (targetEnd == null) return Duration.zero;
    final diff = targetEnd.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  /// Remaining countdown duration until scheduled maintenance starts.
  Duration get remainingUntilStart {
    if (startTime == null) return Duration.zero;
    final diff = startTime!.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  /// Formatted date/time string (e.g. "25 Nov 2026, 12:30 PM")
  static String formatDateTime(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final hour = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    final minute = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}, $hour:$minute $ampm';
  }

  /// Formatted time string (e.g. "12:30 PM")
  static String formatTime(DateTime dt) {
    final hour = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour:$minute $ampm';
  }

  /// Formatted maintenance window text (e.g. "12:30 PM - 03:00 PM")
  String get formattedWindow {
    if (startTime != null && endTime != null) {
      return '${formatTime(startTime!)} - ${formatTime(endTime!)}';
    } else if (startTime != null) {
      return 'Starts at ${formatTime(startTime!)}';
    } else if (endTime != null) {
      return 'Until ${formatTime(endTime!)}';
    }
    return '';
  }

  factory MaintenanceModel.fromJson(Map<String, dynamic> json) {
    final rawStatus = (json['status'] ?? 'none').toString();
    final rawIsMaintenance = _parseBool(json['is_maintenance'] ?? json['isMaintenance']);
    final titleCandidate = (json['title'] ?? '').toString().trim();
    final rawTitle = titleCandidate.isNotEmpty
        ? titleCandidate
        : "We’re under maintenance";
    final messageCandidate = (json['message'] ?? '').toString().trim();
    final rawMessage = messageCandidate.isNotEmpty
        ? messageCandidate
        : "We’re making a few improvements to the platform. The app will be back shortly. Thanks for waiting with us ❤️";

    final parsedStart = _parseDateTime(json['start_time'] ?? json['startTime']);
    final parsedEnd = _parseDateTime(json['end_time'] ?? json['endTime']);

    int? parsedDuration = _parseInt(
      json['duration_minutes'] ??
          json['durationMinutes'] ??
          json['expected_duration_minutes'] ??
          json['expectedDurationMinutes'],
    );

    // Auto-calculate duration in minutes if not provided but start & end are present
    if ((parsedDuration == null || parsedDuration <= 0) &&
        parsedStart != null &&
        parsedEnd != null) {
      final diffMin = parsedEnd.difference(parsedStart).inMinutes;
      if (diffMin > 0) {
        parsedDuration = diffMin;
      }
    }

    final rawSupportEmail = (json['support_email'] ??
            json['supportEmail'] ??
            'support@peersglobal.com')
        .toString()
        .trim();
    final resolvedSupportEmail =
        (rawSupportEmail.isEmpty ||
                rawSupportEmail.toLowerCase() == 'support@peersunity.com')
            ? 'support@peersglobal.com'
            : rawSupportEmail;

    return MaintenanceModel(
      status: rawStatus,
      isMaintenance: rawIsMaintenance,
      title: rawTitle,
      message: rawMessage,
      startTime: parsedStart,
      endTime: parsedEnd,
      durationMinutes: parsedDuration,
      supportEmail: resolvedSupportEmail,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'is_maintenance': isMaintenance,
      'title': title,
      'message': message,
      'start_time': startTime?.toIso8601String(),
      'end_time': endTime?.toIso8601String(),
      'duration_minutes': durationMinutes,
      'support_email': supportEmail,
    };
  }

  MaintenanceModel copyWith({
    String? status,
    bool? isMaintenance,
    String? title,
    String? message,
    DateTime? startTime,
    DateTime? endTime,
    int? durationMinutes,
    String? supportEmail,
  }) {
    return MaintenanceModel(
      status: status ?? this.status,
      isMaintenance: isMaintenance ?? this.isMaintenance,
      title: title ?? this.title,
      message: message ?? this.message,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      supportEmail: supportEmail ?? this.supportEmail,
    );
  }

  static bool _parseBool(dynamic val) {
    if (val == null) return false;
    if (val is bool) return val;
    final s = val.toString().trim().toLowerCase();
    return s == 'true' || s == '1';
  }

  static int? _parseInt(dynamic val) {
    if (val == null) return null;
    if (val is int) return val;
    if (val is num) return val.toInt();
    return int.tryParse(val.toString().trim());
  }

  static DateTime? _parseDateTime(dynamic val) {
    if (val == null) return null;
    if (val is DateTime) return val;

    // Handle UNIX timestamp (num/int)
    if (val is num) {
      final intVal = val.toInt();
      // If smaller than 10 billion, it is likely in seconds
      if (intVal < 10000000000) {
        return DateTime.fromMillisecondsSinceEpoch(intVal * 1000);
      }
      return DateTime.fromMillisecondsSinceEpoch(intVal);
    }

    final str = val.toString().trim();
    if (str.isEmpty) return null;

    // Handle numeric string timestamp
    final numeric = int.tryParse(str);
    if (numeric != null) {
      if (numeric < 10000000000) {
        return DateTime.fromMillisecondsSinceEpoch(numeric * 1000);
      }
      return DateTime.fromMillisecondsSinceEpoch(numeric);
    }

    // Try standard ISO-8601 or YYYY-MM-DD HH:mm:ss
    final isoNormalized = str.contains(' ') ? str.replaceFirst(' ', 'T') : str;
    final direct = DateTime.tryParse(isoNormalized);
    if (direct != null) return direct;

    // Regex fallback for YYYY-MM-DD HH:mm:ss
    final regex = RegExp(r'^(\d{4})-(\d{2})-(\d{2})[ T](\d{2}):(\d{2})(?::(\d{2}))?');
    final match = regex.firstMatch(str);
    if (match != null) {
      final y = int.parse(match.group(1)!);
      final m = int.parse(match.group(2)!);
      final d = int.parse(match.group(3)!);
      final h = int.parse(match.group(4)!);
      final min = int.parse(match.group(5)!);
      final s = match.group(6) != null ? int.parse(match.group(6)!) : 0;
      return DateTime(y, m, d, h, min, s);
    }

    return null;
  }

  @override
  List<Object?> get props => [
        status,
        isMaintenance,
        title,
        message,
        startTime,
        endTime,
        durationMinutes,
        supportEmail,
      ];
}
