/// Customer data model
library;

import '../../../core/constants/app_constants.dart';

/// Customer entity
class Customer {
  final int? id;
  final String name;
  final String phone;
  final String? altPhone;
  final String? email;
  final String address;
  final String? landmark;
  final String stbNumber;
  final String? package;
  final double monthlyCharge;
  final DateTime? installationDate;
  final CustomerStatus status;
  final int? operatorId;
  final String? operatorName;
  final bool synced;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // Computed fields (from payments)
  final double? outstandingAmount;
  final DateTime? lastPaymentDate;
  final int? monthsOverdue;

  // Helper getter for UI compatibility
  double get balance => outstandingAmount ?? 0.0;

  const Customer({
    this.id,
    required this.name,
    required this.phone,
    this.altPhone,
    this.email,
    required this.address,
    this.landmark,
    required this.stbNumber,
    this.package,
    required this.monthlyCharge,
    this.installationDate,
    this.status = CustomerStatus.active,
    this.operatorId,
    this.operatorName,
    this.synced = false,
    this.createdAt,
    this.updatedAt,
    this.outstandingAmount,
    this.lastPaymentDate,
    this.monthsOverdue,
  });

  /// Create an empty customer for forms
  factory Customer.empty() => Customer(
    name: '',
    phone: '',
    address: '',
    stbNumber: '',
    monthlyCharge: 0,
    installationDate: DateTime.now(),
  );

  /// Create from JSON (API response)
  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] as int?,
      name: json['name'] as String,
      phone: json['phone'] as String,
      altPhone: json['alt_phone'] as String?,
      email: json['email'] as String?,
      address: json['address'] as String,
      landmark: json['landmark'] as String?,
      stbNumber: json['stb_number'] as String,
      package: json['package'] as String?,
      monthlyCharge: (json['monthly_charge'] as num).toDouble(),
      installationDate: json['installation_date'] != null
          ? DateTime.parse(json['installation_date'] as String)
          : null,
      status: CustomerStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => CustomerStatus.active,
      ),
      operatorId: json['operator_id'] as int?,
      operatorName: json['operator_name'] as String?,
      synced: json['synced'] as bool? ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      outstandingAmount: (json['outstanding_amount'] as num?)?.toDouble(),
      lastPaymentDate: json['last_payment_date'] != null
          ? DateTime.parse(json['last_payment_date'] as String)
          : null,
      monthsOverdue: json['months_overdue'] as int?,
    );
  }

  /// Convert to JSON (API request)
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'phone': phone,
      if (altPhone != null) 'alt_phone': altPhone,
      if (email != null) 'email': email,
      'address': address,
      if (landmark != null) 'landmark': landmark,
      'stb_number': stbNumber,
      if (package != null) 'package': package,
      'monthly_charge': monthlyCharge,
      if (installationDate != null)
        'installation_date': installationDate!.toIso8601String(),
      'status': status.name,
      if (operatorId != null) 'operator_id': operatorId,
    };
  }

  /// Create a copy with updated fields
  Customer copyWith({
    int? id,
    String? name,
    String? phone,
    String? altPhone,
    String? email,
    String? address,
    String? landmark,
    String? stbNumber,
    String? package,
    double? monthlyCharge,
    DateTime? installationDate,
    CustomerStatus? status,
    int? operatorId,
    String? operatorName,
    bool? synced,
    DateTime? createdAt,
    DateTime? updatedAt,
    double? outstandingAmount,
    DateTime? lastPaymentDate,
    int? monthsOverdue,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      altPhone: altPhone ?? this.altPhone,
      email: email ?? this.email,
      address: address ?? this.address,
      landmark: landmark ?? this.landmark,
      stbNumber: stbNumber ?? this.stbNumber,
      package: package ?? this.package,
      monthlyCharge: monthlyCharge ?? this.monthlyCharge,
      installationDate: installationDate ?? this.installationDate,
      status: status ?? this.status,
      operatorId: operatorId ?? this.operatorId,
      operatorName: operatorName ?? this.operatorName,
      synced: synced ?? this.synced,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      outstandingAmount: outstandingAmount ?? this.outstandingAmount,
      lastPaymentDate: lastPaymentDate ?? this.lastPaymentDate,
      monthsOverdue: monthsOverdue ?? this.monthsOverdue,
    );
  }

  /// Get display status color
  bool get isActive => status == CustomerStatus.active;

  /// Check if customer has outstanding dues
  bool get hasOutstandingDues => (outstandingAmount ?? 0) > 0;

  /// Check if customer is overdue (more than 1 month)
  bool get isOverdue => (monthsOverdue ?? 0) > 0;

  /// Get initials for avatar
  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  /// Get full address with landmark
  String get fullAddress {
    if (landmark != null && landmark!.isNotEmpty) {
      return '$address, $landmark';
    }
    return address;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Customer && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Customer(id: $id, name: $name, stb: $stbNumber)';
}

/// Filter options for customer list
class CustomerFilter {
  final String? searchQuery;
  final CustomerStatus? status;
  final bool? hasOutstanding;
  final int? operatorId;
  final CustomerSortField sortField;
  final bool sortAscending;

  const CustomerFilter({
    this.searchQuery,
    this.status,
    this.hasOutstanding,
    this.operatorId,
    this.sortField = CustomerSortField.name,
    this.sortAscending = true,
  });

  CustomerFilter copyWith({
    String? searchQuery,
    CustomerStatus? status,
    bool? hasOutstanding,
    int? operatorId,
    CustomerSortField? sortField,
    bool? sortAscending,
  }) {
    return CustomerFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      status: status ?? this.status,
      hasOutstanding: hasOutstanding ?? this.hasOutstanding,
      operatorId: operatorId ?? this.operatorId,
      sortField: sortField ?? this.sortField,
      sortAscending: sortAscending ?? this.sortAscending,
    );
  }

  /// Clear all filters
  CustomerFilter clear() => const CustomerFilter();

  /// Check if any filter is active
  bool get hasActiveFilters =>
      searchQuery != null ||
      status != null ||
      hasOutstanding != null ||
      operatorId != null;
}

/// Sort fields for customer list
enum CustomerSortField {
  name,
  stbNumber,
  outstandingAmount,
  installationDate,
  monthlyCharge;

  String get displayName => switch (this) {
    CustomerSortField.name => 'Name',
    CustomerSortField.stbNumber => 'STB Number',
    CustomerSortField.outstandingAmount => 'Outstanding Amount',
    CustomerSortField.installationDate => 'Join Date',
    CustomerSortField.monthlyCharge => 'Monthly Charge',
  };
}
