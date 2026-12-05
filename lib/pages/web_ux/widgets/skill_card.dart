import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portfolio/data/models/models.dart';

class SkillCard extends StatelessWidget {
  final SkillCategory category;
  final bool isMobile;

  const SkillCard({super.key, required this.category, this.isMobile = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isMobile ? double.infinity : 350,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(color: const Color(0xFF112240), borderRadius: BorderRadius.circular(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            category.title,
            style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFFCCD6F6)),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: category.skills
                .map(
                  (s) => Chip(
                    avatar: s.assetPng != null
                        ? Container(
                            padding: const .all(2),
                            decoration: BoxDecoration(shape: .circle, color: Colors.white.withValues(alpha: 0.85)),
                            child: Image.asset(s.assetPng!),
                          )
                        : null,
                    label: Text(s.label),
                    backgroundColor: const Color(0xFF233554),
                    labelStyle: const TextStyle(color: Color(0xFF64FFDA), fontSize: 13),
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
