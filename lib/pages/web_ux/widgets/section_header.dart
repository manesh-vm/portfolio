import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SectionHeader extends StatelessWidget {
  final String title;

  const SectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: MediaQuery.of(context).size.width < 600 ? 22 : 28,
              color: const Color(0xFFCCD6F6),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 20),
          const Expanded(child: Divider(color: Color(0xFF233554), thickness: 1)),
        ],
      ),
    );
  }
}
