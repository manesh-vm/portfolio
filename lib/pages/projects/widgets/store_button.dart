import 'package:portfolio/utils/url_utils.dart';
import 'package:flutter/material.dart';
import 'package:portfolio/data/models/models.dart';
import 'package:portfolio/theme/web_style.dart';

/// Pill button linking to a store listing or website.
class StoreButton extends StatelessWidget {
  const StoreButton({super.key, required this.link});

  final ProjectLink link;

  @override
  Widget build(BuildContext context) {
    final assetIcon = link.assetIcon;

    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        backgroundColor: WebColors.surfaceTint,
        foregroundColor: WebColors.accentDark,
      ),
      label: Text(link.store),
      onPressed: () => CoreUtilsUrl.launch(link.link),
      icon: assetIcon != null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.asset(assetIcon, height: 20, width: 20, cacheWidth: 60, excludeFromSemantics: true),
            )
          : const Icon(Icons.open_in_new_rounded, size: 20, color: WebColors.accentDark),
    );
  }
}
