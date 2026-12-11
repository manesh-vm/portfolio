import 'package:portfolio/utils/url_utils.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portfolio/data/models/models.dart';
import 'package:portfolio/utils/breakpoints.dart';

class ProjectCard extends StatefulWidget {
  final ProjectItem project;

  const ProjectCard({super.key, required this.project});

  @override
  State<ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<ProjectCard> {
  bool _isHovered = false;
  bool _isPressed = false;

  void _openProject() {
    if (widget.project.key != null) {
      context.go('/p/${widget.project.key}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasKey = widget.project.key != null;

    return MouseRegion(
      cursor: hasKey ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: hasKey ? _openProject : null,
        // Touch screens have no hover, so confirm the tap with a subtle press-in.
        onTapDown: hasKey ? (_) => setState(() => _isPressed = true) : null,
        onTapUp: hasKey ? (_) => setState(() => _isPressed = false) : null,
        onTapCancel: hasKey ? () => setState(() => _isPressed = false) : null,
        child: AnimatedScale(
          scale: _isPressed ? 0.98 : 1,
          duration: const Duration(milliseconds: 120),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            transform: Matrix4.translationValues(0.0, _isHovered && hasKey ? -4.0 : 0.0, 0.0),
            decoration: BoxDecoration(
              color: const Color(0xFF112240),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _isHovered && hasKey ? const Color(0xFF64FFDA).withValues(alpha: 0.5) : Colors.transparent,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: _isHovered ? 0.35 : 0.2),
                  blurRadius: _isHovered ? 16 : 10,
                  offset: Offset(0, _isHovered ? 8 : 5),
                ),
              ],
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: context.isMobile ? 0 : 300),
              child: Padding(
                padding: EdgeInsets.all(context.isMobile ? 20 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    // White backing so transparent icons read as app icons on the dark card.
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: const [
                                      BoxShadow(color: Colors.black26, blurRadius: 20, spreadRadius: 5),
                                    ],
                                  ),
                                  // Faint outline keeps dark icons (e.g. navy) from merging into the card.
                                  foregroundDecoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: Colors.white24),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Image.asset(
                                      widget.project.icon,
                                      height: 40,
                                      width: 40,
                                      excludeFromSemantics: true,
                                      errorBuilder: (_, _, _) =>
                                          const SizedBox.square(dimension: 40, child: Icon(Icons.apps_rounded)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Text(
                                  widget.project.platform,
                                  style: GoogleFonts.firaCode(fontSize: 12, color: const Color(0xFF64FFDA)),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          widget.project.title,
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFCCD6F6),
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.project.description,
                          style: GoogleFonts.inter(fontSize: 16, color: const Color(0xFF8892B0), height: 1.5),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Wrap(
                          spacing: 12,
                          children: widget.project.links
                              .map((e) => _buildStoreButton(assetIcon: e.assetIcon, tooltip: e.store, link: e.link))
                              .toList(),
                        ),
                        if (hasKey)
                          Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: Icon(
                              Icons.arrow_forward_rounded,
                              size: 18,
                              color: _isHovered ? const Color(0xFF64FFDA) : const Color(0xFF8892B0),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStoreButton({String? assetIcon, required String tooltip, required String link}) {
    return Material(
      borderRadius: BorderRadius.circular(100),
      // Light backing so dark store icons (Snap, Microsoft) stay visible on the dark card.
      color: assetIcon != null ? Colors.white.withValues(alpha: 0.9) : Colors.black12,
      child: IconButton(
        tooltip: tooltip,
        onPressed: () => CoreUtilsUrl.launch(link),
        icon: assetIcon != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.asset(assetIcon, height: 20, width: 20, excludeFromSemantics: true),
              )
            : const Icon(Icons.open_in_new_rounded, size: 20, color: Color(0xFFCCD6F6)),
      ),
    );
  }
}
