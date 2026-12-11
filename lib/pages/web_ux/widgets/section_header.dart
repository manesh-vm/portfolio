import 'package:flutter/material.dart';
import 'package:portfolio/theme/web_style.dart';
import 'package:portfolio/utils/breakpoints.dart';

/// Section title with a small numbered eyebrow and a fading hairline.
class SectionHeader extends StatelessWidget {
  final String title;

  /// Short label shown above the title, e.g. "01".
  final String? eyebrow;

  const SectionHeader({super.key, required this.title, this.eyebrow});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (eyebrow != null) ...[
            ExcludeSemantics(child: Text(eyebrow!, style: WebStyle.mono())),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              Flexible(
                child: Semantics(
                  header: true,
                  child: Text(title, style: WebStyle.display(size: context.isMobile ? 28 : 40)),
                ),
              ),
              SizedBox(width: context.isMobile ? 14 : 24),
              Expanded(
                child: Container(
                  height: 1,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(colors: [WebColors.hairline, Color(0x00000000)]),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
