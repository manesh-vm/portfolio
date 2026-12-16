import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_selection_provider.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_style.dart';
import 'package:portfolio/pages/mobile_ux/utils/mobile_metrics.dart';

/// The row under the status bar: back arrow and a three-dot menu with "Select",
/// or, in selection mode, the "All" check and the "Select items" / "N selected" title.
class GalleryTopBar extends ConsumerWidget {
  const GalleryTopBar({
    super.key,
    this.onBack,
    this.title,
    this.subtitle,
    this.selectable = true,
    this.visibleUrls = const [],
  });

  final VoidCallback? onBack;

  /// Album name and photo count shown next to the back arrow.
  final String? title;
  final String? subtitle;

  /// Whether the three-dot menu (with Select) is offered on this screen.
  final bool selectable;

  /// Photos that the "All" check picks.
  final List<String> visibleUrls;

  static const double height = 68;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selecting = ref.watch(gallerySelectModeProvider);
    final selection = ref.watch(gallerySelectionProvider);

    return Padding(
      padding: const EdgeInsets.only(top: MobileMetrics.statusBarHeight),
      child: SizedBox(
        height: height,
        child: selecting
            ? _SelectionRow(selection: selection, visibleUrls: visibleUrls)
            : Row(
                children: [
                  if (onBack != null) ...[
                    const SizedBox(width: 12),
                    IconButton(
                      tooltip: 'Back',
                      onPressed: onBack,
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: GalleryColors.ink),
                    ),
                    const SizedBox(width: 2),
                  ],
                  if (title != null)
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title!,
                          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: GalleryColors.ink),
                        ),
                        if (subtitle != null)
                          Text(subtitle!, style: const TextStyle(fontSize: 13, color: GalleryColors.secondary)),
                      ],
                    ),
                  const Spacer(),
                  if (selectable)
                    PopupMenuButton<int>(
                      tooltip: 'More options',
                      icon: const Icon(Icons.more_vert_rounded, color: GalleryColors.ink),
                      color: const Color(0xFFF5F5F5),
                      surfaceTintColor: Colors.transparent,
                      clipBehavior: Clip.antiAlias,
                      menuPadding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                      padding: EdgeInsets.zero,
                      onSelected: (_) => ref.read(gallerySelectModeProvider.notifier).set(true),
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 0,
                          padding: EdgeInsets.zero,
                          height: 46,
                          child: ColoredBox(
                            color: Color(0xFFE6E6E6),
                            child: SizedBox(
                              width: 112,
                              height: 46,
                              child: Padding(
                                padding: EdgeInsets.only(left: 18),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text('Select', style: TextStyle(fontSize: 15, color: GalleryColors.ink)),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(width: 4),
                ],
              ),
      ),
    );
  }
}

class _SelectionRow extends ConsumerWidget {
  const _SelectionRow({required this.selection, required this.visibleUrls});

  final Set<String> selection;
  final List<String> visibleUrls;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(gallerySelectionProvider.notifier);
    final allSelected = visibleUrls.isNotEmpty && selection.length >= visibleUrls.length;
    return Row(
      children: [
        // The "All" check: circle with its label underneath, like One UI.
        Semantics(
          button: true,
          label: allSelected ? 'Deselect all' : 'Select all',
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => allSelected ? notifier.setMany(visibleUrls, selected: false) : notifier.selectAll(visibleUrls),
            child: SizedBox(
              width: 70,
              child: ExcludeSemantics(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CheckCircle(checked: allSelected, size: 24),
                    const SizedBox(height: 2),
                    const Text('All', style: TextStyle(fontSize: 12, color: GalleryColors.ink)),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            selection.isEmpty ? 'Select items' : '${selection.length} selected',
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: GalleryColors.ink),
          ),
        ),
        TextButton(
          onPressed: notifier.clear,
          style: TextButton.styleFrom(
            foregroundColor: GalleryColors.ink,
            padding: const EdgeInsets.symmetric(horizontal: 16),
          ),
          child: const Text('Cancel', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}

/// Round check mark. Over a photo it is a dark-tinted ring that turns white with a black tick when
/// checked; on a plain background it is a grey ring that turns black with a white tick.
class CheckCircle extends StatelessWidget {
  const CheckCircle({super.key, required this.checked, this.overPhoto = false, this.size = 22});

  final bool checked;
  final bool overPhoto;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fill = checked
        ? (overPhoto ? Colors.white : GalleryColors.ink)
        : (overPhoto ? Colors.black38 : Colors.transparent);
    final tick = checked && overPhoto ? GalleryColors.ink : Colors.white;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fill,
        border: Border.all(
          color: overPhoto ? Colors.white : (checked ? GalleryColors.ink : GalleryColors.tabInactive),
          width: 1.5,
        ),
      ),
      child: checked ? Icon(Icons.check_rounded, size: size * 0.65, color: tick) : null,
    );
  }
}
