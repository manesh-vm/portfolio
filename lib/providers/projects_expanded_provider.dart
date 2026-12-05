import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Number of projects shown in the web grid before "Expand".
const int collapsedProjectCount = 3;

/// Whether the web "Some Things I've Built" grid shows every project.
final projectsExpandedProvider = NotifierProvider<ProjectsExpandedNotifier, bool>(ProjectsExpandedNotifier.new);

class ProjectsExpandedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}
