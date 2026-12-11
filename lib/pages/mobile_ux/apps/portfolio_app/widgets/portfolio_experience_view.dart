import 'package:flutter/material.dart';
import 'package:portfolio/theme/web_style.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/data/models/models.dart';
import 'package:portfolio/pages/mobile_ux/theme/mobile_theme.dart';
import 'package:portfolio/providers/portfolio_providers.dart';

class PortfolioExperienceView extends ConsumerWidget {
  const PortfolioExperienceView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final experience = ref.watch(experienceProvider);
    final scheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(MobileTheme.radiusSheet)),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Summary sits on the gradient header.
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(MobileTheme.radiusCard),
                border: Border.all(color: WebColors.hairline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Professional Summary',
                    style: TextStyle(color: WebColors.ink, fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${profile.tagline} ${profile.summary}',
                    style: TextStyle(color: scheme.onSurfaceVariant, height: 1.45, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),

          // Experience sheet.
          Container(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, MobileTheme.navClearance),
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(MobileTheme.radiusSheet)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 12),
                  child: Text(
                    'Professional Experience',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                for (var i = 0; i < experience.length; i++) ...[
                  _ExperienceCard(item: experience[i], initiallyExpanded: i == 0),
                  if (i != experience.length - 1) const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExperienceCard extends StatefulWidget {
  const _ExperienceCard({required this.item, required this.initiallyExpanded});

  final ExperienceItem item;
  final bool initiallyExpanded;

  @override
  State<_ExperienceCard> createState() => _ExperienceCardState();
}

class _ExperienceCardState extends State<_ExperienceCard> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final item = widget.item;
    final canExpand = item.highlights.length > 1 || item.highlights.any((h) => h.length > 120);
    final shown = _expanded ? item.highlights : item.highlights.take(1).toList();

    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(MobileTheme.radiusCard),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: canExpand ? () => setState(() => _expanded = !_expanded) : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 48,
                    width: 48,
                    decoration: ShapeDecoration(color: Colors.white, shape: MobileTheme.squircle(12)),
                    child: ClipPath(
                      clipper: ShapeBorderClipper(shape: MobileTheme.squircle(12)),
                      child: item.logo.isEmpty
                          ? Icon(Icons.business_rounded, color: scheme.outline)
                          : Image.asset(item.logo, fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, height: 1.25),
                        ),
                        const SizedBox(height: 2),
                        Text(item.company, style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      item.duration,
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: scheme.onSecondaryContainer),
                    ),
                  ),
                  const Spacer(),
                  if (canExpand)
                    AnimatedRotation(
                      turns: _expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 250),
                      child: Icon(Icons.keyboard_arrow_down_rounded, color: scheme.onSurfaceVariant),
                    ),
                ],
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 280),
                curve: MobileTheme.emphasized,
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final h in shown)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 7, right: 8),
                                child: Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  h,
                                  maxLines: _expanded ? null : 3,
                                  overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 13, height: 1.4, color: scheme.onSurface),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
