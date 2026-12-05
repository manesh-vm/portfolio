/// A store / external link for a project (e.g. Play Store, App Store, website).
typedef ProjectLink = ({String store, String link, String? assetIcon});

/// A portfolio project shown in the web grid, project page and mobile app.
class ProjectItem {
  /// URL slug used by the `/p/:project` route. Null for non-routable items.
  final String? key;
  final String title;
  final String icon;
  final String description;
  final String platform;

  /// Grouped chip lists, e.g. `{'Tech Stack': ['Flutter', 'Dart']}`.
  final Map<String, List<String>> tags;
  final List<ProjectLink> links;
  final List<String> screenshots;

  const ProjectItem({
    this.key,
    required this.title,
    required this.icon,
    required this.description,
    required this.platform,
    required this.links,
    this.tags = const {},
    this.screenshots = const [],
  });
}
