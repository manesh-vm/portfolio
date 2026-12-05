import 'package:portfolio/utils/url_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portfolio/pages/web_ux/widgets/contact_button.dart';
import 'package:portfolio/providers/portfolio_providers.dart';
import 'package:portfolio/theme/app_colors.dart';
import 'package:portfolio/utils/breakpoints.dart';

/// "Get In Touch": email, phone, LinkedIn and GitHub CTAs.
class ContactSection extends ConsumerWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);

    return Padding(
      padding: const .only(top: 24, bottom: 100),
      child: Center(
        child: Column(
          children: [
            Text("What's Next?", style: GoogleFonts.firaCode(fontSize: 16, color: AppColors.accent)),
            const SizedBox(height: 20),
            Text(
              'Get In Touch',
              style: GoogleFonts.inter(
                fontSize: context.isMobile ? 40 : 50,
                fontWeight: FontWeight.bold,
                color: AppColors.lightestSlate,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 600,
              child: Text(
                'I’m always open to discussing new opportunities, interesting projects, or technical collaborations. Feel free to reach out—I’ll get back to you as soon as I can.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: 50),
            Wrap(
              spacing: 20,
              runSpacing: 20,
              alignment: WrapAlignment.center,
              children: [
                ContactButton(
                  icon: Icons.email_outlined,
                  label: 'Say Hello',
                  onPressed: () => CoreUtilsUrl.launch('mailto:${profile.email}'),
                ),
                ContactButton(
                  icon: Icons.phone_outlined,
                  label: 'Call Me',
                  onPressed: () => CoreUtilsUrl.launch('tel:${profile.phoneDialable}'),
                ),
                ContactButton(
                  icon: Icons.link_rounded,
                  label: 'Connect on LinkedIn',
                  onPressed: () => CoreUtilsUrl.launch(profile.linkedin),
                ),
                ContactButton(
                  icon: Icons.code_rounded,
                  label: 'GitHub',
                  onPressed: () => CoreUtilsUrl.launch(profile.github),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
