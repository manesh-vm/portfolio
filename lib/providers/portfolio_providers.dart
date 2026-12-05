import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/data/models/models.dart';
import 'package:portfolio/data/portfolio_repository.dart';

/// Override in tests to inject fixture content.
final portfolioRepositoryProvider = Provider<PortfolioRepository>((ref) => const PortfolioRepository());

final profileProvider = Provider<Profile>((ref) => ref.watch(portfolioRepositoryProvider).profile);

final experienceProvider = Provider<List<ExperienceItem>>((ref) => ref.watch(portfolioRepositoryProvider).experience);

final skillsProvider = Provider<List<SkillCategory>>((ref) => ref.watch(portfolioRepositoryProvider).skills);

final projectsProvider = Provider<List<ProjectItem>>((ref) => ref.watch(portfolioRepositoryProvider).projects);

/// Looks up a project by slug, honouring legacy slugs. Null when not found.
final projectProvider = Provider.family<ProjectItem?, String?>(
  (ref, key) => ref.watch(portfolioRepositoryProvider).projectByKey(key),
);
