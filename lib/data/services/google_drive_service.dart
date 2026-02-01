/// Service to handle Google Drive backups
library;

import 'dart:io';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

class GoogleDriveService {
  final GoogleSignIn _googleSignIn;
  
  GoogleDriveService(this._googleSignIn);

  /// Get authenticated Drive API client
  Future<drive.DriveApi?> _getDriveApi() async {
    try {
      final httpClient = await _googleSignIn.authenticatedClient();
      if (httpClient == null) return null;
      return drive.DriveApi(httpClient);
    } catch (e) {
      print('Error getting Drive API: $e');
      return null;
    }
  }

  /// Upload file to Google Drive (App Data Folder)
  Future<String?> uploadBackup(File file) async {
    try {
      final api = await _getDriveApi();
      if (api == null) return null;

      // Check if backup already exists
      final fileList = await api.files.list(
        q: "name = 'cablepro_backup.sqlite' and 'appDataFolder' in parents and trashed = false",
        spaces: 'appDataFolder',
      );

      final media = drive.Media(file.openRead(), file.lengthSync());
      
      if (fileList.files != null && fileList.files!.isNotEmpty) {
        // Update existing file
        final fileId = fileList.files!.first.id!;
        final driveFile = drive.File(); // Metadata updates if any
        
        await api.files.update(
          driveFile,
          fileId,
          uploadMedia: media,
        );
        return fileId;
      } else {
        // Create new file
        final driveFile = drive.File()
          ..name = 'cablepro_backup.sqlite'
          ..parents = ['appDataFolder'];
        
        final result = await api.files.create(
          driveFile,
          uploadMedia: media,
        );
        return result.id;
      }
    } catch (e) {
      print('Error uploading backup: $e');
      return null;
    }
  }

  /// Download backup from Google Drive
  Future<bool> restoreBackup(File targetFile) async {
    try {
      final api = await _getDriveApi();
      if (api == null) return false;

      final fileList = await api.files.list(
        q: "name = 'cablepro_backup.sqlite' and 'appDataFolder' in parents and trashed = false",
        spaces: 'appDataFolder',
      );

      if (fileList.files == null || fileList.files!.isEmpty) {
        return false;
      }

      final fileId = fileList.files!.first.id!;
      final media = await api.files.get(
        fileId,
        downloadOptions: drive.DownloadOptions.fullMedia,
      ) as drive.Media;

      final invalidSink = targetFile.openWrite();
      await media.stream.pipe(invalidSink);
      await invalidSink.flush();
      await invalidSink.close();
      
      return true;
    } catch (e) {
      print('Error restoring backup: $e');
      return false;
    }
  }

  /// Check if backup exists and get metadata
  Future<DateTime?> getLastBackupTime() async {
    try {
      final api = await _getDriveApi();
      if (api == null) return null;

      final fileList = await api.files.list(
        q: "name = 'cablepro_backup.sqlite' and 'appDataFolder' in parents and trashed = false",
        spaces: 'appDataFolder',
        $fields: 'files(id, modifiedTime)',
      );

      if (fileList.files != null && fileList.files!.isNotEmpty) {
        return fileList.files!.first.modifiedTime;
      }
      return null;
    } catch (e) {
      print('Error checking backup: $e');
      return null;
    }
  }
}
