import 'package:flutter/material.dart' show DateTimeRange;
import 'package:intl/intl.dart';

/// Centralised date / number / currency formatting (uses `intl`). Don't build
/// `DateFormat`/`NumberFormat` ad-hoc in widgets — add a helper here.
class Formatters {
  Formatters._();

  static String currency(num value, {String symbol = '\$', int decimals = 2}) {
    return NumberFormat.currency(
      symbol: symbol,
      decimalDigits: decimals,
    ).format(value);
  }

  static String compactNumber(num value) =>
      NumberFormat.compact().format(value);

  static String decimal(num value, {int decimals = 1}) =>
      NumberFormat('#,##0.${'0' * decimals}').format(value);

  static String percent(num fraction, {int decimals = 0}) =>
      NumberFormat.percentPattern().format(fraction);

  static String date(DateTime date, [String pattern = 'dd MMM yyyy']) =>
      DateFormat(pattern).format(date);

  static String dateTime(DateTime date) =>
      DateFormat('dd MMM yyyy, HH:mm').format(date);

  static String dateRange(DateTimeRange range) =>
      '${date(range.start)} – ${date(range.end)}';

  static String relativeTime(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return Formatters.date(date);
  }
}
