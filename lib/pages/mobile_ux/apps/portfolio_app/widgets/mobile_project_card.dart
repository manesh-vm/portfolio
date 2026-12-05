import 'package:flutter/material.dart';
import 'package:portfolio/data/models/models.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/widgets/mobile_screenshot_viewer.dart';
import 'package:url_launcher/url_launcher.dart';

/// Project card in the mobile Portfolio app's "Work" carousel.
class MobileProjectCard extends ConsumerWidget {
  final ProjectItem project;

  const MobileProjectCard({super.key, required this.project});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5, spreadRadius: 2)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: .start,
            spacing: 16,
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: .circular(8),
                  boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 5, spreadRadius: 2)],
                ),
                child: ClipRRect(
                  borderRadius: .circular(8),
                  child: Image.asset(
                    project.icon,
                    height: 40,
                    width: 40,
                    errorBuilder: (_, _, _) => const SizedBox.square(dimension: 40, child: Icon(Icons.apps_rounded)),
                  ),
                ),
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment: .stretch,
                  children: [
                    Text(
                      project.title,
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(project.platform, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Flexible(child: Text(project.description)),

          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Wrap(
                spacing: 12,
                children: project.links
                    .map((e) => _buildStoreButton(assetIcon: e.assetIcon, tooltip: e.store, link: e.link))
                    .toList(),
              ),
              if (project.screenshots.isNotEmpty)
                TextButton.icon(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: const Color(0xff174c5e),
                    backgroundColor: const Color(0xff174c5e).withValues(alpha: 0.08),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  onPressed: () => ref
                      .read(mobileNavProvider.notifier)
                      .push(
                        MobileScreenshotViewerScreen(screenshots: project.screenshots, projectTitle: project.title),
                      ),
                  icon: const Icon(Icons.photo_library_outlined, size: 15),
                  label: Text('${project.screenshots.length}'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStoreButton({String? assetIcon, required String tooltip, required String link}) {
    return Material(
      borderRadius: .circular(100),
      color: Colors.black12,
      child: IconButton(
        tooltip: tooltip,
        visualDensity: .compact,
        onPressed: () => _launchUrl(link),
        icon: assetIcon != null
            ? ClipRRect(
                borderRadius: .circular(6),
                child: Image.asset(
                  assetIcon,
                  height: 18,
                  width: 18,
                  errorBuilder: (_, _, _) => const Icon(Icons.open_in_new_rounded, size: 18),
                ),
              )
            : const Icon(Icons.open_in_new_rounded, size: 18),
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }
}
