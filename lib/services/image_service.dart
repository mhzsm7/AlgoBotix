import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

/// Service for handling image operations
class ImageService {
  static final ImageService instance = ImageService._init();
  final ImagePicker _picker = ImagePicker();

  ImageService._init();

  /// Pick image from gallery
  Future<String?> pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (image == null) return null;
      return await _saveImageToAppDir(image);
    } catch (e) {
      return null;
    }
  }

  /// Capture image from camera
  Future<String?> captureFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (image == null) return null;
      return await _saveImageToAppDir(image);
    } catch (e) {
      return null;
    }
  }

  /// Save image to app directory for persistence
  Future<String> _saveImageToAppDir(XFile image) async {
    final Directory appDir = await getApplicationDocumentsDirectory();
    final String imagesDir = path.join(appDir.path, 'product_images');
    
    // Create images directory if it doesn't exist
    final Directory dir = Directory(imagesDir);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    // Generate unique filename using timestamp
    final String fileName = 'product_${DateTime.now().millisecondsSinceEpoch}${path.extension(image.path)}';
    final String newPath = path.join(imagesDir, fileName);

    // Copy image to app directory
    await File(image.path).copy(newPath);
    return newPath;
  }

  /// Delete image from app directory
  Future<void> deleteImage(String imagePath) async {
    try {
      final File file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      // Ignore deletion errors
    }
  }
}
