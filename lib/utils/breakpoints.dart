import 'package:flutter/widgets.dart';

/// Responsive breakpoints shared by the web layouts.
///
/// Uses [MediaQuery.sizeOf] so widgets only rebuild on size changes.
extension Breakpoints on BuildContext {
  double get _width => MediaQuery.sizeOf(this).width;

  /// Wider than a tablet in landscape.
  bool get isDesktop => _width > 900;

  /// Phone-sized.
  bool get isMobile => _width < 600;
}

/// Vertical spacing helpers for the long-scroll web layout.
extension SectionSpacing on BuildContext {
  /// Gap below each major section.
  double get sectionSpacing => isMobile ? 100 : 140;

  /// Horizontal page padding.
  double get pageHorizontalPadding => isDesktop ? 100 : 24;
}
