/// Extension methods for common types
library;

import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

/// String extensions
extension StringExtensions on String {
  /// Capitalize first letter
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Capitalize each word
  String titleCase() {
    return split(' ').map((word) => word.capitalize()).join(' ');
  }

  /// Convert to phone URI for calling
  String toPhoneUri() {
    final cleaned = replaceAll(RegExp(r'\D'), '');
    if (cleaned.length == 10) {
      return 'tel:+91$cleaned';
    }
    return 'tel:$cleaned';
  }

  /// Convert to WhatsApp URI
  String toWhatsAppUri([String? message]) {
    final cleaned = replaceAll(RegExp(r'\D'), '');
    final phone = cleaned.length == 10 ? '91$cleaned' : cleaned;
    if (message != null) {
      return 'https://wa.me/$phone?text=${Uri.encodeComponent(message)}';
    }
    return 'https://wa.me/$phone';
  }

  /// Check if valid email
  bool get isValidEmail {
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return regex.hasMatch(this);
  }

  /// Check if valid phone number
  bool get isValidPhone {
    final cleaned = replaceAll(RegExp(r'[\s\-]'), '');
    final regex = RegExp(r'^(\+91)?[6-9]\d{9}$');
    return regex.hasMatch(cleaned);
  }
}

/// DateTime extensions
extension DateTimeExtensions on DateTime {
  /// Check if same day as another date
  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }

  /// Check if today
  bool get isToday => isSameDay(DateTime.now());

  /// Check if yesterday
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return isSameDay(yesterday);
  }

  /// Get start of day
  DateTime get startOfDay => DateTime(year, month, day);

  /// Get end of day
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59);

  /// Get start of month
  DateTime get startOfMonth => DateTime(year, month, 1);

  /// Get end of month
  DateTime get endOfMonth => DateTime(year, month + 1, 0, 23, 59, 59);

  /// Get billing period string (YYYY-MM)
  String get billingPeriod => '${year.toString()}-${month.toString().padLeft(2, '0')}';

  /// Add months
  DateTime addMonths(int months) {
    return DateTime(year, month + months, day);
  }
}

/// BuildContext extensions
extension ContextExtensions on BuildContext {
  /// Get theme
  ThemeData get theme => Theme.of(this);

  /// Get color scheme
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  /// Get text theme
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// Get screen size
  Size get screenSize => MediaQuery.of(this).size;

  /// Get screen width
  double get screenWidth => MediaQuery.of(this).size.width;

  /// Get screen height
  double get screenHeight => MediaQuery.of(this).size.height;

  /// Check if tablet
  bool get isTablet => screenWidth >= 600;

  /// Check if landscape
  bool get isLandscape => MediaQuery.of(this).orientation == Orientation.landscape;

  /// Show snackbar
  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? colorScheme.error : null,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Show success snackbar
  void showSuccess(String message) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Show error snackbar
  void showError(String message) {
    showSnackBar(message, isError: true);
  }
}

/// Num extensions
extension NumExtensions on num {
  /// Format as currency
  String get toCurrency => '${AppConstants.currencySymbol}${toStringAsFixed(0)}';

  /// Format as currency with decimals
  String get toCurrencyPrecise => '${AppConstants.currencySymbol}${toStringAsFixed(2)}';
}

/// List extensions
extension ListExtensions<T> on List<T> {
  /// Safe first element
  T? get firstOrNull => isEmpty ? null : first;

  /// Safe last element
  T? get lastOrNull => isEmpty ? null : last;

  /// Get element at index or null
  T? elementAtOrNull(int index) {
    if (index < 0 || index >= length) return null;
    return this[index];
  }
}
