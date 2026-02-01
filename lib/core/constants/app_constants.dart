/// Application-wide constants
library;

/// App metadata and configuration
class AppConstants {
  AppConstants._();

  // App info
  static const String appName = 'CablePro';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';

  // Session
  static const int sessionTimeoutMinutes = 30;
  static const int autoSaveDraftSeconds = 30;

  // Pagination
  static const int defaultPageSize = 20;
  static const int dashboardCacheMinutes = 5;

  // Sync
  static const int syncIntervalMinutes = 15;
  static const int maxSyncRetries = 3;
  static const int syncRetryDelaySeconds = 30;

  // Search
  static const int searchDebounceMs = 300;

  // UI
  static const double borderRadius = 12.0;
  static const double cardElevation = 2.0;
  static const int animationDurationMs = 300;

  // Currency
  static const String currencySymbol = '₹';
  static const String currencyCode = 'INR';
  static const String locale = 'en_IN';
}

/// User roles
enum UserRole {
  admin,
  operator;

  bool get isAdmin => this == UserRole.admin;
  bool get isOperator => this == UserRole.operator;
}

/// Customer status
enum CustomerStatus {
  active,
  inactive;

  String get displayName => switch (this) {
    CustomerStatus.active => 'Active',
    CustomerStatus.inactive => 'Inactive',
  };
}

/// Payment methods
enum PaymentMethod {
  cash,
  upi,
  card,
  transfer,
  cheque;

  String get displayName => switch (this) {
    PaymentMethod.cash => 'Cash',
    PaymentMethod.upi => 'UPI',
    PaymentMethod.card => 'Card',
    PaymentMethod.transfer => 'Bank Transfer',
    PaymentMethod.cheque => 'Cheque',
  };
}

/// Sync status
enum SyncStatus {
  synced,
  pending,
  failed;
}

/// Sync action types
enum SyncAction {
  create,
  update,
  delete;
}

/// Entity types for sync
enum EntityType {
  customer,
  payment,
  user;
}
