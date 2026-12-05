import 'package:flutter/material.dart';
import 'package:portfolio/providers/portfolio_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:portfolio/utils/resume_link.dart';

class PortfolioContactView extends ConsumerWidget {
  const PortfolioContactView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);

    return Scaffold(
      body: ListView(
        padding: const .only(bottom: 60),
        children: [
          Stack(
            children: [
              Container(
                color: const Color(0xff1e6577),
                child: ClipRRect(
                  borderRadius: const .only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
                  child: Image.asset(
                    'assets/images/profile_image.png',
                    errorBuilder: (_, _, _) => Container(
                      color: Colors.grey,
                      width: double.infinity,
                      height: 100,
                      child: const Icon(Icons.broken_image_outlined),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -1,
                left: 0,
                right: 0,
                height: 12,
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: const .only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: .stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Text(profile.name, style: const TextStyle(fontSize: 16, fontWeight: .bold)),
              ),
              Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 4), child: Text(profile.designation)),
              const Divider(color: Colors.black12, indent: 16, endIndent: 16),

              Padding(
                padding: const .fromLTRB(16, 8, 0, 2),
                child: Text(
                  'Contact',
                  style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: .w500),
                ),
              ),
              _buildContactItem(
                context,
                iconData: Icons.call_rounded,
                label: profile.phone,
                copyData: profile.phone,
                onTap: () => _openUrl('tel:${profile.phoneDialable}'),
              ),
              _buildContactItem(
                context,
                iconData: Icons.mail_outline_rounded,
                label: profile.email,
                copyData: profile.email,
                onTap: () => _openUrl('mailto:${profile.email}'),
              ),
              _buildContactItem(
                context,
                iconData: Icons.link_rounded,
                label: 'LinkedIn',
                copyData: profile.linkedin,
                onTap: () => _openUrl(profile.linkedin),
              ),
              _buildContactItem(
                context,
                iconData: Icons.code_rounded,
                label: 'GitHub',
                copyData: profile.github,
                onTap: () => _openUrl(profile.github),
              ),

              Padding(
                padding: const .fromLTRB(16, 16, 0, 2),
                child: Text(
                  'Actions',
                  style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: .w500),
                ),
              ),
              _buildContactItem(
                context,
                iconData: Icons.share_rounded,
                label: 'Share this portfolio',
                onTap: _sharePortfolio,
              ),
              _buildContactItem(
                context,
                iconData: Icons.description_outlined,
                label: 'View Resume',
                onTap: () => openResume(profile, source: 'mobile_contact'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _sharePortfolio() {
    SharePlus.instance.share(ShareParams(uri: Uri.base));
  }

  void _openUrl(String url) {
    launchUrl(Uri.parse(url));
  }

  void _copyToClipboard(BuildContext context, String content) async {
    await Clipboard.setData(ClipboardData(text: content));
    if (!context.mounted) return;
    var snackBar = SnackBar(
      content: const Text('Copied to clipboard'),
      persist: false,
      duration: const Duration(seconds: 2),
      action: SnackBarAction(
        label: 'Dismiss',
        onPressed: () {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
        },
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  Widget _buildContactItem(
    BuildContext context, {
    required IconData iconData,
    required String label,
    required VoidCallback onTap,
    String? copyData,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: const .all(Radius.circular(8)),
        child: Padding(
          padding: const .fromLTRB(8, 8, 4, 8),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: Colors.teal.shade50, shape: BoxShape.circle),
                child: Icon(iconData, color: Colors.teal, size: 14),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(label, maxLines: 1, style: const TextStyle())),

              const SizedBox(width: 4),

              SizedBox(
                height: 30,
                child: copyData == null
                    ? const SizedBox()
                    : InkWell(
                        borderRadius: .circular(100),
                        onTap: () => _copyToClipboard(context, copyData),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          child: const Icon(Icons.copy_rounded, color: Colors.teal, size: 14),
                        ),
                      ),
              ),
              const SizedBox(width: 2),
              const Icon(Icons.arrow_forward_ios_rounded, color: Colors.teal, size: 14),
            ],
          ),
        ),
      ),
    );
  }
}
