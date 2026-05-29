import 'package:venturo_skeleton/app/core/utils/formatters.dart';

extension DateX on DateTime {
  String format([String pattern = 'dd MMM yyyy']) =>
      Formatters.date(this, pattern);

  String get relative => Formatters.relativeTime(this);

  DateTime get startOfDay => DateTime(year, month, day);
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999);

  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  bool get isToday => isSameDay(DateTime.now());

  bool isBetween(DateTime start, DateTime end) =>
      !isBefore(start.startOfDay) && !isAfter(end.endOfDay);
}
