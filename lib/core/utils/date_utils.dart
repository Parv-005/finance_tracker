import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static DateTime parseDate(String dateString) {
    return DateTime.parse(dateString);
  }

  static String formatDate(DateTime date, {String pattern = 'dd MMM yyyy'}) {
    return DateFormat(pattern).format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }

  static List<T> filterByQuickFilter<T>(
    List<T> items,
    String? filter,
    DateTime Function(T) dateExtractor,
  ) {
    if (filter == null) return items;
    final now = DateTime.now();

    switch (filter) {
      case 'Today':
        return items.where((item) {
          final d = dateExtractor(item);
          return d.day == now.day &&
              d.month == now.month &&
              d.year == now.year;
        }).toList();
      case 'This Week':
        final weekStart = DateTime(now.year, now.month, now.day - now.weekday + 1);
        final weekEnd = weekStart.add(const Duration(days: 6));
        return items.where((item) {
          final d = dateExtractor(item);
          return !d.isBefore(weekStart) && !d.isAfter(weekEnd);
        }).toList();
      case 'This Month':
        return items.where((item) {
          final d = dateExtractor(item);
          return d.month == now.month && d.year == now.year;
        }).toList();
      default:
        return items;
    }
  }

  static List<T> filterByDateRange<T>(
    List<T> items,
    DateTimeRange? range,
    DateTime Function(T) dateExtractor,
  ) {
    if (range == null) return items;
    return items.where((item) {
      final d = dateExtractor(item);
      return !d.isBefore(range.start) && !d.isAfter(range.end);
    }).toList();
  }

  static List<T> filterByCategory<T>(
    List<T> items,
    String? category,
    String Function(T) categoryExtractor,
  ) {
    if (category == null) return items;
    return items.where((item) => categoryExtractor(item) == category).toList();
  }
}
