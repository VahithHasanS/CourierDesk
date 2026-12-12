import 'package:intl/intl.dart';

abstract final class Dates {
  static final DateFormat _date = DateFormat('dd MMM yyyy');
  static final DateFormat _day = DateFormat('EEE, dd MMM');
  static final DateFormat _time = DateFormat('h:mm a');
  static final DateFormat _dateTime = DateFormat('dd MMM yyyy, h:mm a');
  static final DateFormat _month = DateFormat('MMM yyyy');

  static String date(DateTime value) => _date.format(value);

  static String dateTime(DateTime value) => _dateTime.format(value);

  static String day(DateTime value) => _day.format(value);

  static String time(DateTime value) => _time.format(value);

  static String month(DateTime value) => _month.format(value);

  static String relative(DateTime value) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(value.year, value.month, value.day);
    final days = today.difference(target).inDays;
    if (days == 0) return 'Today';
    if (days == 1) return 'Yesterday';
    if (days < 7) return _day.format(value);
    return date(value);
  }

  static String greeting([DateTime? now]) {
    final hour = (now ?? DateTime.now()).hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static DateTime startOfDay(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static DateTime startOfMonth(DateTime value) =>
      DateTime(value.year, value.month);
}
