/// Payment data model
library;

import '../../../core/constants/app_constants.dart';

/// Payment entity
class Payment {
  final int? id;
  final int customerId;
  final String? customerName;
  final String? customerStb;
  final DateTime paymentDate;
  final double amount;
  final PaymentMethod paymentMethod;
  final String billingPeriod; // Format: YYYY-MM
  final String? referenceId;
  final String? notes;
  final bool synced;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Payment({
    this.id,
    required this.customerId,
    this.customerName,
    this.customerStb,
    required this.paymentDate,
    required this.amount,
    required this.paymentMethod,
    required this.billingPeriod,
    this.referenceId,
    this.notes,
    this.synced = false,
    this.createdAt,
    this.updatedAt,
  });

  /// Create an empty payment for forms
  factory Payment.empty(int customerId) => Payment(
    customerId: customerId,
    paymentDate: DateTime.now(),
    amount: 0,
    paymentMethod: PaymentMethod.cash,
    billingPeriod: _getCurrentBillingPeriod(),
  );

  /// Get current billing period
  static String _getCurrentBillingPeriod() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }

  /// Create from JSON (API response)
  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] as int?,
      customerId: json['customer_id'] as int,
      customerName: json['customer_name'] as String?,
      customerStb: json['customer_stb'] as String?,
      paymentDate: DateTime.parse(json['payment_date'] as String),
      amount: (json['amount'] as num).toDouble(),
      paymentMethod: PaymentMethod.values.firstWhere(
        (m) => m.name == json['payment_method'],
        orElse: () => PaymentMethod.cash,
      ),
      billingPeriod: json['billing_period'] as String,
      referenceId: json['reference_id'] as String?,
      notes: json['notes'] as String?,
      synced: json['synced'] as bool? ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  /// Convert to JSON (API request)
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'customer_id': customerId,
      'payment_date': paymentDate.toIso8601String(),
      'amount': amount,
      'payment_method': paymentMethod.name,
      'billing_period': billingPeriod,
      if (referenceId != null) 'reference_id': referenceId,
      if (notes != null) 'notes': notes,
    };
  }

  /// Create a copy with updated fields
  Payment copyWith({
    int? id,
    int? customerId,
    String? customerName,
    String? customerStb,
    DateTime? paymentDate,
    double? amount,
    PaymentMethod? paymentMethod,
    String? billingPeriod,
    String? referenceId,
    String? notes,
    bool? synced,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Payment(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerStb: customerStb ?? this.customerStb,
      paymentDate: paymentDate ?? this.paymentDate,
      amount: amount ?? this.amount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      billingPeriod: billingPeriod ?? this.billingPeriod,
      referenceId: referenceId ?? this.referenceId,
      notes: notes ?? this.notes,
      synced: synced ?? this.synced,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Get billing period as DateTime
  DateTime get billingPeriodDate {
    final parts = billingPeriod.split('-');
    return DateTime(int.parse(parts[0]), int.parse(parts[1]));
  }

  /// Get formatted billing period (e.g., "Jan 2026")
  String get billingPeriodFormatted {
    final date = billingPeriodDate;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Payment && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Payment(id: $id, customer: $customerId, amount: $amount)';
}

/// Filter options for payment list
class PaymentFilter {
  final String? searchQuery;
  final DateTime? startDate;
  final DateTime? endDate;
  final PaymentMethod? paymentMethod;
  final int? customerId;
  final int? operatorId;
  final String? billingPeriod;
  final PaymentSortField sortField;
  final bool sortAscending;

  const PaymentFilter({
    this.searchQuery,
    this.startDate,
    this.endDate,
    this.paymentMethod,
    this.customerId,
    this.operatorId,
    this.billingPeriod,
    this.sortField = PaymentSortField.paymentDate,
    this.sortAscending = false,
  });

  PaymentFilter copyWith({
    String? searchQuery,
    DateTime? startDate,
    DateTime? endDate,
    PaymentMethod? paymentMethod,
    int? customerId,
    int? operatorId,
    String? billingPeriod,
    PaymentSortField? sortField,
    bool? sortAscending,
  }) {
    return PaymentFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      customerId: customerId ?? this.customerId,
      operatorId: operatorId ?? this.operatorId,
      billingPeriod: billingPeriod ?? this.billingPeriod,
      sortField: sortField ?? this.sortField,
      sortAscending: sortAscending ?? this.sortAscending,
    );
  }

  /// Clear all filters
  PaymentFilter clear() => const PaymentFilter();

  /// Check if any filter is active
  bool get hasActiveFilters =>
      searchQuery != null ||
      startDate != null ||
      endDate != null ||
      paymentMethod != null ||
      customerId != null ||
      operatorId != null ||
      billingPeriod != null;

  /// Today's filter
  factory PaymentFilter.today() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return PaymentFilter(startDate: startOfDay, endDate: endOfDay);
  }

  /// This week's filter
  factory PaymentFilter.thisWeek() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    return PaymentFilter(
      startDate: DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day),
      endDate: now,
    );
  }

  /// This month's filter
  factory PaymentFilter.thisMonth() {
    final now = DateTime.now();
    return PaymentFilter(
      startDate: DateTime(now.year, now.month, 1),
      endDate: now,
    );
  }
}

/// Sort fields for payment list
enum PaymentSortField {
  paymentDate,
  amount,
  customerName,
  billingPeriod;

  String get displayName => switch (this) {
    PaymentSortField.paymentDate => 'Payment Date',
    PaymentSortField.amount => 'Amount',
    PaymentSortField.customerName => 'Customer Name',
    PaymentSortField.billingPeriod => 'Billing Period',
  };
}

/// Payment summary for reports
class PaymentSummary {
  final double totalAmount;
  final int totalCount;
  final Map<PaymentMethod, double> byMethod;
  final Map<String, double> byDate; // Date -> Amount

  const PaymentSummary({
    required this.totalAmount,
    required this.totalCount,
    required this.byMethod,
    required this.byDate,
  });

  double get averageAmount => totalCount > 0 ? totalAmount / totalCount : 0;
}
