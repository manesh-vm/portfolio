import 'package:flutter/material.dart';
import 'package:portfolio/providers/portfolio_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PortfolioExperienceView extends ConsumerWidget {
  const PortfolioExperienceView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final experience = ref.watch(experienceProvider);

    return Column(
      children: [
        const Divider(height: 1, color: Colors.white60, indent: 16, endIndent: 16),
        Expanded(
          child: ClipRRect(
            borderRadius: const .only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
            child: ListView(
              children: [
                Container(
                  padding: const .all(16),
                  child: Column(
                    crossAxisAlignment: .stretch,
                    children: [
                      const Text(
                        'Professional Summary',
                        style: TextStyle(color: Colors.white, fontWeight: .bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${profile.tagline} ${profile.summary}',
                        textAlign: .justify,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),

                // Experience List
                Container(
                  padding: const .all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: .only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
                  ),
                  child: Column(
                    crossAxisAlignment: .stretch,
                    children: [
                      const Text('Professional Experience', style: TextStyle(fontWeight: .bold)),
                      const SizedBox(height: 16),

                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        separatorBuilder: (_, _) => const Divider(height: 32, color: Colors.black12),
                        itemCount: experience.length,
                        itemBuilder: (context, index) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: .start,
                              spacing: 12,
                              children: [
                                Padding(
                                  padding: const .only(top: 4),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: .circular(8),
                                      boxShadow: [
                                        BoxShadow(color: Colors.grey.shade300, blurRadius: 5, spreadRadius: 2),
                                      ],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: .circular(8),
                                      child: experience[index].logo.isEmpty
                                          ? Container(
                                              height: 50,
                                              width: 50,
                                              color: Colors.grey.shade200,
                                              child: const Icon(Icons.business, color: Colors.grey),
                                            )
                                          : Image.asset(experience[index].logo, height: 50, width: 50),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: .stretch,
                                    children: [
                                      Text(
                                        experience[index].title,
                                        style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${experience[index].company} (${experience[index].duration})',
                                        style: const TextStyle(color: Colors.black87, fontSize: 12.5),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ...experience[index].highlights.map(
                              (h) => Container(
                                padding: const EdgeInsets.only(bottom: 4.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      '• ',
                                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                                    ),
                                    Expanded(
                                      child: Text(h, style: const TextStyle(color: Colors.black87)),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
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
    );
  }
}
