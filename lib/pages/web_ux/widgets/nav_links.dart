import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:portfolio/pages/web_ux/web_section_id.dart';
import 'package:portfolio/pages/web_ux/widgets/nav_bar_item.dart';
import 'package:portfolio/theme/web_style.dart';

/// Section links with a single tinted pill that slides to the selected link.
class NavLinks extends StatefulWidget {
  const NavLinks({super.key, required this.active, required this.onNavigate});

  final ValueListenable<WebSectionId?> active;
  final OnNavigateToSection onNavigate;

  @override
  State<NavLinks> createState() => _NavLinksState();
}

class _NavLinksState extends State<NavLinks> {
  final Map<WebSectionId, GlobalKey> _keys = {for (final s in WebSectionId.navItems) s: GlobalKey()};
  Rect? _pill;

  @override
  void initState() {
    super.initState();
    widget.active.addListener(_onActive);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  @override
  void didUpdateWidget(NavLinks old) {
    super.didUpdateWidget(old);
    if (old.active != widget.active) {
      old.active.removeListener(_onActive);
      widget.active.addListener(_onActive);
    }
  }

  @override
  void dispose() {
    widget.active.removeListener(_onActive);
    super.dispose();
  }

  void _onActive() {
    if (!mounted) return;
    setState(() {});
    _measure();
  }

  void _measure() {
    final section = widget.active.value;
    final parent = context.findRenderObject();
    final target = section == null ? null : _keys[section]?.currentContext?.findRenderObject();
    if (parent is RenderBox && target is RenderBox && target.attached && target.hasSize) {
      final topLeft = target.localToGlobal(Offset.zero, ancestor: parent);
      final rect = (topLeft & target.size).deflate(0);
      if (_pill != rect && mounted) setState(() => _pill = rect);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Re-measure after layout changes (resize, fonts loading).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _measure();
    });
    final pill = _pill;
    final visible = widget.active.value != null && pill != null;

    return Stack(
      children: [
        if (pill != null)
          AnimatedPositioned(
            duration: const Duration(milliseconds: 380),
            curve: Curves.easeOutCubic,
            left: pill.left,
            top: pill.top,
            width: pill.width,
            height: pill.height,
            child: AnimatedOpacity(
              duration: WebStyle.fast,
              opacity: visible ? 1 : 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: WebColors.surfaceTint,
                  borderRadius: BorderRadius.circular(WebStyle.pillRadius),
                ),
              ),
            ),
          ),
        ValueListenableBuilder<WebSectionId?>(
          valueListenable: widget.active,
          builder: (context, current, _) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final section in WebSectionId.navItems)
                KeyedSubtree(
                  key: _keys[section],
                  child: NavBarItem(
                    title: section.label!,
                    selected: section == current,
                    onTap: () => widget.onNavigate(section),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
