import 'package:portfolio/utils/url_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/data/models/models.dart';
import 'package:portfolio/providers/portfolio_providers.dart';
import 'package:portfolio/pages/web_ux/widgets/reveal.dart';
import 'package:portfolio/theme/web_style.dart';
import 'package:portfolio/utils/breakpoints.dart';

/// "Get In Touch": a bold gradient call-to-action card with email, phone,
/// LinkedIn and GitHub links.
class ContactSection extends ConsumerWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final phone = context.isMobile;

    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 40),
      child: Reveal(
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: phone ? 22 : 48, vertical: phone ? 40 : 72),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(phone ? 32 : 40),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF3730A3), WebColors.accent, Color(0xFF7C6CF5)],
            ),
            boxShadow: [
              BoxShadow(color: WebColors.accent.withValues(alpha: 0.3), blurRadius: 48, offset: const Offset(0, 24)),
            ],
          ),
          child: Column(
            children: [
              Text("What's Next?", style: WebStyle.mono(size: 14, color: Colors.white70)),
              const SizedBox(height: 16),
              Semantics(
                header: true,
                child: Text(
                  'Get In Touch',
                  textAlign: TextAlign.center,
                  style: WebStyle.display(size: phone ? 40 : 60, color: Colors.white).copyWith(letterSpacing: -1.5),
                ),
              ),
              const SizedBox(height: 18),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 580),
                child: Text(
                  'I’m always open to discussing new opportunities, interesting projects, or technical collaborations. Feel free to reach out - I’ll get back to you as soon as I can.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white.withValues(alpha: 0.88)),
                ),
              ),
              SizedBox(height: phone ? 28 : 44),
              if (phone)
                _MobileContactList(profile: profile)
              else
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  alignment: WrapAlignment.center,
                  children: [
                    _CtaButton(
                      icon: Icons.email_outlined,
                      label: 'Say Hello',
                      primary: true,
                      onPressed: () => CoreUtilsUrl.launch('mailto:${profile.email}'),
                    ),
                    _CtaButton(
                      icon: Icons.phone_outlined,
                      label: 'Call Me',
                      onPressed: () => CoreUtilsUrl.launch('tel:${profile.phoneDialable}'),
                    ),
                    _CtaButton(
                      icon: Icons.link_rounded,
                      label: 'Connect on LinkedIn',
                      onPressed: () => CoreUtilsUrl.launch(profile.linkedin),
                    ),
                    _CtaButton(
                      icon: Icons.code_rounded,
                      label: 'GitHub',
                      onPressed: () => CoreUtilsUrl.launch(profile.github),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pill button for the gradient card: filled white when [primary], else glassy outline.
class _CtaButton extends StatelessWidget {
  const _CtaButton({required this.icon, required this.label, required this.onPressed, this.primary = false});

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: TextButton.styleFrom(
        foregroundColor: primary ? WebColors.accentDark : Colors.white,
        backgroundColor: primary ? Colors.white : Colors.white.withValues(alpha: 0.14),
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 20),
        shape: StadiumBorder(
          side: BorderSide(color: Colors.white.withValues(alpha: primary ? 0 : 0.35)),
        ),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Phone layout: full-width tappable rows instead of a wrapping button cluster.
class _MobileContactList extends StatelessWidget {
  const _MobileContactList({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final rows = [
      (Icons.email_outlined, 'Say Hello', 'mailto:${profile.email}'),
      (Icons.phone_outlined, 'Call Me', 'tel:${profile.phoneDialable}'),
      (Icons.link_rounded, 'Connect on LinkedIn', profile.linkedin),
      (Icons.code_rounded, 'GitHub', profile.github),
    ];
    return Column(
      spacing: 12,
      children: [
        for (final (icon, label, url) in rows)
          Material(
            color: Colors.white.withValues(alpha: 0.16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
            ),
            child: InkWell(
              customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              onTap: () => CoreUtilsUrl.launch(url),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 58),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  child: Row(
                    children: [
                      Icon(icon, color: Colors.white, size: 22),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          label,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: Colors.white70),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
