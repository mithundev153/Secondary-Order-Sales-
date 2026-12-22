import 'package:intl/intl.dart';

class DateTimeHelper {
  DateTimeHelper._();

  ///==============================
  /// TO DISPLAY ONLY DATE IN UI
  ///==============================
  /// Use when the API returns a date-only value (e.g. "2026-08-04").
  static String toDate({DateTime? date, String? format = 'dd MMM yyyy'}) {
    try {
      if (date == null || format == null || format.isEmpty) {
        return ' - ';
      }

      return DateFormat(format).format(date);
    } catch (e) {
      return ' - ';
    }
  }

  ///==============================
  /// TO DISPLAY A SHORT DAY RANGE IN UI
  ///==============================
  /// "Sep 1–4" within a month, "Jul 1 – Aug 15" across months.
  static String toDayRange(DateTime from, DateTime to) {
    if (from.day == to.day && from.month == to.month && from.year == to.year) {
      return toDate(date: from, format: 'MMM d');
    }
    if (from.month == to.month && from.year == to.year) {
      return '${toDate(date: from, format: 'MMM d')}–${to.day}';
    }
    return '${toDate(date: from, format: 'MMM d')} – ${toDate(date: to, format: 'MMM d')}';
  }

  ///==============================
  /// TO DISPLAY DATE-TIME IN UI
  ///==============================
  /// Use when the API returns a UTC date-time (e.g. "2026-08-04T05:41:50Z").
  /// Converts the value to the device's local timezone.
  static String toLocalDateTime({DateTime? date, String format = 'EEE, dd MMM yyyy hh:mm a'}) {
    try {
      if (date == null) {
        return ' - ';
      }

      return DateFormat(format).format(date.toLocal());
    } catch (e) {
      return ' - ';
    }
  }

  ///==============================
  /// TO SEND ONLY DATE TO API
  ///==============================
  /// Use to send a date-only value to the API ("yyyy-MM-dd").
  static String toApiDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  ///==============================
  /// TO SEND DATE-TIME TO API
  ///==============================
  /// Use to send a UTC date-time to the API ("yyyy-MM-dd HH:mm:ss").
  static String toUtcDateTime({DateTime? date}) {
    try {
      if (date == null) {
        return ' - ';
      }

      return DateFormat('yyyy-MM-dd HH:mm:ss').format(date.toUtc());
    } catch (e) {
      return ' - ';
    }
  }

  /// Use to send a UTC date-time as ISO 8601 with milliseconds ("2026-11-18T06:18:34.000Z"), as the
  /// offline sync (`POST /api/v1/sync`) takes it.
  static String toUtcIso({required DateTime date}) =>
      '${DateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS").format(date.toUtc())}Z';

  /// Use to send a UTC date-time as ISO 8601 to the second ("2026-11-22T07:39:01Z"), as the sync
  /// manifest gives its times.
  static String toUtcIsoSeconds({required DateTime date}) =>
      '${DateFormat("yyyy-MM-dd'T'HH:mm:ss").format(date.toUtc())}Z';

  static String toLocalTimeFromString({
    String? raw,
    String format = 'h:mm a',
    String fallback = '--',
  }) {
    if (raw == null || raw.isEmpty) return fallback;
    try {
      final utcString = raw.endsWith('Z') ? raw : '${raw.replaceFirst(' ', 'T')}Z';
      final dateTime = DateTime.parse(utcString);
      return DateFormat(format).format(dateTime.toLocal());
    } catch (_) {
      return fallback;
    }
  }

  ///==============================
  /// UTC DATE-TIME STRING -> LOCAL DateTime
  ///==============================
  /// Parses the same UTC values [toLocalTimeFromString] formats, for when the
  /// caller needs the instant itself (e.g. to place it on a timeline).
  static DateTime? toLocalDateTimeFromString(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final utcString = raw.endsWith('Z') ? raw : '${raw.replaceFirst(' ', 'T')}Z';
      return DateTime.parse(utcString).toLocal();
    } catch (_) {
      return null;
    }
  }

  ///==============================
  /// BARE "HH:mm" TIME STRING -> MINUTES SINCE MIDNIGHT
  ///==============================
  /// For clock-only values such as attendance's present_before: "10:00".
  static int? minutesOfDayFromTimeString(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final parts = raw.trim().split(':');
      if (parts.length < 2) return null;
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1].split(RegExp(r'[^0-9]')).first);
      return hour * 60 + minute;
    } catch (_) {
      return null;
    }
  }

  ///==============================
  /// BARE "HH:mm" TIME STRING -> 12-HOUR WITH AM/PM
  ///==============================
  /// For values with no date or timezone attached — just a clock time,
  /// e.g. attendance's check_in_time: "10:41". This is a display
  /// reformat of the exact digits the API sent, NOT a timezone
  /// conversion (there's no instant to convert — toLocalTimeFromString
  /// is for that case, when the API sends a real UTC date-time).
  static String to12HourFromTimeString(String? raw, {String format = 'h:mm a', String fallback = '--'}) {
    if (raw == null || raw.isEmpty) return fallback;
    try {
      final parts = raw.trim().split(':');
      if (parts.length < 2) return fallback;
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1].split(RegExp(r'[^0-9]')).first);
      final asTime = DateTime(2000, 1, 1, hour, minute);
      return DateFormat(format).format(asTime);
    } catch (_) {
      return fallback;
    }
  }

  static String formatHoursDuration(double? hours, {String fallback = '--'}) {
    if (hours == null || hours <= 0) return fallback;
    final totalMinutes = (hours * 60).round();
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    if (h <= 0) return '${m}m';
    if (m <= 0) return '${h}h';
    return '${h}h ${m}m';
  }

  static String timeAgo(String? dateString) {
    try {
      if (dateString == null || dateString.isEmpty) return ' - ';
      final utcString = dateString.endsWith('Z') ? dateString : '${dateString}Z';
      final dateTime = DateTime.parse(utcString).toLocal();
      final now = DateTime.now();
      final diff = now.difference(dateTime);

      if (diff.inMinutes < 1) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      if (diff.inDays < 7) return '${diff.inDays}d ago';
      return DateFormat('dd MMM yyyy').format(dateTime);
    } catch (_) {
      return dateString ?? ' - ';
    }
  }

  ///==============================
  /// TO COMPARE ONLY DATE
  ///==============================
  /// Compares calendar dates while ignoring the time of day.
  /// Use for date-only values where time zone conversion is irrelevant.
  /// Returns <0 if [a] is earlier, 0 if same day, >0 if later.
  static int compareDate(DateTime a, DateTime b) {
    return _dateOnly(a).compareTo(_dateOnly(b));
  }

  ///==============================
  /// TO COMPARE DATE-TIME
  ///==============================
  /// Compares [a] and [b] as absolute moments, including time of day.
  /// Use when the values represent real instants.
  /// Returns <0 if [a] is before, 0 if same moment, >0 if after.
  static int compareDateTime(DateTime a, DateTime b) {
    return a.compareTo(b);
  }

  /// The calendar day a value falls on, with the time of day dropped.
  static DateTime _dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

  static bool isDateRangeValid(
    DateTime? selectedStartDate,
    DateTime? selectedEndDate,
  ) {
    if (selectedStartDate == null || selectedEndDate == null) {
      return false;
    }

    return selectedEndDate.isAfter(selectedStartDate) || selectedEndDate.isAtSameMomentAs(selectedStartDate);
  }
}
