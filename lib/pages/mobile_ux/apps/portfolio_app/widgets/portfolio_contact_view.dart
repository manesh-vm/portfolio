import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_snackbar.dart';
import 'package:portfolio/pages/mobile_ux/theme/mobile_theme.dart';
import 'package:portfolio/data/models/models.dart';
import 'package:portfolio/providers/portfolio_providers.dart';
import 'package:portfolio/utils/seo.dart';
import 'package:portfolio/utils/resume_link.dart';
import 'package:portfolio/utils/web_share.dart';
import 'package:url_launcher/url_launcher.dart';

class PortfolioContactView extends ConsumerWidget {
  const PortfolioContactView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final scheme = Theme.of(context).colorScheme;

    // Clip the whole page so its top corners stay rounded while it scrolls.
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(MobileTheme.radiusSheet)),
      child: Scaffold(
        backgroundColor: scheme.surface,
        body: ListView(
          padding: const EdgeInsets.only(bottom: MobileTheme.navClearance),
          children: [
            // Large portrait with a rounded sheet edge overlapping its bottom.
            Stack(
              children: [
                Container(
                  height: 300,
                  width: double.infinity,
                  color: MobileTheme.headerLight,
                  child: Image.asset(
                    'assets/images/profile_image.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    errorBuilder: (_, _, _) => const Center(child: Icon(Icons.broken_image_outlined)),
                  ),
                ),
                Positioned(
                  bottom: -1,
                  left: 0,
                  right: 0,
                  height: 28,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(MobileTheme.radiusSheet)),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Text(profile.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Text(profile.designation, style: TextStyle(color: scheme.onSurfaceVariant, height: 1.3)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => openResume(profile, source: 'mobile_contact'),
                      icon: const Icon(Icons.description_outlined, size: 18),
                      label: const Text('View Resume'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: 'Share this portfolio',
                    onPressed: () => _sharePortfolio(profile),
                    icon: const Icon(Icons.share_rounded, size: 20),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _ContactTile(
              icon: Icons.call_rounded,
              label: profile.phone,
              copyData: profile.phone,
              onTap: () => _openUrl('tel:${profile.phoneDialable}'),
            ),
            _ContactTile(
              icon: Icons.mail_outline_rounded,
              label: profile.email,
              copyData: profile.email,
              onTap: () => _openUrl('mailto:${profile.email}'),
            ),
            _ContactTile(
              icon: Icons.link_rounded,
              label: 'LinkedIn',
              copyData: profile.linkedin,
              onTap: () => _openUrl(profile.linkedin),
            ),
            _ContactTile(
              icon: Icons.code_rounded,
              label: 'GitHub',
              copyData: profile.github,
              onTap: () => _openUrl(profile.github),
            ),
          ],
        ),
      ),
    );
  }

  /// Shares the link with the same title and description that search results show.
  static Future<void> _sharePortfolio(Profile profile) {
    return shareLink(title: Seo.homeTitle(profile), text: Seo.homeDescription(profile), url: Uri.base.toString());
  }

  static void _openUrl(String url) {
    launchUrl(Uri.parse(url));
  }
}

class _ContactTile extends ConsumerWidget {
  const _ContactTile({required this.icon, required this.label, required this.onTap, this.copyData});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? copyData;

  Future<void> _copy(BuildContext context, WidgetRef ref) async {
    // The browser can refuse clipboard writes (no focus or permission): say so instead of failing silently.
    var copied = true;
    try {
      await Clipboard.setData(ClipboardData(text: copyData!));
    } catch (_) {
      copied = false;
    }
    if (!context.mounted) return;
    // Float above the app's floating nav bar.
    ref
        .read(mobileSnackbarProvider.notifier)
        .show(copied ? 'Copied to clipboard' : "Couldn't copy", bottomOffset: MobileTheme.navClearance - 8);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(MobileTheme.radiusMedium),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
              child: Row(
                children: [
                  Container(
                    height: 36,
                    width: 36,
                    decoration: BoxDecoration(color: scheme.primaryContainer, shape: BoxShape.circle),
                    child: Icon(icon, color: scheme.onPrimaryContainer, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13.5),
                    ),
                  ),
                  if (copyData != null)
                    IconButton(
                      tooltip: 'Copy',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _copy(context, ref),
                      icon: Icon(Icons.copy_rounded, color: scheme.primary, size: 18),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Icon(Icons.chevron_right_rounded, color: scheme.outline),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
