import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portfolio/data/models/models.dart';
import 'package:portfolio/pages/web_ux/widgets/glass_card.dart';
import 'package:portfolio/theme/web_style.dart';

class SkillCard extends StatelessWidget {
  final SkillCategory category;
  final bool isMobile;

  const SkillCard({super.key, required this.category, this.isMobile = false});

  @override
  Widget build(BuildContext context) {
    // Slightly tighter chips on phones so long labels use the full row before wrapping.
    final chipPad = isMobile ? 12.0 : 14.0;
    return GlassCard(
      padding: EdgeInsets.all(isMobile ? 18 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(category.title, style: WebStyle.display(size: 19)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in category.skills)
                Container(
                  padding: EdgeInsets.fromLTRB(s.assetPng != null ? 6 : chipPad, 6, chipPad, 6),
                  decoration: BoxDecoration(
                    color: WebColors.surfaceTint.withValues(alpha: 0.7),
                    // Fixed radius: a one-line chip stays a pill, a wrapped one stays a rounded rectangle.
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (s.assetPng != null) ...[
                        Container(
                          width: 24,
                          height: 24,
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                          child: Image.asset(s.assetPng!, excludeFromSemantics: true),
                        ),
                        SizedBox(width: isMobile ? 6 : 8),
                      ],
                      Flexible(
                        child: Text(
                          s.label,
                          style: GoogleFonts.inter(
                            fontSize: isMobile ? 12.5 : 13,
                            fontWeight: FontWeight.w600,
                            color: WebColors.accentDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
