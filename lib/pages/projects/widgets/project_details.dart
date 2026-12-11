import 'package:flutter/material.dart';
import 'package:portfolio/data/models/models.dart';
import 'package:portfolio/pages/projects/widgets/skill_chip.dart';
import 'package:portfolio/pages/projects/widgets/store_button.dart';
import 'package:portfolio/pages/web_ux/widgets/glass_card.dart';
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
    final tags = [
      for (final MapEntry(key: label, value: chips) in project.tags.entries)
        if (chips.isNotEmpty) (label, chips),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        _Hero(project: project, phone: phone),
        if (project.screenshots.isNotEmpty)
          GlassCard(
            padding: EdgeInsets.all(phone ? 18 : 28),
            child: ProjectScreenshotsSection(screenshots: project.screenshots, projectTitle: project.title),
          ),
        if (tags.isNotEmpty)
          GlassCard(
            padding: EdgeInsets.all(phone ? 20 : 28),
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
          GlassCard(
            padding: EdgeInsets.all(phone ? 20 : 28),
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
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(WebStyle.pillRadius)),
          child: Text(project.platform, style: WebStyle.mono(size: 12, color: WebColors.accentDark)),
        ),
        const SizedBox(height: 14),
        Semantics(
          header: true,
          child: Text(project.title, style: WebStyle.display(size: phone ? 32 : 48)),
        ),
        const SizedBox(height: 14),
        Text(project.description, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: phone ? 16 : 18)),
      ],
    );

    return GlassCard(
      padding: EdgeInsets.all(phone ? 22 : 40),
      radius: 36,
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFE3E6FF), Color(0xFFF1EEFF), Color(0xFFD9F4EC)],
      ),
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
        boxShadow: WebStyle.shadow(lifted: true),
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
