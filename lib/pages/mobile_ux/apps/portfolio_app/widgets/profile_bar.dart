import 'package:flutter/material.dart';
import 'package:portfolio/providers/portfolio_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/utils/mobile_metrics.dart';

class ProfileBar extends ConsumerWidget {
  const ProfileBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);

    return Container(
      padding: const .fromLTRB(16, MobileMetrics.statusBarHeight + 4, 16, 16),
      child: Row(
        crossAxisAlignment: .start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name,
                  style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: .bold),
                ),
                const SizedBox(height: 4),
                Text(profile.designation, style: const TextStyle(color: Colors.white)),
              ],
            ),
          ),
          Container(
            height: 50,
            width: 50,
            decoration: BoxDecoration(
              color: Colors.white70,
              borderRadius: const .all(Radius.circular(30)),
              border: .all(color: Colors.white70, width: 1.5),
            ),
            child: ClipRRect(
              borderRadius: const .all(Radius.circular(28.5)),
              child: Image.asset(
                'assets/images/profile_image.png',
                cacheWidth: 150,
                semanticLabel: 'Photo of ${profile.name}',
                errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
