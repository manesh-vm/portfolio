import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portfolio/data/models/models.dart';
import 'package:portfolio/pages/projects/widgets/skill_chip.dart';
import 'package:portfolio/pages/projects/widgets/store_button.dart';
import 'package:portfolio/theme/app_colors.dart';
import 'package:portfolio/utils/breakpoints.dart';
import 'package:portfolio/widgets/screenshot_gallery/screenshot_gallery.dart';

/// Icon, title, description, screenshots, tag chips and store links.
class ProjectDetails extends StatelessWidget {
  const ProjectDetails({super.key, required this.project});

  final ProjectItem project;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final subheading = textTheme.titleMedium?.copyWith(color: AppColors.lightestSlate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Center(
          child: _ProjectIcon(asset: project.icon, title: project.title),
        ),
        const SizedBox(height: 20),
        Text(
          project.title,
          textAlign: .center,
          style: GoogleFonts.inter(
            fontSize: context.isMobile ? 22 : 28,
            color: AppColors.lightestSlate,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        Text(project.description, textAlign: .justify, style: textTheme.bodyLarge),
        const SizedBox(height: 28),
        if (project.screenshots.isNotEmpty)
          ProjectScreenshotsSection(screenshots: project.screenshots, projectTitle: project.title),
        for (final MapEntry(key: label, value: chips) in project.tags.entries)
          if (chips.isNotEmpty) ...[
            Text(label, style: subheading),
            const SizedBox(height: 12),
            Wrap(spacing: 10, runSpacing: 10, children: [for (final chip in chips) SkillChip(label: chip)]),
            const SizedBox(height: 20),
          ],
        Text('Available on', style: subheading),
        const SizedBox(height: 12),
        Wrap(spacing: 12, runSpacing: 12, children: [for (final link in project.links) StoreButton(link: link)]),
      ],
    );
  }
}

class _ProjectIcon extends StatelessWidget {
  const _ProjectIcon({required this.asset, required this.title});

  final String asset;
  final String title;

  static const double _size = 120;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: .circular(16),
      child: ColoredBox(
        // White backing so transparent icons read as app icons on the dark page.
        color: Colors.white,
        child: Image.asset(
          asset,
          height: _size,
          width: _size,
          cacheWidth: (_size * MediaQuery.devicePixelRatioOf(context)).round(),
          fit: .cover,
          semanticLabel: '$title app icon',
          frameBuilder: (context, child, frame, _) => AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: frame == null
                ? const SizedBox(
                    height: _size,
                    width: _size,
                    child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                : child,
          ),
        ),
      ),
    );
  }
}
