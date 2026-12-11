import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:portfolio/pages/web_ux/widgets/glass_surface.dart';
import 'package:portfolio/theme/web_style.dart';

/// Floating glass pill with a back link to the portfolio home.
class ProjectTopBar extends StatelessWidget {
  const ProjectTopBar({super.key});

  /// Vertical space the bar occupies, so the page can start below it.
  static double height(BuildContext context) => MediaQuery.paddingOf(context).top + 72;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 12, 16, 0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Align(
            alignment: Alignment.centerLeft,
            child: GlassSurface(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: () => context.go('/'),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 20, 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        const Icon(
                          Icons.arrow_back_rounded,
                          color: WebColors.accent,
                          size: 20,
                          semanticLabel: 'Back to',
                        ),
                        Text('Portfolio', style: WebStyle.mono(size: 14, color: WebColors.ink)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
