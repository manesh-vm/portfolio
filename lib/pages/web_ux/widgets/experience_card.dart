import 'package:flutter/material.dart';
import 'package:portfolio/data/models/models.dart';
import 'package:portfolio/theme/web_style.dart';
import 'package:portfolio/utils/breakpoints.dart';

/// One role: logo, title, company, duration chip and highlight bullets.
class ExperienceCard extends StatelessWidget {
  final ExperienceItem experience;

  const ExperienceCard({super.key, required this.experience});

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;
    final title = Text(experience.title, style: WebStyle.display(size: isMobile ? 18 : 21).copyWith(height: 1.25));
    final duration = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: WebColors.surfaceTint, borderRadius: BorderRadius.circular(WebStyle.pillRadius)),
      child: Text(experience.duration, style: WebStyle.mono(size: 12, color: WebColors.accentDark)),
    );

    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: WebColors.hairline)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: isMobile ? 20 : 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (experience.logo.isNotEmpty) ...[
                  Container(
                    width: 52,
                    height: 52,
                    decoration: ShapeDecoration(
                      color: Colors.white,
                      shape: ContinuousRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                        side: const BorderSide(color: WebColors.hairline),
                      ),
                    ),
                    child: ClipPath(
                      clipper: ShapeBorderClipper(
                        shape: ContinuousRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                      child: Image.asset(
                        experience.logo,
                        fit: BoxFit.cover,
                        semanticLabel: '${experience.company} logo',
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      title,
                      const SizedBox(height: 4),
                      Text(
                        experience.company,
                        style: const TextStyle(
                          fontSize: 15,
                          color: WebColors.accent,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isMobile) ...[const SizedBox(width: 12), duration],
              ],
            ),
            if (isMobile) ...[const SizedBox(height: 14), Align(alignment: Alignment.centerLeft, child: duration)],
            const SizedBox(height: 18),
            for (final h in experience.highlights)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.only(top: 9, right: 12),
                      decoration: const BoxDecoration(color: WebColors.accent, shape: BoxShape.circle),
                    ),
                    Expanded(
                      child: Text(h, style: const TextStyle(fontSize: 15, color: WebColors.body, height: 1.55)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
