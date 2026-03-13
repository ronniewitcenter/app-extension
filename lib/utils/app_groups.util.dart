// ignore_for_file: avoid_print

import 'dart:io';

class AppGroupsUtil {
  static const String appGroupId = 'group.com.ronniecutamora.movie_app';

  /// Get the shared container directory for app groups
  static Future<Directory?> getSharedContainer() async {
    if (!Platform.isIOS) return null;

    try {
      // On iOS, the shared container path is typically:
      // /var/mobile/Containers/Shared/AppGroup/{groupId}/
      final sharedContainerPath = '/var/mobile/Containers/Shared/AppGroup/$appGroupId';
      final directory = Directory(sharedContainerPath);

      if (await directory.exists()) {
        return directory;
      }
    } catch (e) {
      print('Error accessing shared container: $e');
    }

    return null;
  }

  /// Read shared files metadata
  static Future<List<SharedFile>> getSharedFiles() async {
    final container = await getSharedContainer();
    if (container == null) return [];

    try {
      final metadataFile = File('${container.path}/shared_metadata.txt');

      if (await metadataFile.exists()) {
        final content = await metadataFile.readAsString();
        final lines = content.split('\n').where((line) => line.isNotEmpty);

        return lines.map((line) {
          final parts = line.split(',');
          if (parts.length >= 3) {
            return SharedFile(
              filename: parts[0],
              type: parts[1],
              timestamp: double.tryParse(parts[2]) ?? 0,
            );
          }
          return null;
        }).whereType<SharedFile>().toList();
      }
    } catch (e) {
      print('Error reading shared files: $e');
    }

    return [];
  }

  /// Get the full path to a shared file
  static Future<String?> getSharedFilePath(String filename) async {
    final container = await getSharedContainer();
    if (container == null) return null;

    final filePath = '${container.path}/$filename';
    final file = File(filePath);

    if (await file.exists()) {
      return filePath;
    }

    return null;
  }

  /// Clear old shared files and metadata
  static Future<void> clearSharedFiles() async {
    final container = await getSharedContainer();
    if (container == null) return;

    try {
      final metadataFile = File('${container.path}/shared_metadata.txt');
      if (await metadataFile.exists()) {
        await metadataFile.delete();
      }

      // List all shared_* files and delete them
      await for (var entity in container.list()) {
        if (entity is File && entity.path.contains('shared_')) {
          await entity.delete();
        }
      }
    } catch (e) {
      print('Error clearing shared files: $e');
    }
  }
}

class SharedFile {
  final String filename;
  final String type;
  final double timestamp;

  SharedFile({
    required this.filename,
    required this.type,
    required this.timestamp,
  });
}
