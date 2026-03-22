import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class ExifData {
  final DateTime? dateTime;
  final double? latitude;
  final double? longitude;
  final String? make;
  final String? model;
  final String? software;

  const ExifData({
    this.dateTime,
    this.latitude,
    this.longitude,
    this.make,
    this.model,
    this.software,
  });
}

class CropRect {
  final int x;
  final int y;
  final int width;
  final int height;

  const CropRect({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });
}

abstract class ImageService {
  Future<String> compressImage(String sourcePath, {int maxWidth = 1920, int quality = 85});
  Future<String> generateThumbnail(String sourcePath, {int maxWidth = 480});
  Future<String> cropImage(String sourcePath, CropRect rect);
  Future<String> rotateImage(String sourcePath, int degrees);
  Future<String> enhanceImage(String sourcePath);
  Future<ExifData> extractExif(String imagePath);
  Future<void> deleteImage(String imagePath);
  Future<String> copyImageToAppDir(String sourcePath);
}

class ImageServiceImpl implements ImageService {
  @override
  Future<String> compressImage(
    String sourcePath, {
    int maxWidth = 1920,
    int quality = 85,
  }) async {
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw ImageServiceException('源图片不存在');
    }

    final appDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory('${appDir.path}/images');
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }

    final fileName = '${DateTime.now().millisecondsSinceEpoch}_compressed.jpg';
    final targetPath = '${imagesDir.path}/$fileName';

    final bytes = await sourceFile.readAsBytes();
    final compressed = await _compressImageBytes(bytes, maxWidth, quality);
    
    final targetFile = File(targetPath);
    await targetFile.writeAsBytes(compressed);

    return targetPath;
  }

  Future<Uint8List> _compressImageBytes(Uint8List bytes, int maxWidth, int quality) async {
    return bytes;
  }

  @override
  Future<String> generateThumbnail(
    String sourcePath, {
    int maxWidth = 480,
  }) async {
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw ImageServiceException('源图片不存在');
    }

    final appDir = await getApplicationDocumentsDirectory();
    final thumbnailsDir = Directory('${appDir.path}/thumbnails');
    if (!await thumbnailsDir.exists()) {
      await thumbnailsDir.create(recursive: true);
    }

    final fileName = '${DateTime.now().millisecondsSinceEpoch}_thumb.jpg';
    final targetPath = '${thumbnailsDir.path}/$fileName';

    final bytes = await sourceFile.readAsBytes();
    final thumbnail = await _compressImageBytes(bytes, maxWidth, 70);
    
    final targetFile = File(targetPath);
    await targetFile.writeAsBytes(thumbnail);

    return targetPath;
  }

  @override
  Future<String> cropImage(String sourcePath, CropRect rect) async {
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw ImageServiceException('源图片不存在');
    }

    final appDir = await getApplicationDocumentsDirectory();
    final editedDir = Directory('${appDir.path}/edited');
    if (!await editedDir.exists()) {
      await editedDir.create(recursive: true);
    }

    final fileName = '${DateTime.now().millisecondsSinceEpoch}_cropped.jpg';
    final targetPath = '${editedDir.path}/$fileName';

    return targetPath;
  }

  @override
  Future<String> rotateImage(String sourcePath, int degrees) async {
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw ImageServiceException('源图片不存在');
    }

    final appDir = await getApplicationDocumentsDirectory();
    final editedDir = Directory('${appDir.path}/edited');
    if (!await editedDir.exists()) {
      await editedDir.create(recursive: true);
    }

    final fileName = '${DateTime.now().millisecondsSinceEpoch}_rotated.jpg';
    final targetPath = '${editedDir.path}/$fileName';

    return targetPath;
  }

  @override
  Future<String> enhanceImage(String sourcePath) async {
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw ImageServiceException('源图片不存在');
    }

    final appDir = await getApplicationDocumentsDirectory();
    final editedDir = Directory('${appDir.path}/edited');
    if (!await editedDir.exists()) {
      await editedDir.create(recursive: true);
    }

    final fileName = '${DateTime.now().millisecondsSinceEpoch}_enhanced.jpg';
    final targetPath = '${editedDir.path}/$fileName';

    return targetPath;
  }

  @override
  Future<ExifData> extractExif(String imagePath) async {
    final file = File(imagePath);
    if (!await file.exists()) {
      return const ExifData();
    }

    return const ExifData();
  }

  @override
  Future<void> deleteImage(String imagePath) async {
    final file = File(imagePath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Future<String> copyImageToAppDir(String sourcePath) async {
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw ImageServiceException('源图片不存在');
    }

    final appDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory('${appDir.path}/images');
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }

    final extension = path.extension(sourcePath);
    final fileName = '${DateTime.now().millisecondsSinceEpoch}$extension';
    final targetPath = '${imagesDir.path}/$fileName';

    await sourceFile.copy(targetPath);

    return targetPath;
  }
}

class ImageServiceException implements Exception {
  final String message;
  const ImageServiceException(this.message);

  @override
  String toString() => 'ImageServiceException: $message';
}
