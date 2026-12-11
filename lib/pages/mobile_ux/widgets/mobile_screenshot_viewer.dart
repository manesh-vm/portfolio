import 'package:flutter/material.dart';
import 'package:portfolio/theme/web_style.dart';
import 'package:portfolio/pages/mobile_ux/utils/status_bar_style.dart';
import 'package:flutter/services.dart';
import 'package:portfolio/pages/mobile_ux/utils/mobile_metrics.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Full-screen screenshot viewer rendered inside the simulated mobile frame.
class MobileScreenshotViewerScreen extends ConsumerStatefulWidget {
  final List<String> screenshots;
  final String projectTitle;
  final int initialIndex;

  const MobileScreenshotViewerScreen({
    super.key,
    required this.screenshots,
    required this.projectTitle,
    this.initialIndex = 0,
  });

  @override
  ConsumerState<MobileScreenshotViewerScreen> createState() => _MobileScreenshotViewerScreenState();
}

class _MobileScreenshotViewerScreenState extends ConsumerState<MobileScreenshotViewerScreen> {
  void _close() => ref.read(mobileNavProvider.notifier).pop();

  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    claimStatusIcons(this, dark: false);
    _currentIndex = widget.initialIndex.clamp(0, widget.screenshots.length - 1);
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    releaseStatusIcons(this);
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    if (index < 0 || index >= widget.screenshots.length) return;
    _pageController.animateToPage(index, duration: const Duration(milliseconds: 250), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.screenshots.length;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): _close,
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _goToPage(_currentIndex - 1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _goToPage(_currentIndex + 1),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: Colors.black,
          body: Column(
            children: [
              const SizedBox(height: MobileMetrics.statusBarHeight),
              // Top bar with title and close button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.projectTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '${_currentIndex + 1} / $total',
                            style: const TextStyle(color: Colors.white60, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: _close,
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                    ),
                  ],
                ),
              ),
              // Screenshot PageView
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: total,
                  onPageChanged: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    return InteractiveViewer(
                      minScale: 1.0,
                      maxScale: 3.0,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          child: Image.asset(
                            widget.screenshots[index],
                            fit: BoxFit.contain,
                            semanticLabel: '${widget.projectTitle} screenshot ${index + 1}',
                            errorBuilder: (_, _, _) =>
                                const Center(child: Icon(Icons.broken_image_outlined, color: Colors.white54, size: 48)),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Bottom navigation controls
              if (total > 1)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        tooltip: 'Previous',
                        onPressed: _currentIndex > 0 ? () => _goToPage(_currentIndex - 1) : null,
                        icon: Icon(
                          Icons.chevron_left_rounded,
                          color: _currentIndex > 0 ? Colors.white : Colors.white24,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (int i = 0; i < total; i++)
                            GestureDetector(
                              onTap: () => _goToPage(i),
                              behavior: HitTestBehavior.opaque,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 8),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeOutCubic,
                                  width: _currentIndex == i ? 22 : 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(3),
                                    color: _currentIndex == i ? WebColors.accent : Colors.white30,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      IconButton(
                        tooltip: 'Next',
                        onPressed: _currentIndex < total - 1 ? () => _goToPage(_currentIndex + 1) : null,
                        icon: Icon(
                          Icons.chevron_right_rounded,
                          color: _currentIndex < total - 1 ? Colors.white : Colors.white24,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
