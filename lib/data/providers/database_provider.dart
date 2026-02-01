/// Database provider
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../datasources/local/database.dart';

/// AppDatabase instance provider
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});
