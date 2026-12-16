import 'package:flutter/material.dart';
import 'package:portfolio/widgets/loading_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/data/models/models.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';
import 'package:portfolio/pages/mobile_ux/theme/mobile_theme.dart';
import 'package:portfolio/pages/mobile_ux/widgets/mobile_screenshot_viewer.dart';
import 'package:url_launcher/url_launcher.dart';

/// Project card in the mobile Portfolio app's "Work" carousel: a screenshot hero,
/// app icon, platform chip, short description, store links and screenshot count.
class MobileProjectCard extends ConsumerWidget {
  final ProjectItem project;

  const MobileProjectCard({super.key, required this.project});

  static const double _heroHeight = 116;
  static const TextStyle _descriptionStyle = TextStyle(fontSize: 12.5, height: 1.4);

  /// Height the card needs to show its whole description when the card is
  /// [pageWidth] wide (page width minus the carousel's left padding is applied here).
  static double heightFor(BuildContext context, ProjectItem project, double pageWidth) {
    // Page width - 14 carousel padding - 12 card margin - 28 card padding.
    final textWidth = pageWidth - 14 - 12 - 28;
    final style = Theme.of(context).textTheme.bodyMedium!.merge(_descriptionStyle);
    final painter = TextPainter(
      text: TextSpan(text: project.description, style: style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: textWidth);
    const title = 26.0;
    const gaps = 6 + 8; // title -> text, text -> buttons
    const buttons = 40.0;
    const padding = 12 + 12; // card content top and bottom
    const margin = 10 + 24; // card margin top and bottom (room for the shadow)
    return _heroHeight + padding + title + gaps + painter.height.ceilToDouble() + buttons + margin + 4;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.fromLTRB(6, 10, 6, 24),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(MobileTheme.radiusCard),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.07), blurRadius: 14, offset: const Offset(0, 5))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: _heroHeight,
            child: _Hero(project: project),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          project.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: scheme.tertiaryContainer,
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          project.platform,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: scheme.onTertiaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: Text(project.description, style: _descriptionStyle.copyWith(color: scheme.onSurfaceVariant)),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          children: [
                            for (final e in project.links)
                              _StoreButton(assetIcon: e.assetIcon, label: e.store, link: e.link),
                          ],
                        ),
                      ),
                      if (project.screenshots.isNotEmpty)
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 40),
                            foregroundColor: scheme.onSecondaryContainer,
                            backgroundColor: scheme.secondaryContainer,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            shape: const StadiumBorder(),
                          ),
                          onPressed: () => ref
                              .read(mobileNavProvider.notifier)
                              .push(
                                MobileScreenshotViewerScreen(
                                  screenshots: project.screenshots,
                                  projectTitle: project.title,
                                ),
                              ),
                          icon: const Icon(Icons.photo_library_outlined, size: 16),
                          label: Text('${project.screenshots.length}'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Screenshot (or tonal fallback) behind a squircle app icon.
class _Hero extends StatelessWidget {
  const _Hero({required this.project});

  final ProjectItem project;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasShot = project.screenshots.isNotEmpty;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (hasShot)
          LoadingImage(
            project.screenshots.first,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            cacheWidth: 600,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => ColoredBox(color: scheme.primaryContainer),
          )
        else
          ColoredBox(color: scheme.primaryContainer),
        // Scrim so the icon chip stays legible on any screenshot.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black.withValues(alpha: 0.35)],
            ),
          ),
        ),
        Positioned(
          left: 14,
          bottom: 10,
          child: Container(
            height: 44,
            width: 44,
            decoration: ShapeDecoration(
              color: Colors.white,
              shape: MobileTheme.squircle(11),
              shadows: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 8, offset: const Offset(0, 2)),
              ],
            ),
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: MobileTheme.squircle(11)),
              child: Image.asset(
                project.icon,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const Icon(Icons.apps_rounded),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StoreButton extends StatelessWidget {
  const _StoreButton({required this.assetIcon, required this.label, required this.link});

  final String? assetIcon;

  /// Spoken by screen readers only; no visible tooltip.
  final String label;
  final String link;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: label,
      child: IconButton.filledTonal(
        style: IconButton.styleFrom(minimumSize: const Size(40, 40), backgroundColor: scheme.surfaceContainerHigh),
        onPressed: () async {
          final uri = Uri.parse(link);
          if (await canLaunchUrl(uri)) await launchUrl(uri);
        },
        icon: assetIcon != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.asset(
                  assetIcon!,
                  height: 20,
                  width: 20,
                  errorBuilder: (_, _, _) => const Icon(Icons.language_rounded, size: 18),
                ),
              )
            : const Icon(Icons.language_rounded, size: 18),
      ),
    );
  }
}
