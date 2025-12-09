import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:akssaz_mobile/domain/entities/image_generation.dart';

class ImageDetailScreen extends StatelessWidget {
  final String imageUrl;
  final ImageGeneration generation;
  final int imageIndex;

  const ImageDetailScreen({
    super.key,
    required this.imageUrl,
    required this.generation,
    required this.imageIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('تصویر ${imageIndex + 1}'),
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.1,
          maxScale: 5.0,
          child: Hero(
            tag: 'image_${generation.id}_$imageIndex',
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.contain,
              placeholder: (context, url) => const Center(
                child: CircularProgressIndicator(),
              ),
              errorWidget: (context, url, error) => const Center(
                child: Icon(Icons.error, color: Colors.red),
              ),
            ),
          ),
        ),
      ),
    );
  }
}