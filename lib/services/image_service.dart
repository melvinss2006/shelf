import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:gallery_saver_plus/gallery_saver.dart';

class ImageService {
  ImageService._();

  static final ImagePicker _picker = ImagePicker();

  /// Capture image from camera
  static Future<String?> captureImage() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 90,
      preferredCameraDevice: CameraDevice.rear,
    );

    if (file == null) return null;

    return await _saveLocally(File(file.path));
  }

  /// Pick multiple images from gallery
  static Future<List<String>> pickMultipleImages() async {
    final List<XFile> files = await _picker.pickMultiImage(
      imageQuality: 90,
    );

    final List<String> images = [];

    for (final file in files) {
      final saved = await _saveLocally(File(file.path));

      if (saved != null) {
        images.add(saved);
      }
    }

    return images;
  }

  /// Store image inside app storage
  static Future<String?> _saveLocally(File file) async {
    final directory = await getApplicationDocumentsDirectory();

    final folder = Directory(
      "${directory.path}/product_images",
    );

    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }

    final filename =
        "${DateTime.now().millisecondsSinceEpoch}${path.extension(file.path)}";

    final destination =
        "${folder.path}/$filename";

    final copied = await file.copy(destination);

    return copied.path;
  }

  /// Save image to phone gallery
  static Future<bool> saveToGallery(
    String imagePath,
  ) async {
    final result =
        await GallerySaver.saveImage(imagePath);

    return result ?? false;
  }

  /// Delete image from local storage
  static Future<void> deleteImage(
    String imagePath,
  ) async {
    try {
      final file = File(imagePath);

      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }

  /// Delete multiple images
  static Future<void> deleteImages(
    List<String> imagePaths,
  ) async {
    for (final image in imagePaths) {
      await deleteImage(image);
    }
  }

  /// Check whether image exists
  static Future<bool> exists(
    String imagePath,
  ) async {
    return File(imagePath).exists();
  }

  /// Get image file
  static File getFile(
    String imagePath,
  ) {
    return File(imagePath);
  }

  /// Image preview widget
  static Widget preview(
    String imagePath,
  ) {
    return Image.file(
      File(imagePath),
      fit: BoxFit.cover,
      errorBuilder: (
        context,
        error,
        stackTrace,
      ) {
        return const Center(
          child: Icon(
            Icons.broken_image,
            size: 40,
          ),
        );
      },
    );
  }
}