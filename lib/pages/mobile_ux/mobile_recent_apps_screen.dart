import 'dart:ui';

import 'package:flutter/material.dart';

class MobileRecentApps extends StatelessWidget {
  const MobileRecentApps({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(image: AssetImage('assets/images/wallpaper.webp'), fit: .cover),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
          child: const Center(
            child: Text('No recently used apps', style: TextStyle(color: Colors.white)),
          ),
        ),
      ),
    );
  }
}
