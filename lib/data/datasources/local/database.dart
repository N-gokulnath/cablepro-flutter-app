/// Main database configuration for CablePro
library;

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(tables: [Users, Customers, Payments, SyncQueue, AppSettings])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  // Constructor for testing
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Handle future migrations here
      },
      beforeOpen: (details) async {
        // Enable foreign keys
        await customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }

  // ==================== User Operations ====================

  /// Get all users
  Future<List<User>> getAllUsers() => select(users).get();

  /// Get user by ID
  Future<User?> getUserById(int id) {
    return (select(users)..where((u) => u.id.equals(id))).getSingleOrNull();
  }

  /// Get user by username
  Future<User?> getUserByUsername(String username) {
    return (select(users)..where((u) => u.username.equals(username)))
        .getSingleOrNull();
  }

  /// Insert user
  Future<int> insertUser(UsersCompanion user) {
    return into(users).insert(user);
  }

  /// Get user by Firebase UID
  Future<User?> getUserByFirebaseUid(String uid) {
    return (select(users)..where((u) => u.firebaseUid.equals(uid)))
        .getSingleOrNull();
  }

  /// Get user by Email
  Future<User?> getUserByEmail(String email) {
    return (select(users)..where((u) => u.email.equals(email)))
        .getSingleOrNull();
  }

  /// Update user
  Future<bool> updateUser(User user) {
    return update(users).replace(user);
  }

  /// Delete user
  Future<int> deleteUser(int id) {
    return (delete(users)..where((u) => u.id.equals(id))).go();
  }

  // ==================== Customer Operations ====================

  /// Get all customers with optional filters
  Future<List<Customer>> getCustomers({
    String? searchQuery,
    String? status,
    int? operatorId,
    int limit = 20,
    int offset = 0,
  }) {
    final query = select(customers)..limit(limit, offset: offset);
    
    if (status != null) {
      query.where((c) => c.status.equals(status));
    }
    if (operatorId != null) {
      query.where((c) => c.operatorId.equals(operatorId));
    }
    if (searchQuery != null && searchQuery.isNotEmpty) {
      query.where((c) => 
        c.name.contains(searchQuery) | 
        c.stbNumber.contains(searchQuery) |
        c.phone.contains(searchQuery)
      );
    }
    
    return query.get();
  }

  /// Get customer by ID
  Future<Customer?> getCustomerById(int id) {
    return (select(customers)..where((c) => c.id.equals(id))).getSingleOrNull();
  }

  /// Get customer by STB number
  Future<Customer?> getCustomerByStb(String stb) {
    return (select(customers)..where((c) => c.stbNumber.equals(stb)))
        .getSingleOrNull();
  }

  /// Insert customer
  Future<int> insertCustomer(CustomersCompanion customer) {
    return into(customers).insert(customer);
  }

  /// Update customer
  Future<bool> updateCustomer(Customer customer) {
    return update(customers).replace(customer);
  }

  /// Delete customer
  Future<int> deleteCustomer(int id) {
    return (delete(customers)..where((c) => c.id.equals(id))).go();
  }

  /// Get customer count
  Future<int> getCustomerCount({String? status, int? operatorId}) async {
    final query = selectOnly(customers)..addColumns([customers.id.count()]);
    
    if (status != null) {
      query.where(customers.status.equals(status));
    }
    if (operatorId != null) {
      query.where(customers.operatorId.equals(operatorId));
    }
    
    final result = await query.getSingle();
    return result.read(customers.id.count()) ?? 0;
  }

  /// Get unsynced customers
  Future<List<Customer>> getUnsyncedCustomers() {
    return (select(customers)..where((c) => c.synced.equals(false))).get();
  }

  /// Mark customer as synced
  Future<void> markCustomerSynced(int id) {
    return (update(customers)..where((c) => c.id.equals(id))).write(
      const CustomersCompanion(synced: Value(true)),
    );
  }

  // ==================== Payment Operations ====================

  /// Get payments with optional filters
  Future<List<Payment>> getPayments({
    int? customerId,
    DateTime? startDate,
    DateTime? endDate,
    String? paymentMethod,
    int limit = 20,
    int offset = 0,
  }) {
    final query = select(payments)
      ..orderBy([(p) => OrderingTerm.desc(p.paymentDate)])
      ..limit(limit, offset: offset);
    
    if (customerId != null) {
      query.where((p) => p.customerId.equals(customerId));
    }
    if (startDate != null) {
      query.where((p) => p.paymentDate.isBiggerOrEqualValue(startDate));
    }
    if (endDate != null) {
      query.where((p) => p.paymentDate.isSmallerOrEqualValue(endDate));
    }
    if (paymentMethod != null) {
      query.where((p) => p.paymentMethod.equals(paymentMethod));
    }
    
    return query.get();
  }

  /// Get payment by ID
  Future<Payment?> getPaymentById(int id) {
    return (select(payments)..where((p) => p.id.equals(id))).getSingleOrNull();
  }

  /// Insert payment
  Future<int> insertPayment(PaymentsCompanion payment) {
    return into(payments).insert(payment);
  }

  /// Update payment
  Future<bool> updatePayment(Payment payment) {
    return update(payments).replace(payment);
  }

  /// Delete payment
  Future<int> deletePayment(int id) {
    return (delete(payments)..where((p) => p.id.equals(id))).go();
  }

  /// Get total collection for date range
  Future<double> getTotalCollection({
    DateTime? startDate,
    DateTime? endDate,
    int? operatorId,
  }) async {
    final query = selectOnly(payments)..addColumns([payments.amount.sum()]);
    
    if (startDate != null) {
      query.where(payments.paymentDate.isBiggerOrEqualValue(startDate));
    }
    if (endDate != null) {
      query.where(payments.paymentDate.isSmallerOrEqualValue(endDate));
    }
    
    final result = await query.getSingle();
    return result.read(payments.amount.sum()) ?? 0.0;
  }

  /// Get unsynced payments
  Future<List<Payment>> getUnsyncedPayments() {
    return (select(payments)..where((p) => p.synced.equals(false))).get();
  }

  /// Mark payment as synced
  Future<void> markPaymentSynced(int id) {
    return (update(payments)..where((p) => p.id.equals(id))).write(
      const PaymentsCompanion(synced: Value(true)),
    );
  }

  // ==================== Sync Queue Operations ====================

  /// Add to sync queue
  Future<int> addToSyncQueue(SyncQueueCompanion item) {
    return into(syncQueue).insert(item);
  }

  /// Get pending sync items
  Future<List<SyncQueueData>> getPendingSyncItems({int limit = 50}) {
    return (select(syncQueue)
      ..where((s) => s.attempts.isSmallerThanValue(3))
      ..orderBy([(s) => OrderingTerm.asc(s.createdAt)])
      ..limit(limit))
      .get();
  }

  /// Increment sync attempt
  Future<void> incrementSyncAttempt(int id) {
    return customStatement(
      'UPDATE sync_queue SET attempts = attempts + 1 WHERE id = ?',
      [id],
    );
  }

  /// Remove from sync queue
  Future<int> removeSyncItem(int id) {
    return (delete(syncQueue)..where((s) => s.id.equals(id))).go();
  }

  /// Get sync queue count
  Future<int> getSyncQueueCount() async {
    final query = selectOnly(syncQueue)..addColumns([syncQueue.id.count()]);
    final result = await query.getSingle();
    return result.read(syncQueue.id.count()) ?? 0;
  }

  // ==================== App Settings ====================

  /// Get setting value
  Future<String?> getSetting(String key) async {
    final result = await (select(appSettings)
      ..where((s) => s.key.equals(key)))
      .getSingleOrNull();
    return result?.value;
  }

  /// Set setting value
  Future<void> setSetting(String key, String value) {
    return into(appSettings).insertOnConflictUpdate(
      AppSettingsCompanion(
        key: Value(key),
        value: Value(value),
      ),
    );
  }

  /// Delete setting
  Future<int> deleteSetting(String key) {
    return (delete(appSettings)..where((s) => s.key.equals(key))).go();
  }
}

/// Open database connection
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'cablepro.db'));
    return NativeDatabase.createInBackground(file);
  });
}
