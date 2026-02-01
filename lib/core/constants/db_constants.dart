/// Database table and column constants
library;

/// Database constants
class DbConstants {
  DbConstants._();

  // Database info
  static const String databaseName = 'cablepro.db';
  static const int databaseVersion = 1;

  // Table names
  static const String tableUsers = 'users';
  static const String tableCustomers = 'customers';
  static const String tablePayments = 'payments';
  static const String tableSyncQueue = 'sync_queue';
  static const String tableAppSettings = 'app_settings';

  // FTS virtual table for customer search
  static const String tableCustomersFts = 'customers_fts';
}
