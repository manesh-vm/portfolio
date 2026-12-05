import 'package:flutter/material.dart';
import 'package:portfolio/pages/mobile_ux/utils/mobile_metrics.dart';

/// Simple in-phone app bar: title, with an optional back arrow.
///
/// Paints a translucent black strip behind the (white) status bar so the clock
/// and icons stay readable on light screens such as the Gallery.
class MobileAppBar extends StatelessWidget {
  const MobileAppBar({super.key, this.title = '', this.onBack, this.foregroundColor = Colors.black});

  final String title;
  final VoidCallback? onBack;

  /// Color of the back arrow and title (use white over dark content).
  final Color foregroundColor;

  static const Color statusBarScrim = Colors.black54;

  @override
  Widget build(BuildContext context) {
    final hasBack = onBack != null;

    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        const ColoredBox(
          color: statusBarScrim,
          child: SizedBox(height: MobileMetrics.statusBarHeight),
        ),
        Padding(
          padding: .fromLTRB(hasBack ? 4 : 16, hasBack ? 0 : 12, 16, hasBack ? 0 : 8),
          child: Row(
            spacing: 4,
            children: [
              if (hasBack)
                IconButton(
                  tooltip: 'Back',
                  onPressed: onBack,
                  icon: Icon(Icons.arrow_back_rounded, color: foregroundColor),
                ),
              Text(
                title,
                style: TextStyle(fontWeight: .bold, color: foregroundColor),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
