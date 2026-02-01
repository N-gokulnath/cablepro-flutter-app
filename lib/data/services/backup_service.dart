/// Backup service for Google Drive backups
library;

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import 'google_drive_service.dart';
import 'firebase_auth_service.dart'; // for googleSignInProvider

/// Backup frequency options
enum BackupFrequency {
  daily,
  weekly,
  monthly,
  disabled,
}

/// Google Drive Service Provider
final googleDriveServiceProvider = Provider<GoogleDriveService>((ref) {
  final googleSignIn = ref.watch(googleSignInProvider);
  return GoogleDriveService(googleSignIn);
});

/// Backup service provider
final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(
    ref.watch(googleDriveServiceProvider),
  );
});

/// Backup settings provider
final backupSettingsProvider = FutureProvider<BackupSettings>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  return BackupSettings(
    frequency: BackupFrequency.values[prefs.getInt('backup_frequency') ?? 0],
    lastBackup: prefs.getString('last_backup_time') != null
        ? DateTime.parse(prefs.getString('last_backup_time')!)
        : null,
    autoBackupEnabled: prefs.getBool('auto_backup_enabled') ?? true,
  );
});

/// Backup settings model
class BackupSettings {
  final BackupFrequency frequency;
  final DateTime? lastBackup;
  final bool autoBackupEnabled;

  BackupSettings({
    required this.frequency,
    this.lastBackup,
    required this.autoBackupEnabled,
  });
}

/// Backup service for managing data backups to Google Drive
class BackupService {
  final GoogleDriveService _driveService;

  BackupService(this._driveService);

  static const String _prefFrequency = 'backup_frequency';
  static const String _prefLastBackup = 'last_backup_time';
  static const String _prefAutoBackup = 'auto_backup_enabled';

  /// Create backup (upload SQLite DB)
  Future<BackupResult> createBackup() async {
    try {
      // Get database file
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'cablepro.db'));

      if (!file.existsSync()) {
        return BackupResult(success: false, message: 'Database file not found');
      }

      // Upload to Drive
      final fileId = await _driveService.uploadBackup(file);
      
      if (fileId != null) {
        // Update last backup time
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_prefLastBackup, DateTime.now().toIso8601String());

        return BackupResult(
          success: true,
          message: 'Backup completed successfully',
          fileId: fileId,
        );
      } else {
        return BackupResult(
          success: false,
          message: 'Failed to upload backup',
        );
      }
    } catch (e) {
      return BackupResult(
        success: false,
        message: 'Backup failed: ${e.toString()}',
      );
    }
  }

  /// Restore from backup
  Future<RestoreResult> restoreBackup() async {
    try {
      final dbFolder = await getApplicationDocumentsDirectory();
      final targetFile = File(p.join(dbFolder.path, 'cablepro.db'));

      final success = await _driveService.restoreBackup(targetFile);

      if (success) {
        return RestoreResult(
          success: true,
          message: 'Restore completed successfully. Please restart the app.',
        );
      } else {
        return RestoreResult(
          success: false,
          message: 'Failed to restore backup or no backup found.',
        );
      }
    } catch (e) {
      return RestoreResult(
        success: false,
        message: 'Restore failed: ${e.toString()}',
      );
    }
  }

  /// Check last backup status
  Future<DateTime?> checkLastBackup() async {
    return await _driveService.getLastBackupTime();
  }
}

/// Backup result model
class BackupResult {
  final bool success;
  final String message;
  final String? fileId;

  BackupResult({
    required this.success,
    required this.message,
    this.fileId,
  });
}

/// Restore result model
class RestoreResult {
  final bool success;
  final String message;

  RestoreResult({
    required this.success,
    required this.message,
  });
}
