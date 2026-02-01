/// Dashboard data models
library;

/// Dashboard metrics summary
class DashboardMetrics {
  final int totalCustomers;
  final int activeCustomers;
  final int inactiveCustomers;
  final double totalOutstanding;
  final double todayCollection;
  final double weekCollection;
  final double monthCollection;
  final int overdueCustomers;
  final DateTime? lastUpdated;

  const DashboardMetrics({
    required this.totalCustomers,
    required this.activeCustomers,
    required this.inactiveCustomers,
    required this.totalOutstanding,
    required this.todayCollection,
    required this.weekCollection,
    required this.monthCollection,
    required this.overdueCustomers,
    this.lastUpdated,
  });

  /// Empty metrics for initial state
  factory DashboardMetrics.empty() => DashboardMetrics(
    totalCustomers: 0,
    activeCustomers: 0,
    inactiveCustomers: 0,
    totalOutstanding: 0,
    todayCollection: 0,
    weekCollection: 0,
    monthCollection: 0,
    overdueCustomers: 0,
    lastUpdated: DateTime.now(),
  );

  /// Create from JSON (API response)
  factory DashboardMetrics.fromJson(Map<String, dynamic> json) {
    return DashboardMetrics(
      totalCustomers: json['total_customers'] as int? ?? 0,
      activeCustomers: json['active_customers'] as int? ?? 0,
      inactiveCustomers: json['inactive_customers'] as int? ?? 0,
      totalOutstanding: (json['total_outstanding'] as num?)?.toDouble() ?? 0,
      todayCollection: (json['today_collection'] as num?)?.toDouble() ?? 0,
      weekCollection: (json['week_collection'] as num?)?.toDouble() ?? 0,
      monthCollection: (json['month_collection'] as num?)?.toDouble() ?? 0,
      overdueCustomers: json['overdue_customers'] as int? ?? 0,
      lastUpdated: json['last_updated'] != null
          ? DateTime.parse(json['last_updated'] as String)
          : DateTime.now(),
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'total_customers': totalCustomers,
      'active_customers': activeCustomers,
      'inactive_customers': inactiveCustomers,
      'total_outstanding': totalOutstanding,
      'today_collection': todayCollection,
      'week_collection': weekCollection,
      'month_collection': monthCollection,
      'overdue_customers': overdueCustomers,
      'last_updated': lastUpdated?.toIso8601String(),
    };
  }

  /// Collection rate (percentage of customers who paid this month)
  double get collectionRate {
    if (activeCustomers == 0) return 0;
    final paidCustomers = activeCustomers - overdueCustomers;
    return (paidCustomers / activeCustomers) * 100;
  }
}

/// Operator breakdown for admin dashboard
class OperatorBreakdown {
  final int operatorId;
  final String operatorName;
  final String? operatorPhone;
  final int totalCustomers;
  final int activeCustomers;
  final double totalOutstanding;
  final double todayCollection;
  final double monthCollection;

  const OperatorBreakdown({
    required this.operatorId,
    required this.operatorName,
    this.operatorPhone,
    required this.totalCustomers,
    required this.activeCustomers,
    required this.totalOutstanding,
    required this.todayCollection,
    required this.monthCollection,
  });

  factory OperatorBreakdown.fromJson(Map<String, dynamic> json) {
    return OperatorBreakdown(
      operatorId: json['operator_id'] as int,
      operatorName: json['operator_name'] as String,
      operatorPhone: json['operator_phone'] as String?,
      totalCustomers: json['total_customers'] as int? ?? 0,
      activeCustomers: json['active_customers'] as int? ?? 0,
      totalOutstanding: (json['total_outstanding'] as num?)?.toDouble() ?? 0,
      todayCollection: (json['today_collection'] as num?)?.toDouble() ?? 0,
      monthCollection: (json['month_collection'] as num?)?.toDouble() ?? 0,
    );
  }
}

/// Dashboard data combining metrics and operator breakdown
class DashboardData {
  final DashboardMetrics metrics;
  final List<OperatorBreakdown> operatorBreakdown;
  final DateRange? dateRange;

  const DashboardData({
    required this.metrics,
    this.operatorBreakdown = const [],
    this.dateRange,
  });

  factory DashboardData.empty() => DashboardData(
    metrics: DashboardMetrics.empty(),
  );

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      metrics: DashboardMetrics.fromJson(json['metrics'] as Map<String, dynamic>),
      operatorBreakdown: (json['operator_breakdown'] as List<dynamic>?)
          ?.map((e) => OperatorBreakdown.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
    );
  }
}

/// Date range for filtering
class DateRange {
  final DateTime start;
  final DateTime end;

  const DateRange({required this.start, required this.end});

  /// Today
  factory DateRange.today() {
    final now = DateTime.now();
    return DateRange(
      start: DateTime(now.year, now.month, now.day),
      end: DateTime(now.year, now.month, now.day, 23, 59, 59),
    );
  }

  /// This week
  factory DateRange.thisWeek() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    return DateRange(
      start: DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day),
      end: DateTime(now.year, now.month, now.day, 23, 59, 59),
    );
  }

  /// This month
  factory DateRange.thisMonth() {
    final now = DateTime.now();
    return DateRange(
      start: DateTime(now.year, now.month, 1),
      end: DateTime(now.year, now.month, now.day, 23, 59, 59),
    );
  }

  /// Last month
  factory DateRange.lastMonth() {
    final now = DateTime.now();
    final lastMonth = DateTime(now.year, now.month - 1, 1);
    return DateRange(
      start: lastMonth,
      end: DateTime(now.year, now.month, 0, 23, 59, 59),
    );
  }

  /// Get duration in days
  int get days => end.difference(start).inDays + 1;

  /// Check if date is within range
  bool contains(DateTime date) {
    return date.isAfter(start.subtract(const Duration(seconds: 1))) &&
           date.isBefore(end.add(const Duration(seconds: 1)));
  }
}
