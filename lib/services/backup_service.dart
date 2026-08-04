import 'dart:io';

import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class BackupService {
  BackupService._();

  static final BackupService instance =
      BackupService._();

  static const String databaseName =
      "shelf.db";

  Future<Directory> _appDirectory() async {
    return getApplicationDocumentsDirectory();
  }

  Future<File> _databaseFile() async {
    final dbPath = await getDatabasesPath();

    return File(
      p.join(
        dbPath,
        databaseName,
      ),
    );
  }

  Future<Directory> _imagesDirectory() async {
    final appDir = await _appDirectory();

    final imageDir = Directory(
      p.join(
        appDir.path,
        "product_images",
      ),
    );

    if (!await imageDir.exists()) {
      await imageDir.create(
        recursive: true,
      );
    }

    return imageDir;
  }

  Future<String?> createBackup() async {
    try {
      final savePath =
          await FilePicker.platform.saveFile(
        dialogTitle: "Save Backup",
        fileName:
            "Shelf_Backup_${DateTime.now().millisecondsSinceEpoch}.zip",
      );

      if (savePath == null) {
        return null;
      }

      final archive = Archive();

      final database = await _databaseFile();

      if (await database.exists()) {
        archive.addFile(
          ArchiveFile(
            "database/shelf.db",
            await database.length(),
            await database.readAsBytes(),
          ),
        );
      }

      final imageDirectory =
          await _imagesDirectory();

      if (await imageDirectory.exists()) {
        final files =
            imageDirectory.listSync(
          recursive: true,
        );

        for (final entity in files) {
          if (entity is File) {
            final relativePath = p.relative(
              entity.path,
              from: imageDirectory.path,
            );

            archive.addFile(
              ArchiveFile(
                "images/$relativePath",
                await entity.length(),
                await entity.readAsBytes(),
              ),
            );
          }
        }
      }

      final encoder = ZipEncoder();

      final bytes = encoder.encode(archive);

      final backupFile = File(savePath);

      await backupFile.writeAsBytes(
        bytes,
      );

      return backupFile.path;
    } catch (e) {
      debugPrint(
        "Backup Error: $e",
      );

      rethrow;
    }
  }

  Future<bool> backupExists(
    String path,
  ) async {
    return File(path).exists();
  }

  Future<int> backupSize(
    String path,
  ) async {
    final file = File(path);

    if (!await file.exists()) {
      return 0;
    }

    return file.length();
  }  Future<bool> restoreBackup() async {
    try {
      final result =
          await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['zip'],
      );

      if (result == null) {
        return false;
      }

      final path = result.files.single.path;

      if (path == null) {
        return false;
      }

      final backupFile = File(path);

      if (!await backupFile.exists()) {
        return false;
      }

      final bytes =
          await backupFile.readAsBytes();

      final archive =
          ZipDecoder().decodeBytes(bytes);

      final database =
          await _databaseFile();

      final imageDirectory =
          await _imagesDirectory();

      if (!await imageDirectory.exists()) {
        await imageDirectory.create(
          recursive: true,
        );
      }

      for (final file in archive) {
        if (!file.isFile) continue;

        if (file.name ==
            "database/shelf.db") {
          await database.writeAsBytes(
            file.content as List<int>,
          );
        } else if (file.name.startsWith(
          "images/",
        )) {
          final relative =
              file.name.replaceFirst(
            "images/",
            "",
          );

          final imageFile = File(
            p.join(
              imageDirectory.path,
              relative,
            ),
          );

          await imageFile.parent.create(
            recursive: true,
          );

          await imageFile.writeAsBytes(
            file.content as List<int>,
          );
        }
      }

      return true;
    } catch (e) {
      debugPrint(
        "Restore Error: $e",
      );

      return false;
    }
  }

  Future<void> deleteBackup(
    String path,
  ) async {
    final file = File(path);

    if (await file.exists()) {
      await file.delete();
    }
  }

  String formatBytes(int bytes) {
    if (bytes < 1024) {
      return "$bytes B";
    }

    if (bytes < 1024 * 1024) {
      return "${(bytes / 1024).toStringAsFixed(2)} KB";
    }

    if (bytes < 1024 * 1024 * 1024) {
      return "${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB";
    }

    return "${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB";
  }
}