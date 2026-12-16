import 'package:flutter/material.dart';
import 'package:portfolio/data/models/models.dart';
import 'package:portfolio/pages/projects/widgets/skill_chip.dart';
import 'package:portfolio/pages/projects/widgets/store_button.dart';
import 'package:portfolio/theme/web_style.dart';
import 'package:portfolio/utils/breakpoints.dart';
import 'package:portfolio/widgets/screenshot_gallery/screenshot_gallery.dart';

/// Hero card (icon, title, platform, description, store links), screenshots
/// and tag groups.
class ProjectDetails extends StatelessWidget {
  const ProjectDetails({super.key, required this.project});

  final ProjectItem project;

  @override
  Widget build(BuildContext context) {
    final phone = context.isMobile;
    // Same visible space above and below every divider, on every screen size.
    const gap = 24.0;
    // On wide screens the Screenshots heading row also holds the 38px scroll
    // buttons (measured in the browser), which centre the 19px
    // heading (line height 1.15) lower in the row. Pull the content up by
    // that offset so its text sits `gap` below the divider like the others.
    const navButtonHeight = 38.0;
    const headingHeight = 19 * 1.15;
    const navOffset = (navButtonHeight - headingHeight) / 2;
    // The gallery shows scroll buttons only on wide screens with 2+ screenshots.
    final hasScrollButtons = !phone && project.screenshots.length > 1;
    final tags = [
      for (final MapEntry(key: label, value: chips) in project.tags.entries)
        if (chips.isNotEmpty) (label, chips),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Hero(project: project, phone: phone),
        const SizedBox(height: gap),
        if (project.screenshots.isNotEmpty)
          _Section(
            gap: gap,
            top: hasScrollButtons ? gap - navOffset : gap,
            // The gallery already keeps room below the thumbnails for their shadow.
            bottom: 0,
            child: ProjectScreenshotsSection(screenshots: project.screenshots, projectTitle: project.title),
          ),
        if (tags.isNotEmpty)
          _Section(
            gap: gap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, (label, chips)) in tags.indexed) ...[
                  if (i > 0) const SizedBox(height: 24),
                  Semantics(header: true, child: Text(label, style: WebStyle.display(size: 19))),
                  const SizedBox(height: 12),
                  Wrap(spacing: 10, runSpacing: 10, children: [for (final chip in chips) SkillChip(label: chip)]),
                ],
              ],
            ),
          ),
        if (project.links.isNotEmpty)
          _Section(
            gap: gap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Available on', style: WebStyle.display(size: 19)),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [for (final link in project.links) StoreButton(link: link)],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A plain page section: a hairline on top, then content with [top] above
/// and [bottom] below it (both default to [gap]), so spacing around each divider
/// is symmetric.
class _Section extends StatelessWidget {
  const _Section({required this.gap, required this.child, this.top, this.bottom});

  final double gap;
  final double? top;
  final double? bottom;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: WebColors.hairline)),
      ),
      child: Padding(
        padding: EdgeInsets.only(top: top ?? gap, bottom: bottom ?? gap),
        child: child,
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.project, required this.phone});

  final ProjectItem project;
  final bool phone;

  @override
  Widget build(BuildContext context) {
    final icon = _ProjectIcon(asset: project.icon, title: project.title, size: phone ? 88 : 112);
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(project.title, style: WebStyle.display(size: phone ? 32 : 48)),
        ),
        const SizedBox(height: 6),
        Text(
          project.platform,
          style: const TextStyle(fontSize: 15, color: WebColors.muted, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 14),
        Text(project.description, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: phone ? 16 : 18)),
      ],
    );

    return Padding(
      padding: EdgeInsets.only(top: phone ? 4 : 12),
      child: phone
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [icon, const SizedBox(height: 20), text])
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                icon,
                const SizedBox(width: 32),
                Expanded(child: text),
              ],
            ),
    );
  }
}

class _ProjectIcon extends StatelessWidget {
  const _ProjectIcon({required this.asset, required this.title, required this.size});

  final String asset;
  final String title;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.26),
        border: Border.all(color: WebColors.hairline),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.25),
        child: Image.asset(
          asset,
          height: size,
          width: size,
          cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
          fit: BoxFit.cover,
          semanticLabel: '$title app icon',
          frameBuilder: (context, child, frame, _) => AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: frame == null
                ? SizedBox(
                    height: size,
                    width: size,
                    child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                : child,
          ),
        ),
      ),
    );
  }
}
