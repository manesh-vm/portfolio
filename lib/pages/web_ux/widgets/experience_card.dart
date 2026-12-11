import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portfolio/data/models/models.dart';
import 'package:portfolio/utils/breakpoints.dart';

class ExperienceCard extends StatelessWidget {
  final ExperienceItem experience;

  const ExperienceCard({super.key, required this.experience});

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;
    final title = Text(
      experience.title,
      style: GoogleFonts.inter(
        fontSize: isMobile ? 18 : 22,
        fontWeight: FontWeight.bold,
        color: const Color(0xFFCCD6F6),
        height: 1.25,
      ),
    );
    final duration = Text(
      experience.duration,
      style: GoogleFonts.firaCode(fontSize: 13, color: const Color(0xFF8892B0)),
    );

    return Container(
      margin: EdgeInsets.only(bottom: isMobile ? 20 : 30),
      padding: EdgeInsets.all(isMobile ? 20 : 24),
      decoration: BoxDecoration(color: const Color(0xFF112240), borderRadius: BorderRadius.circular(isMobile ? 14 : 8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (experience.logo.isNotEmpty) ...[
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 8, offset: const Offset(0, 3)),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(experience.logo, fit: BoxFit.cover, semanticLabel: '${experience.company} logo'),
                  ),
                ),
                const SizedBox(width: 16),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // On phones the duration moves under the title so the title keeps the full width.
                    if (isMobile) ...[
                      title,
                      const SizedBox(height: 4),
                      duration,
                    ] else
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(child: title),
                          const SizedBox(width: 12),
                          duration,
                        ],
                      ),
                    const SizedBox(height: 4),
                    Text(
                      experience.company,
                      style: const TextStyle(fontSize: 16, color: Color(0xFF64FFDA), height: 1.3),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Column(
            children: experience.highlights
                .map(
                  (h) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.arrow_right, color: Color(0xFF64FFDA), size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            h,
                            // Justified text leaves wide gaps on narrow phone columns.
                            textAlign: isMobile ? TextAlign.start : TextAlign.justify,
                            style: const TextStyle(fontSize: 15, color: Color(0xFF8892B0), height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
