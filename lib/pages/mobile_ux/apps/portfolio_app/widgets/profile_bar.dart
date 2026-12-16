import 'package:flutter/material.dart';
import 'package:portfolio/widgets/loading_image.dart';
import 'package:portfolio/theme/web_style.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/theme/mobile_theme.dart';
import 'package:portfolio/pages/mobile_ux/utils/mobile_metrics.dart';
import 'package:portfolio/providers/portfolio_providers.dart';

/// Large header at the top of the Portfolio app: name, role, availability and avatar.
class ProfileBar extends ConsumerWidget {
  const ProfileBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, MobileMetrics.statusBarHeight + 8, 20, 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name,
                  style: TextStyle(
                    fontSize: 26,
                    height: 1.1,
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  profile.designation,
                  style: TextStyle(fontSize: 13, height: 1.3, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 10),
                Text(
                  profile.availability,
                  style: const TextStyle(fontSize: 13, height: 1.3, color: WebColors.ink, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            height: 60,
            width: 60,
            decoration: ShapeDecoration(
              color: Colors.white,
              shape: MobileTheme.squircle(16, side: const BorderSide(color: Colors.white, width: 2)),
              shadows: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.14), blurRadius: 12, offset: const Offset(0, 4)),
              ],
            ),
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: MobileTheme.squircle(16)),
              child: LoadingImage(
                'assets/images/profile_image.png',
                fit: BoxFit.cover,
                cacheWidth: 180,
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
