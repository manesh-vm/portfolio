import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/data/models/models.dart';
import 'package:portfolio/pages/web_ux/widgets/project_card.dart';
import 'package:portfolio/pages/web_ux/widgets/reveal.dart';
import 'package:portfolio/theme/web_style.dart';
import 'package:portfolio/pages/web_ux/widgets/section_header.dart';
import 'package:portfolio/providers/portfolio_providers.dart';
import 'package:portfolio/providers/projects_expanded_provider.dart';
import 'package:portfolio/utils/breakpoints.dart';

/// "Some Things I've Built": project grid that expands to show every project.
class ProjectsSection extends ConsumerStatefulWidget {
  const ProjectsSection({super.key});

  @override
  ConsumerState<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends ConsumerState<ProjectsSection> {
  static const _collapseDuration = Duration(milliseconds: 300);

  final GlobalKey _gridKey = GlobalKey();
  final List<GlobalKey> _tileKeys = List.generate(collapsedProjectCount, (_) => GlobalKey());

  RenderBox? _box(GlobalKey key) {
    final box = key.currentContext?.findRenderObject();
    return box is RenderBox && box.attached && box.hasSize ? box : null;
  }

  /// How much shorter the grid gets when only the first [collapsedProjectCount]
  /// tiles remain, or null when it cannot be measured.
  double? _collapseDelta() {
    final grid = _box(_gridKey);
    if (grid == null) return null;
    final gridTop = grid.localToGlobal(Offset.zero).dy;
    var collapsedBottom = 0.0;
    for (final key in _tileKeys) {
      final tile = _box(key);
      if (tile == null) return null;
      final bottom = tile.localToGlobal(Offset(0, tile.size.height)).dy - gridTop;
      if (bottom > collapsedBottom) collapsedBottom = bottom;
    }
    return grid.size.height - collapsedBottom;
  }

  /// Collapsing shortens the page. Scroll up by the same amount, over the same
  /// time as the size animation, so the button stays put while the grid folds away.
  void _toggle() {
    final wasExpanded = ref.read(projectsExpandedProvider);
    final delta = wasExpanded ? _collapseDelta() : null;
    final position = Scrollable.maybeOf(context)?.position;
    ref.read(projectsExpandedProvider.notifier).toggle();
    if (delta == null || delta < 0.5 || position == null) return;

    final target = (position.pixels - delta).clamp(position.minScrollExtent, position.maxScrollExtent);
    position.animateTo(target, duration: _collapseDuration, curve: Curves.linear);
  }

  static const double _gap = 20;

  Widget _tile(BuildContext context, int i, ProjectItem project, {required bool featured, required bool fill}) {
    return KeyedSubtree(
      key: i < _tileKeys.length ? _tileKeys[i] : ValueKey(project.title),
      child: Reveal(
        delay: Duration(milliseconds: i == 0 ? 0 : 80 * (i % 2)),
        child: ProjectCard(project: project, featured: featured, fill: fill),
      ),
    );
  }

  /// Phone: one card per row. Tablet and desktop: the first project on its own
  /// row, then pairs side by side that share the taller card's height.
  List<Widget> _rows(BuildContext context, List<ProjectItem> projects) {
    final rows = <Widget>[];
    void add(Widget row) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: _gap));
      rows.add(row);
    }

    if (context.isMobile) {
      for (final (i, p) in projects.indexed) {
        add(_tile(context, i, p, featured: false, fill: false));
      }
      return rows;
    }

    add(_tile(context, 0, projects.first, featured: true, fill: false));
    for (var i = 1; i < projects.length; i += 2) {
      final left = _tile(context, i, projects[i], featured: false, fill: true);
      final right = i + 1 < projects.length
          ? _tile(context, i + 1, projects[i + 1], featured: false, fill: true)
          : const SizedBox.shrink();
      add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: left),
              const SizedBox(width: _gap),
              Expanded(child: right),
            ],
          ),
        ),
      );
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final projects = ref.watch(projectsProvider);
    final isExpanded = ref.watch(projectsExpandedProvider);
    final visible = isExpanded ? projects : projects.take(collapsedProjectCount);
    final canExpand = projects.length > collapsedProjectCount;

    return Padding(
      padding: EdgeInsets.only(bottom: context.sectionSpacing),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          const SectionHeader(title: "Some Things I've Built"),
          const SizedBox(height: 16),
          // Card shadows extend past the cards: the padding gives them room above
          // and below, and the clipper lets them spill sideways.
          ClipRect(
            clipper: const _SideShadowClipper(),
            child: AnimatedSize(
              alignment: .topCenter,
              duration: _collapseDuration,
              curve: Curves.linear,
              clipBehavior: Clip.none,
              child: Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 40),
                child: Column(key: _gridKey, crossAxisAlignment: .stretch, children: _rows(context, visible.toList())),
              ),
            ),
          ),
          if (canExpand)
            Padding(
              padding: EdgeInsets.only(top: context.isMobile ? 0 : 10),
              child: Center(
                child: _ExpandButton(isExpanded: isExpanded, fullWidth: context.isMobile, onPressed: _toggle),
              ),
            ),
        ],
      ),
    );
  }
}

class _ExpandButton extends StatelessWidget {
  const _ExpandButton({required this.isExpanded, required this.onPressed, this.fullWidth = false});

  final bool isExpanded;
  final VoidCallback onPressed;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.fromLTRB(24, 14, 16, 14),
        minimumSize: fullWidth ? const Size.fromHeight(54) : null,
        backgroundColor: WebColors.ink,
        foregroundColor: Colors.white,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 8,
        children: [
          Text(isExpanded ? 'Show fewer' : 'Show all projects'),
          AnimatedRotation(
            turns: isExpanded ? 0 : 0.5,
            duration: const Duration(milliseconds: 200),
            child: const Icon(Icons.keyboard_arrow_up, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _SideShadowClipper extends CustomClipper<Rect> {
  const _SideShadowClipper();

  @override
  Rect getClip(Size size) => Rect.fromLTRB(-60, 0, size.width + 60, size.height);

  @override
  bool shouldReclip(covariant CustomClipper<Rect> oldClipper) => false;
}
