import 'package:portfolio/data/models/models.dart';

/// Search-facing titles and descriptions, shared by the app (runtime page title)
/// and `tool/generate_seo.dart` (static HTML) so the two can never disagree.
abstract final class Seo {
  static const String role = 'Senior Flutter Developer';

  /// Home page title, e.g. "Senior Flutter Developer in Kerala, India | Manesh Mohanan".
  static String homeTitle(Profile p) => '$role in ${p.locationLine} | ${p.name}';

  /// Project page title, e.g. "Bayaan - Manesh Mohanan | Senior Flutter Developer".
  static String projectTitle(Profile p, ProjectItem project) => '${project.title} - ${p.name} | $role';

  /// Home meta description (keep under ~160 characters).
  static String homeDescription(Profile p) =>
      '$role (7+ yrs) in ${p.locationLine}, open to roles in Kochi, Thiruvananthapuram, Bangalore & remote. '
      'BLoC, Clean Architecture, offline-first apps.';

  /// Project meta description: the project's own copy, trimmed to fit a snippet.
  static String projectDescription(ProjectItem project) {
    const max = 158;
    final d = project.description;
    return d.length <= max ? d : '${d.substring(0, max - 1).trimRight()}…';
  }
}
