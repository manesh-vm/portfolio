import 'package:portfolio/data/content/education_content.dart';
import 'package:portfolio/data/content/experience_content.dart';
import 'package:portfolio/data/content/profile_content.dart';
import 'package:portfolio/data/content/projects_content.dart';
import 'package:portfolio/data/content/skills_content.dart';
import 'package:portfolio/data/models/models.dart';

/// Single source of truth for portfolio content.
///
/// Content is bundled as const data today; keeping it behind a repository lets
/// the UI stay unchanged if it later moves to JSON, a CMS or an API.
class PortfolioRepository {
  const PortfolioRepository();

  /// Old project slugs that must keep resolving (shared links, store listings).
  static const Map<String, String> legacyProjectKeys = {'beinex-time': 'beinex-engage'};

  Profile get profile => profileContent;

  List<ExperienceItem> get experience => experienceContent;

  List<SkillCategory> get skills => skillsContent;

  List<ProjectItem> get projects => projectsContent;

  List<EducationItem> get education => educationContent;

  /// Maps a legacy slug to its current key; returns other keys unchanged.
  String? resolveProjectKey(String? key) => legacyProjectKeys[key] ?? key;

  /// Finds a project by its (possibly legacy) slug.
  ProjectItem? projectByKey(String? key) {
    final resolved = resolveProjectKey(key);
    if (resolved == null) return null;
    return projects.where((p) => p.key == resolved).firstOrNull;
  }
}
