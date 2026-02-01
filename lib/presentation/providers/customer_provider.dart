/// Customer state management with Local Database integration
library;

import 'package:drift/drift.dart' as drift;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/customer_model.dart' as app; // Domain model
import '../../data/datasources/local/database.dart'; // Drift DB
import '../../data/providers/database_provider.dart';
import '../../core/constants/app_constants.dart';

/// Customer filter state
class CustomerFilterState {
  final String searchQuery;
  final CustomerStatus? statusFilter;
  final app.CustomerSortField sortField;
  final bool sortAscending;

  const CustomerFilterState({
    this.searchQuery = '',
    this.statusFilter,
    this.sortField = app.CustomerSortField.name,
    this.sortAscending = true,
  });

  CustomerFilterState copyWith({
    String? searchQuery,
    CustomerStatus? statusFilter,
    app.CustomerSortField? sortField,
    bool? sortAscending,
    bool clearStatusFilter = false,
  }) {
    return CustomerFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      sortField: sortField ?? this.sortField,
      sortAscending: sortAscending ?? this.sortAscending,
    );
  }
}

/// Customer list state
class CustomerListState {
  final List<app.Customer> customers;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;
  final bool hasMore;
  final CustomerFilterState filter;

  const CustomerListState({
    this.customers = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.hasMore = true,
    this.filter = const CustomerFilterState(),
  });

  CustomerListState copyWith({
    List<app.Customer>? customers,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    bool? hasMore,
    CustomerFilterState? filter,
  }) {
    return CustomerListState(
      customers: customers ?? this.customers,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
      hasMore: hasMore ?? this.hasMore,
      filter: filter ?? this.filter,
    );
  }

  /// Get filtered and sorted customers
  List<app.Customer> get filteredCustomers {
    var result = customers.toList();

    // Apply search filter (Client side for instant feedback, though DB does it too)
    if (filter.searchQuery.isNotEmpty) {
      final query = filter.searchQuery.toLowerCase();
      result = result.where((c) =>
        c.name.toLowerCase().contains(query) ||
        c.stbNumber.toLowerCase().contains(query) ||
        c.phone.contains(filter.searchQuery) ||
        (c.address.toLowerCase().contains(query))
      ).toList();
    }

    // Apply status filter
    if (filter.statusFilter != null) {
      result = result.where((c) => c.status == filter.statusFilter).toList();
    }

    // Apply sorting
    result.sort((a, b) {
      int comparison;
      switch (filter.sortField) {
        case app.CustomerSortField.name:
          comparison = a.name.compareTo(b.name);
          break;
        case app.CustomerSortField.stbNumber:
          comparison = a.stbNumber.compareTo(b.stbNumber);
          break;
        case app.CustomerSortField.monthlyCharge:
          comparison = a.monthlyCharge.compareTo(b.monthlyCharge);
          break;
        case app.CustomerSortField.installationDate:
          comparison = (a.installationDate ?? DateTime(1900)).compareTo(b.installationDate ?? DateTime(1900));
          break;
        case app.CustomerSortField.outstandingAmount:
          comparison = (a.outstandingAmount ?? 0).compareTo(b.outstandingAmount ?? 0);
          break;
      }
      return filter.sortAscending ? comparison : -comparison;
    });

    return result;
  }
}

/// Customer list notifier
class CustomerListNotifier extends StateNotifier<CustomerListState> {
  final AppDatabase _db;

  CustomerListNotifier(this._db) : super(const CustomerListState()) {
    loadCustomers();
  }

  /// Load customers from Local DB
  Future<void> loadCustomers() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Use DB filter if applicable, or fetch all and filter client side
      // Currently fetching all (paginated) for simplicity or specific filter
      // Mapping CustomerStatus enum to string for DB query if needed
      
      final dbCustomers = await _db.getCustomers(
        status: state.filter.statusFilter?.name,
        searchQuery: state.filter.searchQuery.isNotEmpty ? state.filter.searchQuery : null,
        limit: 100, // Fetch more for local
      );

      final customers = dbCustomers.map((c) => _mapDbCustomerToApp(c)).toList();

