import 'package:flutter/material.dart';

/// Captured photo with loading and error placeholders.
class NetworkPhoto extends StatelessWidget {
  const NetworkPhoto({super.key, required this.url, this.semanticLabel});

  final String url;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: BoxFit.cover,
      semanticLabel: semanticLabel,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : const Center(child: CircularProgressIndicator()),
      errorBuilder: (context, error, stackTrace) => const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
    );
  }
}
