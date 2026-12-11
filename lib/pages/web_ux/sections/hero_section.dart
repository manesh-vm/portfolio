import 'package:portfolio/utils/url_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/data/models/models.dart';
import 'package:portfolio/pages/web_ux/widgets/contact_button.dart';
import 'package:portfolio/pages/web_ux/widgets/profile_photo.dart';
import 'package:portfolio/providers/portfolio_providers.dart';
import 'package:portfolio/theme/app_colors.dart';
import 'package:portfolio/utils/breakpoints.dart';
import 'package:portfolio/utils/resume_link.dart';

/// First screen a visitor sees: availability, name, role, value statement,
/// highlight pills and the calls to action, with the profile photo alongside.
class HeroSection extends ConsumerWidget {
  const HeroSection({super.key, required this.onContact});

  /// Scrolls the page to the contact section.
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final photoLabel = 'Photo of ${profile.name}';
    final details = _HeroDetails(profile: profile, onContact: onContact);

    // Side-by-side from large tablets up; stacked on phones and narrow tablets.
    final wide = MediaQuery.sizeOf(context).width >= 720;

    return Padding(
      padding: EdgeInsets.only(
        top: context.isDesktop ? 100 : (context.isMobile ? 28 : 40),
        bottom: context.isDesktop ? 200 : (context.isMobile ? 64 : 120),
      ),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 2, child: details),
                const SizedBox(width: 48),
                Expanded(
                  flex: 1,
                  child: Center(
                    child: ProfilePhoto(size: context.isDesktop ? 260 : 200, semanticLabel: photoLabel),
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProfilePhoto(size: 140, semanticLabel: photoLabel),
                const SizedBox(height: 28),
                details,
              ],
            ),
    );
  }
}

class _HeroDetails extends StatelessWidget {
  const _HeroDetails({required this.profile, required this.onContact});

  final Profile profile;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isMobile = context.isMobile;

    return Column(
      crossAxisAlignment: .start,
      children: [
        _AvailabilityBadge(label: profile.availability),
        const SizedBox(height: 20),
        Semantics(
          header: true,
          child: Text(
            profile.name,
            style: textTheme.displayLarge?.copyWith(letterSpacing: 1, fontSize: isMobile ? 40 : 56),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          profile.title,
          style: textTheme.headlineMedium?.copyWith(
            color: AppColors.accent,
            fontWeight: FontWeight.w600,
            fontSize: isMobile ? 22 : 28,
          ),
        ),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(profile.tagline, style: textTheme.bodyLarge?.copyWith(fontSize: isMobile ? 17 : 20, height: 1.5)),
        ),
        SizedBox(height: isMobile ? 28 : 36),
        if (isMobile)
          _MobileActions(profile: profile, onContact: onContact)
        else
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _ResumeButton(profile: profile),
              ContactButton(icon: Icons.email_outlined, label: 'Get in touch', onPressed: onContact),
              // Kept together so they wrap as a pair on narrow screens.
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ProfileLink(icon: Icons.link_rounded, label: 'LinkedIn', url: profile.linkedin),
                  _ProfileLink(icon: Icons.code_rounded, label: 'GitHub', url: profile.github),
                ],
              ),
            ],
          ),
      ],
    );
  }
}

/// "Open to roles" badge with a small accent dot.
class _AvailabilityBadge extends StatelessWidget {
  const _AvailabilityBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slate.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              style: TextStyle(fontSize: context.isMobile ? 13 : 14, color: AppColors.lightestSlate),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact text link to an external profile (LinkedIn, GitHub).
class _ProfileLink extends StatelessWidget {
  const _ProfileLink({required this.icon, required this.label, required this.url});

  final IconData icon;
  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => CoreUtilsUrl.launch(url),
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.lightestSlate,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
        textStyle: const TextStyle(fontSize: 15),
      ),
    );
  }
}

/// Primary call to action.
class _ResumeButton extends StatelessWidget {
  const _ResumeButton({required this.profile, this.expanded = false});

  final Profile profile;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final button = ElevatedButton.icon(
      onPressed: () => openResume(profile, source: 'hero'),
      iconAlignment: IconAlignment.end,
      icon: const Icon(Icons.open_in_new_rounded, size: 18),
      label: const Text('View Resume'),
      style: ElevatedButton.styleFrom(
        foregroundColor: AppColors.navy,
        backgroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 30, vertical: expanded ? 16 : 20),
        minimumSize: expanded ? const Size.fromHeight(52) : null,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Phone layout: full-width stacked CTAs with the profile links below.
class _MobileActions extends StatelessWidget {
  const _MobileActions({required this.profile, required this.onContact});

  final Profile profile;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ResumeButton(profile: profile, expanded: true),
        const SizedBox(height: 12),
        ContactButton(icon: Icons.email_outlined, label: 'Get in touch', onPressed: onContact, expanded: true),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _ProfileLink(icon: Icons.link_rounded, label: 'LinkedIn', url: profile.linkedin),
            ),
            Expanded(
              child: _ProfileLink(icon: Icons.code_rounded, label: 'GitHub', url: profile.github),
            ),
          ],
        ),
      ],
    );
  }
}