      state = state.copyWith(
        customers: customers,
        isLoading: false,
        hasMore: customers.length >= 100,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load customers: ${e.toString()}',
      );
    }
  }

  app.Customer _mapDbCustomerToApp(dynamic c) {
    return app.Customer(
      id: c.id,
      name: c.name,
      phone: c.phone,
      altPhone: c.altPhone,
      email: c.email,
      address: c.address,
      landmark: c.landmark,
      stbNumber: c.stbNumber,
      package: c.package,
      monthlyCharge: c.monthlyCharge,
      installationDate: c.installationDate,
      status: CustomerStatus.values.firstWhere(
        (s) => s.name == c.status,
        orElse: () => CustomerStatus.active,
      ),
      operatorId: c.operatorId,
      synced: c.synced,
      createdAt: c.createdAt,
      updatedAt: c.updatedAt,
      // TODO: outstandingAmount, lastPaymentDate, monthsOverdue need calculation
    );
  }

  /// Refresh customers
  Future<void> refresh() async {
    await loadCustomers();
  }

  /// Update search query
  void setSearchQuery(String query) {
    state = state.copyWith(
      filter: state.filter.copyWith(searchQuery: query),
    );
    // Debounce or immediate reload? Local DB is fast.
    loadCustomers();
  }

  /// Update status filter
  void setStatusFilter(CustomerStatus? status) {
    state = state.copyWith(
      filter: state.filter.copyWith(
        statusFilter: status,
        clearStatusFilter: status == null,
      ),
    );
    loadCustomers();
  }

  /// Update sort field
  void setSortField(app.CustomerSortField field) {
    final newAscending = state.filter.sortField == field 
        ? !state.filter.sortAscending 
        : true;
    state = state.copyWith(
      filter: state.filter.copyWith(
        sortField: field,
        sortAscending: newAscending,
      ),
    );
    // Sorting happens in getter
  }

  /// Add new customer
  Future<bool> addCustomer(app.Customer customer) async {
    try {
      final companion = CustomersCompanion(
        name: drift.Value(customer.name),
        phone: drift.Value(customer.phone),
        altPhone: drift.Value(customer.altPhone),
        email: drift.Value(customer.email),
        address: drift.Value(customer.address),
        landmark: drift.Value(customer.landmark),
        stbNumber: drift.Value(customer.stbNumber),
        package: drift.Value(customer.package),
        monthlyCharge: drift.Value(customer.monthlyCharge),
        installationDate: drift.Value(customer.installationDate),
        status: drift.Value(customer.status.name),
        operatorId: drift.Value(customer.operatorId),
        synced: const drift.Value(false),
        createdAt: drift.Value(DateTime.now()),
        updatedAt: drift.Value(DateTime.now()),
      );

      await _db.insertCustomer(companion);
      await loadCustomers();
      return true;
    } catch (e) {
      state = state.copyWith(error: 'Failed to add customer: ${e.toString()}');
      return false;
    }
  }

  /// Update customer
  Future<bool> updateCustomer(int id, app.Customer customer) async {
    try {
      // Create Drift Customer object for update (requires all fields or use companion/custom update)
      // AppDatabase.updateCustomer expects Customer (Drift class)
      // We need to fetch existing to update or construct full object
      
      final existing = await _db.getCustomerById(id);
      if (existing == null) throw Exception('Customer not found');

      // Create updated object using copyWith (Drift generated class has copyWith)
      // Since we don't handle Drift class directly here easily without importing it,
      // we assume 'existing' is the Drift class instance.
      
      // Since we are using dynamic mapping in _mapDbCustomerToApp, it's safer to use replace with full object
      // But we can't instantiate Drift Customer easily without correct constructor.
      // Better to add updateCustomerFromCompanion in AppDatabase or use custom update query.
      // But standard update expects DataClass.
      
      // Let's use the existing object's copyWith if accessible, or rebuild it.
      // Since I can't see the generated code, I'll assume standard Drift generation.
      
      // Workaround: We have updateCustomer in db taking 'Customer'.
      // We will create the Drift User manually? No, let's use a companion-like approach if possible.
      // Wait, 'updateCustomer' in 'database.dart' takes 'Customer' (Drift).
      
      // Let's rely on 'existing.copyWith'.
      final updated = existing.copyWith(
        name: customer.name,
        phone: customer.phone,
        altPhone: drift.Value(customer.altPhone),
        email: drift.Value(customer.email),
        address: customer.address,
        landmark: drift.Value(customer.landmark),
        stbNumber: customer.stbNumber,
        package: drift.Value(customer.package),
        monthlyCharge: customer.monthlyCharge,
        installationDate: drift.Value(customer.installationDate),
        status: customer.status.name,
        updatedAt: DateTime.now(),
        synced: false,
      );

      await _db.updateCustomer(updated);
      await loadCustomers();
      return true;
    } catch (e) {
      state = state.copyWith(error: 'Failed to update customer: ${e.toString()}');
      return false;
    }
  }

  /// Delete customer
  Future<bool> deleteCustomer(int id) async {
    try {
      await _db.deleteCustomer(id);
      state = state.copyWith(
        customers: state.customers.where((c) => c.id != id).toList(),
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: 'Failed to delete customer: ${e.toString()}');
      return false;
    }
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Customer list provider
final customerListProvider = StateNotifierProvider<CustomerListNotifier, CustomerListState>((ref) {
  final db = ref.watch(databaseProvider);
  return CustomerListNotifier(db);
});

/// Selected customer provider
final selectedCustomerProvider = StateProvider<app.Customer?>((ref) => null);

/// Customer count providers
final totalCustomerCountProvider = FutureProvider<int>((ref) async {
  final db = ref.watch(databaseProvider);
  return db.getCustomerCount();
});

final activeCustomerCountProvider = FutureProvider<int>((ref) async {
  final db = ref.watch(databaseProvider);
  return db.getCustomerCount(status: 'active');
});
