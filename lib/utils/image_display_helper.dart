// lib/utils/image_helper.dart

import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class ImageHelper {
  /// Display image from local file path
  static Widget displayLocalImage(
    String? filePath, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    VoidCallback? onTap,
  }) {
    if (filePath == null || filePath.isEmpty) {
      return _buildPlaceholder(width, height);
    }

    final file = File(filePath);
    if (!file.existsSync()) {
      return _buildPlaceholder(width, height);
    }

    Widget image = Image.file(
      file,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return _buildPlaceholder(width, height);
      },
    );

    if (onTap != null) {
      image = GestureDetector(onTap: onTap, child: image);
    }

    return image;
  }

  /// Display image from network URL (from backend storage)
  static Widget displayNetworkImage(
    String? imageUrl, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    VoidCallback? onTap,
    required String baseUrl,
  }) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return _buildPlaceholder(width, height);
    }

    // Build full URL if path only
    final fullUrl =
        imageUrl.startsWith('http') ? imageUrl : '$baseUrl/storage/$imageUrl';

    Widget image = CachedNetworkImage(
      imageUrl: fullUrl,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) => _buildShimmer(width, height),
      errorWidget: (context, url, error) => _buildPlaceholder(width, height),
    );

    if (onTap != null) {
      image = GestureDetector(onTap: onTap, child: image);
    }

    return image;
  }

  /// Build placeholder widget
  static Widget _buildPlaceholder(double? width, double? height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(Icons.image_not_supported, color: Colors.grey[400], size: 40),
    );
  }

  /// Build shimmer loading placeholder
  static Widget _buildShimmer(double? width, double? height) {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[300],
      child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
    );
  }

  /// Compress image before upload
  /// Returns compressed file path or original if compression fails
  static Future<String> compressImage(String imagePath) async {
    try {
      final file = File(imagePath);
      final fileSize = await file.length();

      // If already small, return original
      if (fileSize < 500000) {
        // 500KB
        return imagePath;
      }

      // For now, just return original path
      // In production, use image package: `image: ^4.0.0`
      // Example with image package:
      // import 'package:image/image.dart' as img;
      // final image = img.decodeImage(file.readAsBytesSync());
      // final resized = img.copyResize(image!, width: 1024);
      // return file.writeAsBytes(img.encodeJpg(resized));

      return imagePath;
    } catch (e) {
      print('Error compressing image: $e');
      return imagePath;
    }
  }
}

// Usage in InventoryShrinkagePage:
/*
// Display local photo after capture
if (selectedPhotoPath != null) {
  ImageHelper.displayLocalImage(
    selectedPhotoPath,
    width: double.infinity,
    height: 120,
    fit: BoxFit.cover,
  )
}

// Display photo from backend after API response
ImageHelper.displayNetworkImage(
  shrinkage.photo,
  width: 200,
  height: 200,
  fit: BoxFit.cover,
)
*/
