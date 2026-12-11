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
          LayoutBuilder(
            builder: (context, constraints) {
              final style = WebStyle.display(size: context.isMobile ? 28 : 40);
              final gap = context.isMobile ? 14.0 : 24.0;
              const minLine = 32.0;
              final title = Semantics(header: true, child: Text(this.title, style: style));

              // Measure the title on one line: when it fits next to a minimal
              // hairline it stays on one line, and the hairline takes the rest.
              final painter = TextPainter(
                text: TextSpan(text: this.title, style: style),
                textDirection: TextDirection.ltr,
                textScaler: MediaQuery.textScalerOf(context),
              )..layout();
              final fitsOneLine = painter.width + gap + minLine <= constraints.maxWidth;

              final line = Container(
                height: 1,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [WebColors.hairline, Color(0x00000000)]),
                ),
              );

              if (!fitsOneLine) return title;
              return Row(
                children: [
                  title,
                  SizedBox(width: gap),
                  Expanded(child: line),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
