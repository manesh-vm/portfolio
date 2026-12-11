import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portfolio/theme/app_colors.dart';

/// Top bar with a back link to the portfolio home.
class ProjectTopBar extends StatelessWidget {
  const ProjectTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(12, MediaQuery.paddingOf(context).top + 8, 12, 8),
      color: AppColors.appBar,
      child: Row(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: .circular(100),
              onTap: () => context.go('/'),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: Row(
                  spacing: 8,
                  children: [
                    Icon(Icons.arrow_back, color: Theme.of(context).primaryColor, semanticLabel: 'Back to'),
                    Text('Portfolio', style: GoogleFonts.firaCode(fontSize: 14, color: AppColors.lightestSlate)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
