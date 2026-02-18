import 'package:intl/intl.dart';

class FormatUtils {
  FormatUtils._();

  /// Format price as Indonesian Rupiah
  static String formatIDR(double price) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'IDR ',
      decimalDigits: 2,
    );
    return formatter.format(price);
  }

  /// Format percentage with sign
  static String formatPercent(double percent) {
    final sign = percent >= 0 ? '+' : '';
    return '$sign${percent.toStringAsFixed(2)}%';
  }

  /// Format date string to readable format
  static String formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return dateString;
    }
  }

  /// Get relative time label (e.g., "Today", "2 days ago")
  static String getRelativeTimeLabel(int daysAgo) {
    if (daysAgo == 0) return 'Today';
    if (daysAgo == 1) return 'Yesterday';
    return '$daysAgo days ago';
  }
}

/// Validation utilities
class ValidationUtils {
  ValidationUtils._();

  /// Check if a value is within a valid range
  static bool isInRange(double value, double min, double max) {
    return value >= min && value <= max;
  }

  /// Check if a list is not null and not empty
  static bool isListValid<T>(List<T>? list) {
    return list != null && list.isNotEmpty;
  }
}
