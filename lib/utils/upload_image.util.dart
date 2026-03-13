import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

class ImageManager {
  ImageManager._();
  static final ImageManager _instance = ImageManager._();
  static ImageManager get instance => _instance;

  static const String _imagesFolder = 'movie_images';

  /// Get the local images directory
  Future<Directory> _getImagesDir() async {
    final appDir = Directory.systemTemp;
    final imagesDir = Directory(p.join(appDir.path, _imagesFolder));

    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }
    return imagesDir;
  }

  /// Save image from file path to local storage
  /// Returns the local file path
  Future<String> saveImage(String sourceFilePath, int movieId) async {
    try {
      final sourceFile = File(sourceFilePath);
      if (!await sourceFile.exists()) {
        throw Exception('Source file does not exist: $sourceFilePath');
      }

      final imagesDir = await _getImagesDir();
      final ext = p.extension(sourceFilePath); // .jpg, .png, etc.
      final fileName = 'movie_$movieId$ext';
      final destinationPath = p.join(imagesDir.path, fileName);

      // Copy file to local storage
      await sourceFile.copy(destinationPath);
      return destinationPath;
    } catch (e) {
      debugPrint(e.toString());
      throw Exception('Failed to save image: $e');
    }
  }

  /// Get image file if it exists locally
  Future<File?> getImage(String imagePath) async {
    try {
      final file = File(imagePath);
      if (await file.exists()) {
        return file;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Delete image file
  Future<void> deleteImage(String imagePath) async {
    try {
      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('Failed to delete image: $e');
    }
  }

  /// Check if image path is local (stored in our images folder)
  bool isLocalImage(String imagePath) {
    return imagePath.contains(_imagesFolder);
  }
}
