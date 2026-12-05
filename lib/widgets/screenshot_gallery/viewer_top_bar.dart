import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portfolio/theme/app_colors.dart';

/// Lightbox header: project title and a close button.
class ViewerTopBar extends StatelessWidget {
  const ViewerTopBar({super.key, required this.title, required this.isMobile, required this.onClose});

  final String title;
  final bool isMobile;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 28, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: .ellipsis,
              style: GoogleFonts.inter(
                fontSize: isMobile ? 16 : 18,
                fontWeight: FontWeight.bold,
                color: AppColors.lightestSlate,
              ),
            ),
          ),
          Material(
            color: Colors.transparent,
            child: Tooltip(
              message: 'Close (Esc)',
              child: InkWell(
                borderRadius: BorderRadius.circular(100),
                onTap: onClose,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.08),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                  ),
                  child: const Icon(Icons.close, color: AppColors.lightestSlate, size: 22, semanticLabel: 'Close'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
