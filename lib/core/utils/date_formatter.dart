import 'package:intl/intl.dart';

class DateFormatter {
  static final DateFormat _shortDate = DateFormat('dd MMM yyyy');
  static final DateFormat _dateTime = DateFormat('dd MMM yyyy, hh:mm a');
  static final DateFormat _timeOnly = DateFormat('hh:mm a');
  static final DateFormat _monthYear = DateFormat('MMMM yyyy');

  static String formatDate(DateTime dt) => _shortDate.format(dt);
  static String formatDateTime(DateTime dt) => _dateTime.format(dt);
  static String formatTime(DateTime dt) => _timeOnly.format(dt);
  static String formatMonthYear(DateTime dt) => _monthYear.format(dt);

  /// Format trip duration in hours or days
  static String formatDuration(DateTime start, DateTime end) {
    final diff = end.difference(start);
    final hours = diff.inHours;
    if (hours < 24) {
      return '$hours hr${hours == 1 ? '' : 's'}';
    }
    final days = (hours / 24).ceil();
    return '$days day${days == 1 ? '' : 's'} ($hours hrs)';
  }
}
