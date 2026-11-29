import 'package:intl/intl.dart';

/// Date and time labels used across the app, in one place so every
/// screen formats dates the same way.
class Formatters {
  Formatters._();

  /// "Mon, 2 Dec 2026"
  static String fullDate(DateTime date) =>
      DateFormat('EEE, d MMM yyyy').format(date);

  /// "2 Dec 2026"
  static String shortDate(DateTime date) =>
      DateFormat('d MMM yyyy').format(date);

  /// "9:30 AM"
  static String time(DateTime date) => DateFormat('h:mm a').format(date);

  /// "Monday"
  static String weekday(DateTime date) => DateFormat('EEEE').format(date);

  /// "MON"
  static String weekdayShort(DateTime date) =>
      DateFormat('EEE').format(date).toUpperCase();

  /// "December 2026"
  static String monthYear(DateTime date) =>
      DateFormat('MMMM yyyy').format(date);

  /// "2.4k" for big numbers.
  static String compact(int value) => NumberFormat.compact().format(value);
}
