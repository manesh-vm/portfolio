import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:portfolio/theme/app_colors.dart';
import 'package:portfolio/utils/breakpoints.dart';
import 'package:portfolio/widgets/screenshot_gallery/lightbox_nav_arrow.dart';
import 'package:portfolio/widgets/screenshot_gallery/viewer_thumbnail_strip.dart';
import 'package:portfolio/widgets/screenshot_gallery/viewer_top_bar.dart';

/// Opens the full-screen screenshot lightbox over the current page.
void openScreenshotViewer(
  BuildContext context, {
  required List<String> screenshots,
  int initialIndex = 0,
  required String projectTitle,
}) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close screenshot viewer',
    barrierColor: Colors.black.withValues(alpha: 0.85),
    transitionDuration: const Duration(milliseconds: 250),
    pageBuilder: (context, anim1, anim2) =>
        ScreenshotViewerModal(screenshots: screenshots, initialIndex: initialIndex, projectTitle: projectTitle),
    transitionBuilder: (context, anim1, anim2, child) => FadeTransition(
      opacity: CurvedAnimation(parent: anim1, curve: Curves.easeOut),
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.96, end: 1.0).animate(CurvedAnimation(parent: anim1, curve: Curves.easeOutCubic)),
        child: child,
      ),
    ),
  );
}

/// Fullscreen lightbox: pinch/scroll zoom, swipe, arrow keys and Esc to close.
class ScreenshotViewerModal extends StatefulWidget {
  final List<String> screenshots;
  final int initialIndex;
  final String projectTitle;

  const ScreenshotViewerModal({
    super.key,
    required this.screenshots,
    this.initialIndex = 0,
    required this.projectTitle,
  });

  @override
  State<ScreenshotViewerModal> createState() => _ScreenshotViewerModalState();
}

class _ScreenshotViewerModalState extends State<ScreenshotViewerModal> {
  static const _pageDuration = Duration(milliseconds: 300);

  late final PageController _pageController = PageController(initialPage: widget.initialIndex);
  late int _currentIndex = widget.initialIndex;
  final FocusNode _focusNode = FocusNode();

  int get _count => widget.screenshots.length;

  @override
  void dispose() {
    _pageController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _goTo(int index) => _pageController.animateToPage(index, duration: _pageDuration, curve: Curves.easeOutCubic);

  void _nextPage() {
    if (_count > 0) _goTo((_currentIndex + 1) % _count);
  }

  void _prevPage() {
    if (_count > 0) _goTo((_currentIndex - 1 + _count) % _count);
  }

  void _close() => Navigator.of(context).pop();

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      _close();
      return KeyEventResult.handled;
    }
    if (_count > 1 && key == LogicalKeyboardKey.arrowRight) {
      _nextPage();
      return KeyEventResult.handled;
    }
    if (_count > 1 && key == LogicalKeyboardKey.arrowLeft) {
      _prevPage();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final isMultiple = _count > 1;
    final isMobile = context.isMobile;

    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            color: AppColors.navy.withValues(alpha: 0.92),
            child: SafeArea(
              child: Stack(
                children: [
                  Column(
                    children: [
                      ViewerTopBar(title: widget.projectTitle, isMobile: isMobile, onClose: _close),
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: _count,
                          onPageChanged: (index) => setState(() => _currentIndex = index),
                          itemBuilder: (context, index) => _ZoomableScreenshot(
                            path: widget.screenshots[index],
                            semanticLabel: '${widget.projectTitle} screenshot ${index + 1} of $_count',
                            isMobile: isMobile,
                          ),
                        ),
                      ),
                      if (isMultiple)
                        ViewerThumbnailStrip(
                          screenshots: widget.screenshots,
                          currentIndex: _currentIndex,
                          isMobile: isMobile,
                          onSelect: _goTo,
                        ),
                    ],
                  ),
                  // Floating prev/next arrows (desktop / tablet only).
                  if (isMultiple && !isMobile) ...[
                    Positioned(
                      left: 20,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: LightboxNavArrow(
                          icon: Icons.chevron_left_rounded,
                          onTap: _prevPage,
                          tooltip: 'Previous image (Left arrow)',
                        ),
                      ),
                    ),
                    Positioned(
                      right: 20,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: LightboxNavArrow(
                          icon: Icons.chevron_right_rounded,
                          onTap: _nextPage,
                          tooltip: 'Next image (Right arrow)',
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ZoomableScreenshot extends StatelessWidget {
  const _ZoomableScreenshot({required this.path, required this.semanticLabel, required this.isMobile});

  final String path;
  final String semanticLabel;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 60, vertical: 12),
        child: InteractiveViewer(
          minScale: 1.0,
          maxScale: 4.0,
          clipBehavior: Clip.none,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.6), blurRadius: 30, spreadRadius: 4)],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              // Full resolution here on purpose: the lightbox supports 4x zoom.
              child: Image.asset(
                path,
                fit: BoxFit.contain,
                semanticLabel: semanticLabel,
                frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                  if (wasSynchronouslyLoaded || frame != null) return child;
                  return const Center(child: Icon(Icons.image_outlined, color: Colors.white24, size: 40));
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
