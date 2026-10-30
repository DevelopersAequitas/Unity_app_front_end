class AppDateFormatter {
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// Parses any incoming date representation from backend/socket (UTC)
  /// and converts it to the device's local timezone.
  static DateTime? parseUtc(dynamic raw) {
    if (raw == null) return null;
    if (raw is DateTime) {
      return raw.isUtc ? raw.toLocal() : raw;
    }
    if (raw is int) {
      // Handles epoch timestamp (seconds or milliseconds)
      final ms = raw < 10000000000 ? raw * 1000 : raw;
      return DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).toLocal();
    }
    var rawStr = raw.toString().trim();
    if (rawStr.isEmpty) return null;

    // Check if it is a numeric epoch string
    final epochNum = int.tryParse(rawStr);
    if (epochNum != null) {
      final ms = epochNum < 10000000000 ? epochNum * 1000 : epochNum;
      return DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).toLocal();
    }

    try {
      // Strip trailing timezone names like " UTC", " GMT"
      if (rawStr.endsWith(' UTC') || rawStr.endsWith(' GMT')) {
        rawStr = rawStr.substring(0, rawStr.length - 4).trim();
      }

      // If it's a date-only string like "YYYY-MM-DD", treat as local calendar date
      if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(rawStr)) {
        return DateTime.tryParse(rawStr);
      }

      // Normalize spaces before timezone offset (e.g. "2026-10-07 08:00:00 +00:00" -> "2026-10-07 08:00:00+00:00")
      rawStr = rawStr.replaceAllMapped(
        RegExp(r'\s+([+-]\d{2}(?::?\d{2})?)$'),
        (m) => m.group(1)!,
      );

      // Replace space between date and time with 'T' (e.g. "2026-10-07 08:00:00" -> "2026-10-07T08:00:00")
      if (rawStr.contains(' ') && !rawStr.contains('T')) {
        rawStr = rawStr.replaceFirst(' ', 'T');
      }

      // Truncate fractional seconds to max 6 digits (Dart DateTime.parse fails if > 6 digits)
      rawStr = rawStr.replaceAllMapped(
        RegExp(r'\.(\d{6})\d+'),
        (m) => '.${m.group(1)}',
      );

      // If it has timezone offset indicator ('Z', '+HH:MM', '-HH:MM' at end)
      final hasTz =
          rawStr.endsWith('Z') ||
          rawStr.endsWith('z') ||
          RegExp(r'[+-]\d{2}(:?\d{2})?$').hasMatch(rawStr);

      if (hasTz) {
        final parsed = DateTime.tryParse(rawStr);
        if (parsed != null) {
          return parsed.toLocal();
        }
      }

      // For standard backend UTC datetime without explicit 'Z' (e.g. "YYYY-MM-DD HH:mm:ss" or "YYYY-MM-DDTHH:mm:ss")
      final formattedIso = '${rawStr}Z';
      final parsedUtc = DateTime.tryParse(formattedIso);
      if (parsedUtc != null) {
        return parsedUtc.toLocal();
      }

      // Fallback
      final fallback = DateTime.tryParse(rawStr);
      if (fallback != null) {
        return fallback.isUtc ? fallback.toLocal() : fallback;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Parses event datetime strings (e.g. "2026-10-01T09:05:00", "2026-10-01 09:05:00", or ISO strings).
  /// The backend events API operates in UTC ("app_timezone": "UTC").
  /// Always converts UTC event timestamps to the device's local timezone.
  static DateTime? parseEventDateTime(dynamic raw) {
    if (raw == null) return null;
    if (raw is DateTime) return raw.isUtc ? raw.toLocal() : raw;
    var rawStr = raw.toString().trim();
    if (rawStr.isEmpty || rawStr == 'null') return null;

    final epochNum = int.tryParse(rawStr);
    if (epochNum != null) {
      final ms = epochNum < 10000000000 ? epochNum * 1000 : epochNum;
      return DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).toLocal();
    }

    try {
      // Strip trailing timezone names like " UTC", " GMT"
      if (rawStr.endsWith(' UTC') || rawStr.endsWith(' GMT')) {
        rawStr = rawStr.substring(0, rawStr.length - 4).trim();
      }

      // Normalize spaces before timezone offset (e.g. "2026-10-07 08:00:00 +00:00" -> "2026-10-07 08:00:00+00:00")
      rawStr = rawStr.replaceAllMapped(
        RegExp(r'\s+([+-]\d{2}(?::?\d{2})?)$'),
        (m) => m.group(1)!,
      );

      // Truncate fractional seconds to max 6 digits (Dart DateTime.parse fails if > 6 digits)
      rawStr = rawStr.replaceAllMapped(
        RegExp(r'\.(\d{6})\d+'),
        (m) => '.${m.group(1)}',
      );

      final hasTz =
          rawStr.endsWith('Z') ||
          rawStr.endsWith('z') ||
          RegExp(r'[+-]\d{2}(:?\d{2})?$').hasMatch(rawStr);

      if (hasTz) {
        return DateTime.tryParse(rawStr)?.toLocal();
      }

      // Formatted date string with month name, e.g. "30 Oct 2026 12:40 PM" or "30 Oct 2026"
      final textDateMatch = RegExp(
        r'^(\d{1,2})\s+([A-Za-z]{3,})\s+(\d{4})(?:\s+(\d{1,2}):(\d{2})(?::(\d{2}))?(?:\s*(AM|PM|am|pm))?)?',
      ).firstMatch(rawStr);
      if (textDateMatch != null) {
        final d = int.tryParse(textDateMatch.group(1)!);
        final monthName = textDateMatch.group(2)!.toLowerCase();
        final y = int.tryParse(textDateMatch.group(3)!);
        var m =
            _months.indexWhere(
              (mon) => monthName.startsWith(mon.toLowerCase()),
            ) +
            1;
        if (m == 0) m = 1;
        var h = int.tryParse(textDateMatch.group(4) ?? '0') ?? 0;
        final min = int.tryParse(textDateMatch.group(5) ?? '0') ?? 0;
        final sec = int.tryParse(textDateMatch.group(6) ?? '0') ?? 0;
        final ampm = textDateMatch.group(7)?.toUpperCase();
        if (ampm == 'PM' && h < 12) h += 12;
        if (ampm == 'AM' && h == 12) h = 0;
        if (d != null && y != null) {
          final hasTime = textDateMatch.group(4) != null;
          if (hasTime) {
            // Formatted date strings from backend (e.g. formatted_start_at: "30 Oct 2026 12:40 PM")
            // operate in UTC. Always convert to device's local timezone.
            return DateTime.utc(y, m, d, h, min, sec).toLocal();
          }
          return DateTime(y, m, d, h, min, sec);
        }
      }

      // If it's a date-only string like "YYYY-MM-DD", preserve calendar day
      if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(rawStr)) {
        return DateTime.tryParse(rawStr);
      }

      // Standard ISO / datetime format without timezone suffix (e.g. "2026-10-01T09:05:00")
      // Backend events API operates in UTC ("app_timezone": "UTC").
      // Always treat as UTC and convert to the device's local timezone.
      final isoWithZ = '${rawStr.replaceAll(' ', 'T')}Z';
      final parsedUtc = DateTime.tryParse(isoWithZ);
      if (parsedUtc != null) {
        return parsedUtc.toLocal();
      }

      // Fallback
      final fallback = DateTime.tryParse(rawStr);
      if (fallback != null) {
        return fallback.isUtc ? fallback.toLocal() : fallback;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Parses various date formats (UTC ISO strings, DD-MM-YYYY, DD/MM/YYYY, YYYY-MM-DD, etc.)
  static DateTime? parseFlexible(dynamic raw) {
    if (raw == null) return null;
    if (raw is DateTime) return raw;
    final str = raw.toString().trim();
    if (str.isEmpty) return null;

    final fromUtc = parseUtc(str);
    if (fromUtc != null) return fromUtc;

    final dmy = RegExp(
      r'^(\d{1,2})[-/.](\d{1,2})[-/.](\d{4})$',
    ).firstMatch(str);
    if (dmy != null) {
      final d = int.tryParse(dmy.group(1)!);
      final m = int.tryParse(dmy.group(2)!);
      final y = int.tryParse(dmy.group(3)!);
      if (d != null &&
          m != null &&
          y != null &&
          m >= 1 &&
          m <= 12 &&
          d >= 1 &&
          d <= 31) {
        return DateTime(y, m, d);
      }
    }

    final ymd = RegExp(
      r'^(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})$',
    ).firstMatch(str);
    if (ymd != null) {
      final y = int.tryParse(ymd.group(1)!);
      final m = int.tryParse(ymd.group(2)!);
      final d = int.tryParse(ymd.group(3)!);
      if (d != null &&
          m != null &&
          y != null &&
          m >= 1 &&
          m <= 12 &&
          d >= 1 &&
          d <= 31) {
        return DateTime(y, m, d);
      }
    }

    return null;
  }

  /// Converts a local DateTime to a UTC string in "YYYY-MM-DD HH:mm:ss" format for API submission.
  static String toUtcString(DateTime local) {
    final utc = local.toUtc();
    final y = utc.year.toString().padLeft(4, '0');
    final m = utc.month.toString().padLeft(2, '0');
    final d = utc.day.toString().padLeft(2, '0');
    final hh = utc.hour.toString().padLeft(2, '0');
    final mm = utc.minute.toString().padLeft(2, '0');
    final ss = utc.second.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm:$ss';
  }

  /// Converts a local DateTime to a standard ISO 8601 UTC string for API submission.
  static String toUtcIsoString(DateTime local) {
    return local.toUtc().toIso8601String();
  }

  /// Converts a local DateTime to UTC Date string "YYYY-MM-DD" for API submission.
  static String toUtcDateString(DateTime local) {
    final utc = local.toUtc();
    final y = utc.year.toString().padLeft(4, '0');
    final m = utc.month.toString().padLeft(2, '0');
    final d = utc.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Format local Date (e.g. "01 Oct 2026")
  static String format(
    dynamic dateStr, {
    String defaultValue = '—',
    bool padDay = true,
  }) {
    final parsed = parseEventDateTime(dateStr) ?? parseUtc(dateStr);
    if (parsed == null) return dateStr?.toString() ?? defaultValue;
    final dayStr = padDay
        ? parsed.day.toString().padLeft(2, '0')
        : parsed.day.toString();
    return '$dayStr ${_months[parsed.month - 1]} ${parsed.year}';
  }

  /// Alias for format
  static String formatDate(
    dynamic dateStr, {
    String defaultValue = '—',
    bool padDay = true,
  }) {
    return format(dateStr, defaultValue: defaultValue, padDay: padDay);
  }

  /// Format local Date and Time (e.g. "01 Oct 2026 · 09:05 AM")
  static String formatDateTime(
    dynamic dateStr, {
    String defaultValue = '—',
    String separator = ' · ',
    bool padHour = true,
    bool padDay = true,
  }) {
    final dt = parseUtc(dateStr) ?? parseEventDateTime(dateStr);
    if (dt == null) return dateStr?.toString() ?? defaultValue;
    final dayStr = padDay
        ? dt.day.toString().padLeft(2, '0')
        : dt.day.toString();
    final hour = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final hourStr = padHour ? hour.toString().padLeft(2, '0') : hour.toString();
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$dayStr ${_months[dt.month - 1]} ${dt.year}$separator$hourStr:$minute $ampm';
  }

  /// Formats date and time range for an event (e.g. "01 Oct 2026 · 09:05 AM - 10:05 AM")
  static String formatEventDateTime(
    dynamic start,
    dynamic end, {
    String separator = ' · ',
  }) {
    final dateStr = format(start);
    final timeRangeStr = formatTimeRange(start, end);
    if (dateStr.isNotEmpty && timeRangeStr.isNotEmpty && dateStr != '—') {
      return '$dateStr$separator$timeRangeStr';
    }
    if (timeRangeStr.isNotEmpty) return timeRangeStr;
    return dateStr;
  }

  /// Format local Time only (e.g. "09:05 AM")
  static String formatTime(
    dynamic dateStr, {
    String defaultValue = '—',
    bool padHour = true,
  }) {
    final dt = parseEventDateTime(dateStr) ?? parseUtc(dateStr);
    if (dt == null) return dateStr?.toString() ?? defaultValue;
    final hour = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final hourStr = padHour ? hour.toString().padLeft(2, '0') : hour.toString();
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hourStr:$minute $ampm';
  }

  /// Format start and end time range (e.g. "09:05 AM - 10:05 AM")
  static String formatTimeRange(
    dynamic start,
    dynamic end, {
    String defaultValue = '',
  }) {
    if (start == null && end == null) return defaultValue;
    if (start != null && end != null) {
      final s = formatTime(start);
      final e = formatTime(end);
      if (s.isEmpty && e.isEmpty) return defaultValue;
      if (s.isEmpty) return e;
      if (e.isEmpty) return s;
      return '$s - $e';
    }
    if (start != null) return formatTime(start);
    return formatTime(end);
  }

  /// Format relative time elapsed (e.g. "Just now", "5m ago", "2h ago", "3d ago", "2w ago", "3mo ago", "1y ago").
  /// Parses any UTC timestamp representation and converts to device's local timezone.
  static String formatTimeAgo(dynamic raw, {String defaultValue = '—'}) {
    if (raw == null) return defaultValue;
    final rawStr = raw.toString().trim();
    if (rawStr.isEmpty) return defaultValue;

    final dt = parseUtc(raw);
    if (dt == null) return defaultValue;
    final now = DateTime.now();
    final diff = now.difference(dt);

    // Negative diff occurs if device clock is slightly behind server clock (clock skew).
    // Treat as "Just now" instead of falling back to date.
    if (diff.isNegative || diff.inSeconds < 60) {
      return 'Just now';
    }
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    }
    if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    }
    if (diff.inDays < 30) {
      final weeks = (diff.inDays / 7).floor();
      return '${weeks <= 0 ? 1 : weeks}w ago';
    }
    if (diff.inDays < 365) {
      final months = (diff.inDays / 30).floor();
      return '${months <= 0 ? 1 : months}mo ago';
    }
    final years = (diff.inDays / 365).floor();
    return '${years <= 0 ? 1 : years}y ago';
  }

  /// Format Chat date header ("Today", "Yesterday", or "21 Sep 2026")
  static String formatChatDateHeader(dynamic raw) {
    final dt = parseUtc(raw);
    if (dt == null) return '';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final msgDate = DateTime(dt.year, dt.month, dt.day);

    if (msgDate == today) return 'Today';
    if (msgDate == yesterday) return 'Yesterday';
    return '${dt.day} ${_months[dt.month - 1]} ${dt.year}';
  }

  /// Format Chat time (e.g. "11:30 AM")
  static String formatChatTime(dynamic raw) {
    return formatTime(raw, defaultValue: '');
  }

  /// Format date range (e.g. "21 Sep 2026 – 25 Sep 2026")
  static String formatRange(
    dynamic start,
    dynamic end, {
    String defaultValue = '—',
  }) {
    final startFmt = (start != null && start.toString().isNotEmpty)
        ? format(start)
        : null;
    final endFmt = (end != null && end.toString().isNotEmpty)
        ? format(end)
        : null;

    if (startFmt != null && endFmt != null) {
      return '$startFmt – $endFmt';
    } else if (startFmt != null) {
      return 'Since $startFmt';
    } else if (endFmt != null) {
      return 'Valid till $endFmt';
    }
    return defaultValue;
  }

  static const List<String> _weekdaysShort = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  static const List<String> _ordinals = ['1st', '2nd', '3rd', '4th', '5th'];

  /// Calculates the next upcoming DateTime for a circle based on its schedule.
  /// Handles monthly weekday occurrences (e.g. 2nd Tuesday), weekly cadences, explicit dates, and local times.
  static DateTime? calculateNextMeetingDateTime({
    dynamic rawDate,
    dynamic rawTime,
    String? frequency,
    String? dayOfWeek,
    dynamic weekOfMonth,
    String? rawFormattedText,
  }) {
    final now = DateTime.now();

    // 1. If an explicit valid date/time is provided
    if (rawDate != null && rawDate.toString().trim().isNotEmpty) {
      final parsedExplicit =
          parseEventDateTime(rawDate) ??
          parseUtc(rawDate) ??
          parseFlexible(rawDate);
      if (parsedExplicit != null) {
        return parsedExplicit;
      }
    }

    // 2. Extract and parse time (hours, minutes)
    int meetHour = 8;
    int meetMinute = 0;
    bool hasParsedTime = false;

    if (rawTime != null && rawTime.toString().trim().isNotEmpty) {
      final timeStr = rawTime.toString().trim();
      final timeRegex = RegExp(
        r'^(\d{1,2}):(\d{2})(?::(\d{2}))?(?:\s*(AM|PM|am|pm))?$',
      );
      final match = timeRegex.firstMatch(timeStr);
      if (match != null) {
        int h = int.tryParse(match.group(1)!) ?? 8;
        final m = int.tryParse(match.group(2)!) ?? 0;
        final ampm = match.group(4)?.toUpperCase();
        if (ampm == 'PM' && h < 12) h += 12;
        if (ampm == 'AM' && h == 12) h = 0;
        meetHour = h;
        meetMinute = m;
        hasParsedTime = true;
      } else {
        final parsedTimeDt = parseUtc(timeStr);
        if (parsedTimeDt != null) {
          meetHour = parsedTimeDt.hour;
          meetMinute = parsedTimeDt.minute;
          hasParsedTime = true;
        }
      }
    }

    // 3. Fallback time/day extraction from rawFormattedText if needed (e.g. "Monthly, Tuesday • 08:00:00")
    String? targetDayStr = dayOfWeek;
    String? targetFreqStr = frequency;
    dynamic targetWeek = weekOfMonth;

    if (rawFormattedText != null && rawFormattedText.trim().isNotEmpty) {
      final text = rawFormattedText.trim();
      final match = RegExp(
        r'(?:(Monthly|Weekly|Fortnightly|Daily)[,\s]+)?(?:(?:(\d)(?:st|nd|rd|th)?|(first|second|third|fourth|fifth))\s+)?([A-Za-z]+)\s*[•·-]\s*(\d{1,2}:\d{2}(?::\d{2})?(?:\s*[AaPp][Mm])?)',
        caseSensitive: false,
      ).firstMatch(text);

      if (match != null) {
        targetFreqStr ??= match.group(1);
        final weekNumStr = match.group(2) ?? match.group(3);
        if (weekNumStr != null && targetWeek == null) targetWeek = weekNumStr;
        targetDayStr ??= match.group(4);
        if (!hasParsedTime && match.group(5) != null) {
          final tMatch = RegExp(
            r'^(\d{1,2}):(\d{2})(?::(\d{2}))?(?:\s*(AM|PM|am|pm))?$',
          ).firstMatch(match.group(5)!);
          if (tMatch != null) {
            int h = int.tryParse(tMatch.group(1)!) ?? 8;
            final m = int.tryParse(tMatch.group(2)!) ?? 0;
            final ampm = tMatch.group(4)?.toUpperCase();
            if (ampm == 'PM' && h < 12) h += 12;
            if (ampm == 'AM' && h == 12) h = 0;
            meetHour = h;
            meetMinute = m;
            hasParsedTime = true;
          }
        }
      } else {
        // Maybe it's a parseable date string like "25 Sep, 6:30 PM"
        final dt =
            parseEventDateTime(text) ?? parseUtc(text) ?? parseFlexible(text);
        if (dt != null) return dt;
      }
    }

    // 4. Resolve Day of Week (1 = Monday, 7 = Sunday)
    int? targetWeekday;
    if (targetDayStr != null && targetDayStr.trim().isNotEmpty) {
      final clean = targetDayStr.trim().toLowerCase();
      if (clean.startsWith('mon') || clean == '1') {
        targetWeekday = 1;
      } else if (clean.startsWith('tue') || clean == '2') {
        targetWeekday = 2;
      } else if (clean.startsWith('wed') || clean == '3') {
        targetWeekday = 3;
      } else if (clean.startsWith('thu') || clean == '4') {
        targetWeekday = 4;
      } else if (clean.startsWith('fri') || clean == '5') {
        targetWeekday = 5;
      } else if (clean.startsWith('sat') || clean == '6') {
        targetWeekday = 6;
      } else if (clean.startsWith('sun') || clean == '7' || clean == '0') {
        targetWeekday = 7;
      }
    }

    if (targetWeekday == null) {
      return null;
    }

    // 5. Resolve Week Number (1..5) if given
    int? weekNum;
    if (targetWeek != null) {
      if (targetWeek is int) {
        weekNum = targetWeek;
      } else {
        final wStr = targetWeek.toString().trim().toLowerCase();
        if (wStr == '1' || wStr.contains('first') || wStr.contains('1st')) {
          weekNum = 1;
        } else if (wStr == '2' ||
            wStr.contains('second') ||
            wStr.contains('2nd')) {
          weekNum = 2;
        } else if (wStr == '3' ||
            wStr.contains('third') ||
            wStr.contains('3rd')) {
          weekNum = 3;
        } else if (wStr == '4' ||
            wStr.contains('fourth') ||
            wStr.contains('4th')) {
          weekNum = 4;
        } else if (wStr == '5' ||
            wStr.contains('fifth') ||
            wStr.contains('5th') ||
            wStr.contains('last')) {
          weekNum = 5;
        }
      }
    }

    final freq = (targetFreqStr ?? 'Monthly').toLowerCase();

    // 6. Calculate Next Date
    if (freq.contains('week')) {
      // Weekly / Fortnightly / Bi-weekly
      int daysAhead = (targetWeekday - now.weekday + 7) % 7;
      DateTime candidate = DateTime(
        now.year,
        now.month,
        now.day + daysAhead,
        meetHour,
        meetMinute,
      );
      if (daysAhead == 0 && candidate.isBefore(now)) {
        candidate = candidate.add(const Duration(days: 7));
      }
      return candidate;
    }

    // Monthly
    if (weekNum != null) {
      // Specific week of month (e.g. 2nd Tuesday)
      final firstDayOfMonth = DateTime(
        now.year,
        now.month,
        1,
        meetHour,
        meetMinute,
      );
      final firstOffset = (targetWeekday - firstDayOfMonth.weekday + 7) % 7;
      final dayOfMonth = 1 + firstOffset + (weekNum - 1) * 7;
      DateTime candidate = DateTime(
        now.year,
        now.month,
        dayOfMonth,
        meetHour,
        meetMinute,
      );

      if (candidate.isBefore(now)) {
        // Move to next month
        final nextMonthFirst = DateTime(
          now.year,
          now.month + 1,
          1,
          meetHour,
          meetMinute,
        );
        final nextOffset = (targetWeekday - nextMonthFirst.weekday + 7) % 7;
        final nextDay = 1 + nextOffset + (weekNum - 1) * 7;
        candidate = DateTime(
          now.year,
          now.month + 1,
          nextDay,
          meetHour,
          meetMinute,
        );
      }
      return candidate;
    } else {
      // Next upcoming occurrence of that weekday
      int daysAhead = (targetWeekday - now.weekday + 7) % 7;
      DateTime candidate = DateTime(
        now.year,
        now.month,
        now.day + daysAhead,
        meetHour,
        meetMinute,
      );
      if (daysAhead == 0 && candidate.isBefore(now)) {
        candidate = candidate.add(const Duration(days: 7));
      }
      return candidate;
    }
  }

  /// Formats circle meeting schedule into human readable local format:
  /// e.g. "2nd Tue, 13 Oct • 8:00 AM" or "Tue, 6 Oct • 8:00 AM"
  static String formatCircleMeetingSchedule({
    dynamic rawDate,
    dynamic rawTime,
    String? frequency,
    String? dayOfWeek,
    dynamic weekOfMonth,
    String? rawFormattedText,
    String defaultValue = 'Scheduled Monthly',
  }) {
    final nextDt = calculateNextMeetingDateTime(
      rawDate: rawDate,
      rawTime: rawTime,
      frequency: frequency,
      dayOfWeek: dayOfWeek,
      weekOfMonth: weekOfMonth,
      rawFormattedText: rawFormattedText,
    );

    if (nextDt != null) {
      final occ = ((nextDt.day - 1) ~/ 7) + 1;
      final ord = _ordinals[(occ - 1).clamp(0, 4)];
      final dayName = _weekdaysShort[nextDt.weekday - 1];
      final monthName = _months[nextDt.month - 1];
      final timeStr = formatTime(nextDt);
      return '$ord $dayName, ${nextDt.day} $monthName • $timeStr';
    }

    if (rawFormattedText != null && rawFormattedText.trim().isNotEmpty) {
      return rawFormattedText.trim();
    }

    return defaultValue;
  }
}
