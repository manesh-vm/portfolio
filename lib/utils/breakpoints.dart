import 'package:flutter/widgets.dart';

/// Responsive breakpoints shared by the web layouts.
///
/// Uses [MediaQuery.sizeOf] so widgets only rebuild on size changes.
///
/// Size classes: compact (< 600, phones), medium (600-900, large phones in
/// landscape, foldables and tablets) and expanded (> 900, laptops and desktops).
extension Breakpoints on BuildContext {
  double get _width => MediaQuery.sizeOf(this).width;

  /// Wider than a tablet in landscape.
  bool get isDesktop => _width > 900;

  /// Phone-sized.
  bool get isMobile => _width < 600;

  /// Between phone and desktop widths (tablets, foldables, landscape phones).
  bool get isTablet => !isDesktop && !isMobile;

  /// Landscape phones and other very short viewports.
  bool get isShortScreen => MediaQuery.sizeOf(this).height < 500;
}

/// Vertical spacing helpers for the long-scroll web layout.
extension SectionSpacing on BuildContext {
  /// Gap below each major section.
  double get sectionSpacing => isMobile ? 72 : 140;

  /// Horizontal page padding: roomy on desktop, comfortable on tablets and
  /// tight enough on small phones to keep readable line lengths.
  double get pageHorizontalPadding => isDesktop ? 100 : (isMobile ? 20 : 40);
}
