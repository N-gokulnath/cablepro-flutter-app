/// Formatting utilities for currency, dates, and phone numbers
library;

import 'package:intl/intl.dart';

/// Formatters for display values
class Formatters {
  Formatters._();

  // Currency formatter (Indian Rupees)
  static final _currencyFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final _currencyFormatWithDecimals = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  // Date formatters
  static final _dateFormat = DateFormat('dd MMM yyyy');
  static final _dateTimeFormat = DateFormat('dd MMM yyyy, hh:mm a');
  static final _monthYearFormat = DateFormat('MMM yyyy');
  static final _shortDateFormat = DateFormat('dd/MM/yy');
  static final _isoDateFormat = DateFormat('yyyy-MM-dd');
  static final _billingPeriodFormat = DateFormat('yyyy-MM');

  /// Format currency without decimals (for display)
  static String currency(double amount) {
    return _currencyFormat.format(amount);
  }

  /// Format currency with decimals
  static String currencyPrecise(double amount) {
    return _currencyFormatWithDecimals.format(amount);
  }

  /// Format as compact currency (e.g., ₹1.2L, ₹50K)
  static String currencyCompact(double amount) {
    if (amount >= 10000000) {
      return '₹${(amount / 10000000).toStringAsFixed(1)}Cr';
    } else if (amount >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '₹${(amount / 1000).toStringAsFixed(1)}K';
    }
    return currency(amount);
  }

  /// Format date (e.g., 15 Jan 2026)
  static String date(DateTime date) {
    return _dateFormat.format(date);
  }

  /// Format date and time
  static String dateTime(DateTime date) {
    return _dateTimeFormat.format(date);
  }

  /// Format month and year (e.g., Jan 2026)
  static String monthYear(DateTime date) {
    return _monthYearFormat.format(date);
  }

  /// Format short date (e.g., 15/01/26)
  static String shortDate(DateTime date) {
    return _shortDateFormat.format(date);
  }

  /// Format to ISO date string (e.g., 2026-01-15)
  static String isoDate(DateTime date) {
    return _isoDateFormat.format(date);
  }

  /// Format billing period (e.g., 2026-01)
  static String billingPeriod(DateTime date) {
    return _billingPeriodFormat.format(date);
  }

  /// Parse billing period string to DateTime
  static DateTime? parseBillingPeriod(String period) {
    try {
      return _billingPeriodFormat.parse(period);
    } catch (_) {
      return null;
    }
  }

  /// Format phone number for display
  static String phone(String phone) {
    // Remove all non-digits
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    
    // Format based on length
    if (digits.length == 10) {
      return '+91-${digits.substring(0, 5)}-${digits.substring(5)}';
    } else if (digits.length == 12 && digits.startsWith('91')) {
      final num = digits.substring(2);
      return '+91-${num.substring(0, 5)}-${num.substring(5)}';
    }
    return phone;
  }

  /// Format phone for calling (tel: link)
  static String phoneForCall(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) {
      return '+91$digits';
    } else if (digits.length == 12 && digits.startsWith('91')) {
      return '+$digits';
    }
    return phone;
  }

  /// Format STB number
  static String stbNumber(String stb) {
    return stb.toUpperCase();
  }

  /// Relative time string (e.g., "2 days ago", "Just now")
  static String relativeTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 365) {
      final years = (difference.inDays / 365).floor();
      return '$years ${years == 1 ? 'year' : 'years'} ago';
    } else if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return '$months ${months == 1 ? 'month' : 'months'} ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'minute' : 'minutes'} ago';
    } else {
      return 'Just now';
    }
  }

  /// Format number with Indian numbering system
  static String number(int number) {
    final format = NumberFormat('#,##,###', 'en_IN');
    return format.format(number);
  }

  /// Truncate text with ellipsis
  static String truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength - 3)}...';
  }
}
