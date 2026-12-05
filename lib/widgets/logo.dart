import 'package:flutter/material.dart';

class Logo extends StatelessWidget {
  const Logo({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 2),
      child: Image.asset('assets/images/logo.webp', height: size, width: size, fit: .cover, excludeFromSemantics: true),
    );
  }
}
