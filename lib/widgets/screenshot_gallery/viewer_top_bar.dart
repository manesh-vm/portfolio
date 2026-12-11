import 'package:flutter/material.dart';
import 'package:portfolio/theme/web_style.dart';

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
              style: WebStyle.display(size: isMobile ? 18 : 22),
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
                    color: Colors.white,
                    border: Border.all(color: WebColors.hairline),
                    boxShadow: WebStyle.shadow(),
                  ),
                  child: const Icon(Icons.close, color: WebColors.ink, size: 22, semanticLabel: 'Close'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
