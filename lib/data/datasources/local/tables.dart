/// Database table definitions for Drift
library;

import 'package:drift/drift.dart';

/// Users table
class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get firebaseUid => text().nullable().unique()();
  TextColumn get username => text().withLength(min: 4, max: 50).unique()();
  TextColumn get email => text().nullable()();
  TextColumn get passwordHash => text().nullable()();
  TextColumn get role => text().withDefault(const Constant('operator'))();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get phone => text().nullable()();
  TextColumn get photoUrl => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get lastLoginAt => dateTime().nullable()();
}

/// Customers table
class Customers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get phone => text().withLength(min: 10, max: 15)();
  TextColumn get altPhone => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get address => text()();
  TextColumn get landmark => text().nullable()();
  TextColumn get stbNumber => text().unique()();
  TextColumn get package => text().nullable()();
  RealColumn get monthlyCharge => real()();
  DateTimeColumn get installationDate => dateTime().nullable()();
  TextColumn get status => text().withDefault(const Constant('active'))();
  IntColumn get operatorId => integer().nullable().references(Users, #id)();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Payments table
class Payments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get customerId => integer().references(Customers, #id)();
  DateTimeColumn get paymentDate => dateTime()();
  RealColumn get amount => real()();
  TextColumn get paymentMethod => text().withDefault(const Constant('cash'))();
  TextColumn get billingPeriod => text()(); // Format: YYYY-MM
  TextColumn get referenceId => text().nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Sync queue table for offline operations
class SyncQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType => text()(); // customer, payment, user
  IntColumn get entityId => integer()();
  TextColumn get action => text()(); // create, update, delete
  TextColumn get payload => text()(); // JSON payload
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  String get tableName => 'sync_queue';
}

/// App settings table (key-value store)
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};

  @override
  String get tableName => 'app_settings';
}
