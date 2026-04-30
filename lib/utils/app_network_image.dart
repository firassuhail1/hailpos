import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:pos/utils/platform_helper.dart';

class AppNetworkImage extends StatelessWidget {
  final String? imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;

  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return _placeholder();
    }

    // 🌐 WEB
    if (PlatformHelper.isWeb) {
      return Image.network(
        imageUrl!,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (_, __, ___) => _error(),
      );
    }

    // 📱 MOBILE
    return CachedNetworkImage(
      imageUrl: imageUrl!,
      fit: fit,
      width: width,
      height: height,
      placeholder: (_, __) => _loading(),
      errorWidget: (_, __, ___) => _error(),
    );
  }

  Widget _loading() =>
      const Center(child: CircularProgressIndicator(color: Colors.cyan));

  Widget _error() =>
      const Icon(Icons.broken_image, size: 50, color: Colors.red);

  Widget _placeholder() =>
      Icon(Icons.image, size: 100, color: Colors.grey[400]);
}
