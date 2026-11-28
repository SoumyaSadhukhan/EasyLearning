import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../../core/config/app_config.dart';

class StorageException implements Exception {
  final String message;
  final dynamic cause;

  StorageException(this.message, [this.cause]);

  @override
  String toString() => 'StorageException: $message ${cause != null ? "($cause)" : ""}';
}

/// Robust JSON Storage Service with atomic safe-writes, backup recovery,
/// and schema migration support.
class JsonStorageService {
  final Directory baseDirectory;

  JsonStorageService({required this.baseDirectory});

  /// Resolves the absolute path for a given file name.
  File _getFile(String fileName) => File('${baseDirectory.path}/$fileName');
  File _getTempFile(String fileName) => File('${baseDirectory.path}/$fileName.tmp');
  File _getBackupFile(String fileName) => File('${baseDirectory.path}/$fileName.bak');

  /// Checks if a file exists in the storage directory.
  Future<bool> fileExists(String fileName) async {
    return _getFile(fileName).exists();
  }

  /// Synchronously checks if a file exists.
  bool fileExistsSync(String fileName) {
    return _getFile(fileName).existsSync();
  }

  /// Reads and parses a JSON file with automatic fallback to backup upon corruption.
  Future<Map<String, dynamic>> readJson(String fileName) async {
    final file = _getFile(fileName);
    final backupFile = _getBackupFile(fileName);

    if (!await file.exists()) {
      if (await backupFile.exists()) {
        debugPrint('[Storage] File $fileName missing. Restoring from backup.');
        return _readAndParse(backupFile);
      }
      throw StorageException('File $fileName does not exist and no backup found.');
    }

    try {
      return await _readAndParse(file);
    } catch (e) {
      debugPrint('[Storage] Corrupted JSON in $fileName: $e');
      if (await backupFile.exists()) {
        debugPrint('[Storage] Recovering $fileName from backup file.');
        try {
          final backupData = await _readAndParse(backupFile);
          // Restore primary file from valid backup
          await writeJson(fileName, backupData, createBackup: false);
          return backupData;
        } catch (backupErr) {
          throw StorageException('Both primary and backup files for $fileName are corrupted.', backupErr);
        }
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _readAndParse(File file) async {
    final content = await file.readAsString();
    if (content.trim().isEmpty) {
      throw StorageException('Empty file content in ${file.path}');
    }
    final dynamic decoded = jsonDecode(content);
    if (decoded is! Map<String, dynamic>) {
      throw StorageException('JSON content in ${file.path} is not a valid Map.');
    }
    return decoded;
  }

  /// Writes JSON data atomically using a temporary file and atomic rename.
  /// Optionally creates a `.bak` backup copy prior to overwriting.
  Future<void> writeJson(
    String fileName,
    Map<String, dynamic> data, {
    bool createBackup = true,
  }) async {
    final file = _getFile(fileName);
    final tempFile = _getTempFile(fileName);
    final backupFile = _getBackupFile(fileName);

    // Validate that data can be serialized to JSON
    late String jsonString;
    try {
      jsonString = const JsonEncoder.withIndent('  ').convert(data);
    } catch (e) {
      throw StorageException('Failed to serialize data for $fileName to JSON.', e);
    }

    // Step 1: Write to temporary file
    try {
      await tempFile.writeAsString(jsonString, flush: true);
    } catch (e) {
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
      throw StorageException('Failed writing temporary file for $fileName.', e);
    }

    // Step 2: Backup existing file if requested and present
    if (createBackup && await file.exists()) {
      try {
        await file.copy(backupFile.path);
      } catch (e) {
        debugPrint('[Storage] Warning: Failed to create backup for $fileName: $e');
      }
    }

    // Step 3: Atomic rename temp file to target file
    try {
      // On Windows and POSIX, rename() overwrites destination if it exists or handles atomically
      if (Platform.isWindows && await file.exists()) {
        // Windows File.rename may fail if target exists, delete target right before rename
        await file.delete();
      }
      await tempFile.rename(file.path);
    } catch (e) {
      // If rename fails, try copy & delete fallback
      try {
        await tempFile.copy(file.path);
        await tempFile.delete();
      } catch (fallbackErr) {
        throw StorageException('Failed atomic replace for $fileName.', fallbackErr);
      }
    }
  }

  /// Atomically updates a JSON file using a transform callback.
  Future<Map<String, dynamic>> updateJson(
    String fileName,
    Map<String, dynamic> Function(Map<String, dynamic> currentData) updater,
  ) async {
    final current = await readJson(fileName);
    final updated = updater(Map<String, dynamic>.from(current));
    await writeJson(fileName, updated);
    return updated;
  }

  /// Deletes a file and its temporary/backup copies.
  Future<void> deleteJson(String fileName) async {
    final file = _getFile(fileName);
    final tempFile = _getTempFile(fileName);
    final backupFile = _getBackupFile(fileName);

    if (await file.exists()) await file.delete();
    if (await tempFile.exists()) await tempFile.delete();
    if (await backupFile.exists()) await backupFile.delete();
  }

  /// Exports all managed JSON files into a consolidated Map.
  Future<Map<String, dynamic>> exportAllData() async {
    final export = <String, dynamic>{
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'app_version': AppConfig.appVersion,
      'schema_version': AppConfig.currentSchemaVersion,
      'files': <String, dynamic>{},
    };

    final filesMap = export['files'] as Map<String, dynamic>;
    for (final fileName in AppConfig.allJsonFiles) {
      if (await fileExists(fileName)) {
        try {
          filesMap[fileName] = await readJson(fileName);
        } catch (e) {
          debugPrint('[Storage] Export warning: could not read $fileName: $e');
        }
      }
    }

    return export;
  }

  /// Imports and safely restores JSON files from a consolidated Map.
  Future<bool> importAllData(Map<String, dynamic> importData) async {
    if (!importData.containsKey('files')) {
      throw StorageException('Invalid import payload: missing files object.');
    }

    final files = importData['files'] as Map<String, dynamic>;
    for (final entry in files.entries) {
      final fileName = entry.key;
      final fileData = entry.value;
      if (fileData is Map<String, dynamic>) {
        await writeJson(fileName, fileData, createBackup: true);
      }
    }
    return true;
  }
}
