/// API configuration constants
library;

/// API endpoints and configuration
class ApiConstants {
  ApiConstants._();

  // Base URLs (configurable for dev/prod)
  static const String baseUrlDev = 'http://localhost:8000/api';
  static const String baseUrlProd = 'https://api.cablepro.com/api';

  // Current environment (change for deployment)
  static const bool isProduction = false;
  static String get baseUrl => isProduction ? baseUrlProd : baseUrlDev;

  // Timeouts
  static const int connectionTimeoutSeconds = 30;
  static const int receiveTimeoutSeconds = 30;

  // Auth endpoints
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String forgotPassword = '/auth/forgot-password';

  // Dashboard
  static const String dashboard = '/dashboard';

  // Customers
  static const String customers = '/customers';
  static String customerById(int id) => '/customers/$id';

  // Payments
  static const String payments = '/payments';
  static String paymentById(int id) => '/payments/$id';
  static String customerPayments(int customerId) => '/customers/$customerId/payments';

  // Users (admin only)
  static const String users = '/users';
  static String userById(int id) => '/users/$id';

  // Reports
  static const String reportOutstanding = '/reports/outstanding';
  static const String reportCollection = '/reports/collection';

  // Import/Export
  static const String importCustomers = '/import/customers';
  static const String exportCustomers = '/export/customers';
  static const String exportPayments = '/export/payments';
}
