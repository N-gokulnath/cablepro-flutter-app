/// Payment state management with Local Database integration
library;

import 'package:drift/drift.dart' as drift;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/payment_model.dart' as app; // Domain model
import '../../data/datasources/local/database.dart'; // Drift DB
import '../../data/providers/database_provider.dart';
import '../../core/constants/app_constants.dart';

/// Payment filter state
class PaymentFilterState {
  final DateTime? startDate;
  final DateTime? endDate;
  final int? customerId;
  final PaymentMethod? paymentMethod;

  const PaymentFilterState({
    this.startDate,
    this.endDate,
    this.customerId,
    this.paymentMethod,
  });

  PaymentFilterState copyWith({
    DateTime? startDate,
    DateTime? endDate,
    int? customerId,
    PaymentMethod? paymentMethod,
    bool clearDateRange = false,
  }) {
    return PaymentFilterState(
      startDate: clearDateRange ? null : (startDate ?? this.startDate),
      endDate: clearDateRange ? null : (endDate ?? this.endDate),
      customerId: customerId ?? this.customerId,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }
}

/// Payment list state
class PaymentListState {
  final List<app.Payment> payments;
  final bool isLoading;
  final String? error;
  final double totalAmount;
  final PaymentFilterState filter;

  const PaymentListState({
    this.payments = const [],
    this.isLoading = false,
    this.error,
    this.totalAmount = 0,
    this.filter = const PaymentFilterState(),
  });

  PaymentListState copyWith({
    List<app.Payment>? payments,
    bool? isLoading,
    String? error,
    double? totalAmount,
    PaymentFilterState? filter,
  }) {
    return PaymentListState(
      payments: payments ?? this.payments,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      totalAmount: totalAmount ?? this.totalAmount,
      filter: filter ?? this.filter,
    );
  }
}

/// Payment list notifier
class PaymentListNotifier extends StateNotifier<PaymentListState> {
  final AppDatabase _db;

  PaymentListNotifier(this._db) : super(const PaymentListState()) {
    loadPayments();
  }

  /// Load payments from Local DB
  Future<void> loadPayments() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final dbPayments = await _db.getPayments(
        customerId: state.filter.customerId,
        startDate: state.filter.startDate,
        endDate: state.filter.endDate,
        paymentMethod: state.filter.paymentMethod?.name,
        limit: 100,
      );

      final payments = dbPayments.map((p) => _mapDbPaymentToApp(p)).toList();

      // Calculate total amount
      final total = await _db.getTotalCollection(
        startDate: state.filter.startDate,
        endDate: state.filter.endDate,
      );

      state = state.copyWith(
        payments: payments,
        totalAmount: total,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load payments: ${e.toString()}',
      );
    }
  }

  app.Payment _mapDbPaymentToApp(dynamic p) {
    return app.Payment(
      id: p.id,
      customerId: p.customerId,
      paymentDate: p.paymentDate,
      amount: p.amount,
      paymentMethod: PaymentMethod.values.firstWhere(
        (m) => m.name == p.paymentMethod,
        orElse: () => PaymentMethod.cash,
      ),
      billingPeriod: p.billingPeriod,
      referenceId: p.referenceId,
      notes: p.notes,
      synced: p.synced,
      createdAt: p.createdAt,
      updatedAt: p.updatedAt,
    );
  }

  /// Refresh payments
  Future<void> refresh() async {
    await loadPayments();
  }

  /// Set date range filter
  void setDateRange(DateTime? start, DateTime? end) {
    state = state.copyWith(
      filter: state.filter.copyWith(
        startDate: start,
        endDate: end,
        clearDateRange: start == null && end == null,
      ),
    );
    loadPayments();
  }

  /// Set customer filter
  void setCustomerFilter(int? customerId) {
    state = state.copyWith(
      filter: state.filter.copyWith(customerId: customerId),
    );
    loadPayments();
  }

  /// Set payment method filter
  void setPaymentMethodFilter(PaymentMethod? method) {
    state = state.copyWith(
      filter: state.filter.copyWith(paymentMethod: method),
    );
    loadPayments();
  }

  /// Add new payment
  Future<bool> addPayment(app.Payment payment) async {
    try {
      final companion = PaymentsCompanion(
        customerId: drift.Value(payment.customerId),
        paymentDate: drift.Value(payment.paymentDate),
        amount: drift.Value(payment.amount),
        paymentMethod: drift.Value(payment.paymentMethod.name),
        billingPeriod: drift.Value(payment.billingPeriod),
        referenceId: drift.Value(payment.referenceId),
        notes: drift.Value(payment.notes),
        synced: const drift.Value(false),
        createdAt: drift.Value(DateTime.now()),
        updatedAt: drift.Value(DateTime.now()),
      );

      await _db.insertPayment(companion);
      await loadPayments();
      return true;
    } catch (e) {
      state = state.copyWith(error: 'Failed to add payment: ${e.toString()}');
      return false;
    }
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Payment list provider
final paymentListProvider = StateNotifierProvider<PaymentListNotifier, PaymentListState>((ref) {
  final db = ref.watch(databaseProvider);
  return PaymentListNotifier(db);
});
