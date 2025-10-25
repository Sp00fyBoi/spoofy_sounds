import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class FileManager {
  static const String _soundsDirectory = 'sounds';

  /// Get app's sounds directory
  Future<Directory> getSoundsDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final soundsDir = Directory(path.join(appDir.path, _soundsDirectory));

    if (!await soundsDir.exists()) {
      await soundsDir.create(recursive: true);
    }

    return soundsDir;
  }

  /// Copy file to app directory and return new path
  Future<String> copyFileToAppDirectory(String originalPath) async {
    try {
      final soundsDir = await getSoundsDirectory();
      final originalFile = File(originalPath);

      if (!await originalFile.exists()) {
        throw Exception('Source file does not exist');
      }

      // Generate unique filename to avoid conflicts
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = path.extension(originalPath);
      final baseName = path.basenameWithoutExtension(originalPath);
      final newFileName = '${baseName}_$timestamp$extension';
      final newPath = path.join(soundsDir.path, newFileName);

      // Copy file
      await originalFile.copy(newPath);

      return newPath;
    } catch (e) {
      throw Exception('Failed to copy file: $e');
    }
  }

  /// Copy multiple files
  Future<List<String>> copyMultipleFiles(List<String> originalPaths) async {
    final List<String> newPaths = [];

    for (final originalPath in originalPaths) {
      try {
        final newPath = await copyFileToAppDirectory(originalPath);
        newPaths.add(newPath);
      } catch (e) {
        print('Failed to copy file $originalPath: $e');
      }
    }

    return newPaths;
  }

  /// Delete file from app directory
  Future<void> deleteFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      print('Failed to delete file: $e');
    }
  }

  /// Check if file exists
  Future<bool> fileExists(String filePath) async {
    try {
      final file = File(filePath);
      return await file.exists();
    } catch (e) {
      return false;
    }
  }

  /// Get file size in MB
  Future<double> getFileSizeInMB(String filePath) async {
    try {
      final file = File(filePath);
      final bytes = await file.length();
      return bytes / (1024 * 1024);
    } catch (e) {
      return 0.0;
    }
  }

  /// Clean up orphaned files
  Future<void> cleanupOrphanedFiles(List<String> validFilePaths) async {
    try {
      final soundsDir = await getSoundsDirectory();
      final files = soundsDir.listSync();

      for (final file in files) {
        if (file is File && !validFilePaths.contains(file.path)) {
          await file.delete();
          print('Deleted orphaned file: ${file.path}');
        }
      }
    } catch (e) {
      print('Failed to cleanup orphaned files: $e');
    }
  }
}
