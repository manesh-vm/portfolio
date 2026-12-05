import 'package:portfolio/utils/url_utils.dart';
import 'package:flutter/material.dart';
import 'package:portfolio/data/models/models.dart';
import 'package:portfolio/theme/app_colors.dart';

/// Pill button linking to a store listing or website.
class StoreButton extends StatelessWidget {
  const StoreButton({super.key, required this.link});

  final ProjectLink link;

  @override
  Widget build(BuildContext context) {
    final assetIcon = link.assetIcon;

    return Material(
      borderRadius: .circular(100),
      color: Colors.black12,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(padding: const .symmetric(horizontal: 16, vertical: 12)),
        label: Text(link.store),
        onPressed: () => CoreUtilsUrl.launch(link.link),
        icon: assetIcon != null
            ? ClipRRect(
                borderRadius: .circular(6),
                child: Image.asset(assetIcon, height: 20, width: 20, cacheWidth: 60, excludeFromSemantics: true),
              )
            : const Icon(Icons.open_in_new_rounded, size: 20, color: AppColors.lightestSlate),
      ),
    );
  }
}
