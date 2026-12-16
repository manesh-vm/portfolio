import 'package:flutter/material.dart';
import 'package:portfolio/widgets/loading_image.dart';
import 'package:go_router/go_router.dart';
import 'package:portfolio/data/models/models.dart';
import 'package:portfolio/pages/web_ux/widgets/glass_card.dart';
import 'package:portfolio/theme/web_style.dart';
import 'package:portfolio/utils/url_utils.dart';

/// Bento tile for one project: a pastel banner with the first screenshot
/// peeking in, then icon, title, description and store links.
///
/// [featured] lays the banner beside the text (used for the first project on
/// wide layouts).
class ProjectCard extends StatelessWidget {
  final ProjectItem project;
  final bool featured;

  /// Stretch to the height the parent gives (cards side by side share a row
  /// height; the store links stay pinned to the bottom).
  final bool fill;

  const ProjectCard({super.key, required this.project, this.featured = false, this.fill = false});

  static const _gradients = [
    [Color(0xFFE3E6FF), Color(0xFFD6F5EE)],
    [Color(0xFFFFE6DF), Color(0xFFE9E3FF)],
    [Color(0xFFD9F4EC), Color(0xFFE3E9FF)],
  ];

  void _open(BuildContext context) => context.go('/p/${project.key}');

  @override
  Widget build(BuildContext context) {
    final hasKey = project.key != null;
    final banner = _Banner(
      project: project,
      height: featured ? double.infinity : 190,
      gradient: _gradients[project.title.length % _gradients.length],
    );
    final body = _Body(project: project, hasKey: hasKey, featured: featured, fill: fill && !featured);

    return GlassCard(
      padding: EdgeInsets.zero,
      clip: true,
      onTap: hasKey ? () => _open(context) : null,
      child: featured
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 5, child: banner),
                  Expanded(flex: 6, child: body),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                banner,
                if (fill) Expanded(child: body) else body,
              ],
            ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.project, required this.height, required this.gradient});

  final ProjectItem project;
  final double height;
  final List<Color> gradient;

  @override
  Widget build(BuildContext context) {
    final shot = project.screenshots.isEmpty ? null : project.screenshots.first;
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return Container(
      height: height.isFinite ? height : null,
      constraints: height.isFinite ? null : const BoxConstraints(minHeight: 260),
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: gradient),
      ),
      child: shot == null
          ? null
          : Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 24),
                child: FractionallySizedBox(
                  widthFactor: 0.52,
                  child: AspectRatio(
                    aspectRatio: 0.78,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
                        border: Border.all(color: Colors.white, width: 5),
                        boxShadow: [BoxShadow(color: const Color(0xFF1B1B3A).withValues(alpha: 0.18), blurRadius: 24)],
                      ),
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(17)),
                        child: LoadingImage(
                          shot,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          cacheWidth: (360 * dpr).round(),
                          excludeFromSemantics: true,
                          errorBuilder: (_, _, _) => const ColoredBox(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.project, required this.hasKey, required this.featured, this.fill = false});

  final ProjectItem project;
  final bool hasKey;
  final bool featured;
  final bool fill;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(featured ? 32 : 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: fill ? MainAxisAlignment.start : MainAxisAlignment.center,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: WebColors.hairline),
                  boxShadow: WebStyle.shadow(),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: Image.asset(
                    project.icon,
                    height: 44,
                    width: 44,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => const SizedBox.square(dimension: 44, child: Icon(Icons.apps_rounded)),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(project.title, style: WebStyle.display(size: featured ? 28 : 21)),
                    const SizedBox(height: 2),
                    Text(
                      project.platform,
                      style: const TextStyle(fontSize: 14, color: WebColors.muted, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            project.description,
            maxLines: featured ? 6 : 4,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15, color: WebColors.body, height: 1.55),
          ),
          if (fill) const Spacer() else const SizedBox(height: 18),
          if (fill) const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final e in project.links) _StoreIcon(assetIcon: e.assetIcon, label: e.store, link: e.link),
                  ],
                ),
              ),
              if (hasKey)
                Semantics(
                  label: 'View case study',
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(color: WebColors.surfaceTint, shape: BoxShape.circle),
                    child: const Icon(Icons.arrow_forward_rounded, size: 18, color: WebColors.accentDark),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StoreIcon extends StatelessWidget {
  const _StoreIcon({this.assetIcon, required this.label, required this.link});

  final String? assetIcon;

  /// Spoken by screen readers only; no visible tooltip.
  final String label;
  final String link;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: WebColors.surfaceTint.withValues(alpha: 0.6),
      shape: const CircleBorder(),
      child: Semantics(
        label: label,
        child: IconButton(
          onPressed: () => CoreUtilsUrl.launch(link),
          icon: assetIcon != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.asset(assetIcon!, height: 20, width: 20, excludeFromSemantics: true),
                )
              : const Icon(Icons.language_rounded, size: 20, color: WebColors.ink),
        ),
      ),
    );
  }
}
