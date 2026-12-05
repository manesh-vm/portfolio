import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:portfolio/theme/app_colors.dart';
import 'package:portfolio/utils/breakpoints.dart';
import 'package:portfolio/widgets/screenshot_gallery/screenshot_thumbnail.dart';
import 'package:portfolio/widgets/screenshot_gallery/screenshot_viewer_modal.dart';
import 'package:portfolio/widgets/screenshot_gallery/scroll_nav_button.dart';

/// App Store style screenshot gallery section for project screens.
class ProjectScreenshotsSection extends StatefulWidget {
  final List<String> screenshots;
  final String projectTitle;

  const ProjectScreenshotsSection({super.key, required this.screenshots, required this.projectTitle});

  @override
  State<ProjectScreenshotsSection> createState() => _ProjectScreenshotsSectionState();
}

class _ProjectScreenshotsSectionState extends State<ProjectScreenshotsSection> {
  final ScrollController _scrollController = ScrollController();
  bool _canScrollLeft = false;
  late bool _canScrollRight;
  Timer? _timer1;
  Timer? _timer2;

  @override
  void initState() {
    super.initState();
    _canScrollRight = widget.screenshots.length > 1;
    if (widget.screenshots.isEmpty) return;
    _scrollController.addListener(_checkScrollButtons);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScrollButtons();
      _timer1 = Timer(const Duration(milliseconds: 300), _checkScrollButtons);
      _timer2 = Timer(const Duration(milliseconds: 800), _checkScrollButtons);
    });
  }

  void _checkScrollButtons([ScrollMetrics? metrics]) {
    if (!mounted) return;
    final m = metrics ?? (_scrollController.hasClients ? _scrollController.position : null);
    if (m == null) return;
    final maxScroll = m.maxScrollExtent;
    final currentScroll = m.pixels;
    final canLeft = currentScroll > 5;
    final canRight = maxScroll > 5 && currentScroll < maxScroll - 5;

    if (canLeft != _canScrollLeft || canRight != _canScrollRight) {
      setState(() {
        _canScrollLeft = canLeft;
        _canScrollRight = canRight;
      });
    }
  }

  void _scroll(double delta) {
    if (!_scrollController.hasClients) return;
    final target = (_scrollController.offset + delta).clamp(0.0, _scrollController.position.maxScrollExtent);
    _scrollController
        .animateTo(target, duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic)
        .then((_) => _checkScrollButtons());
  }

  @override
  void dispose() {
    _timer1?.cancel();
    _timer2?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.screenshots.isEmpty) return const SizedBox.shrink();

    final isMobile = context.isMobile;
    final height = isMobile ? 260.0 : 340.0;
    final isSingle = widget.screenshots.length == 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Screenshots',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: AppColors.lightestSlate, fontWeight: FontWeight.bold),
            ),
            if (!isSingle && !isMobile)
              Row(
                children: [
                  ScrollNavButton(
                    icon: Icons.chevron_left_rounded,
                    enabled: _canScrollLeft,
                    onTap: () => _scroll(-400),
                    tooltip: 'Scroll left',
                  ),
                  const SizedBox(width: 8),
                  ScrollNavButton(
                    icon: Icons.chevron_right_rounded,
                    enabled: _canScrollRight,
                    onTap: () => _scroll(400),
                    tooltip: 'Scroll right',
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 14),

        // Gallery
        SizedBox(
          height: height + 16,
          child: isSingle
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: ScreenshotThumbnail(
                      key: ValueKey(widget.screenshots.first),
                      screenshotPath: widget.screenshots.first,
                      semanticLabel: '${widget.projectTitle} screenshot 1',
                      height: height,
                      onTap: () => openScreenshotViewer(
                        context,
                        screenshots: widget.screenshots,
                        initialIndex: 0,
                        projectTitle: widget.projectTitle,
                      ),
                    ),
                  ),
                )
              : ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(
                    dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse, PointerDeviceKind.trackpad},
                  ),
                  child: NotificationListener<ScrollMetricsNotification>(
                    onNotification: (notification) {
                      if (notification.metrics.axis == Axis.horizontal) {
                        _checkScrollButtons(notification.metrics);
                      }
                      return false;
                    },
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        if (notification.metrics.axis == Axis.horizontal) {
                          _checkScrollButtons(notification.metrics);
                        }
                        return false;
                      },
                      child: Center(
                        child: ListView.separated(
                          shrinkWrap: true,
                          clipBehavior: Clip.hardEdge,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          controller: _scrollController,
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: widget.screenshots.length,
                          separatorBuilder: (context, index) => const SizedBox(width: 16),
                          itemBuilder: (context, index) {
                            return ScreenshotThumbnail(
                              key: ValueKey(widget.screenshots[index]),
                              screenshotPath: widget.screenshots[index],
                              semanticLabel: '${widget.projectTitle} screenshot ${index + 1}',
                              height: height,
                              onTap: () => openScreenshotViewer(
                                context,
                                screenshots: widget.screenshots,
                                initialIndex: index,
                                projectTitle: widget.projectTitle,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
