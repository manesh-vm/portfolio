import 'dart:io';

import 'package:portfolio/data/content/experience_content.dart';
import 'package:portfolio/data/content/profile_content.dart';
import 'package:portfolio/data/content/projects_content.dart';
import 'package:portfolio/data/content/skills_content.dart';

import 'seo_builder.dart';

/// Post-build step: writes crawler-friendly HTML, per-project pages and a sitemap
/// into the Flutter web build output.
///
/// Usage (after `flutter build web`):
///   dart run tool/generate_seo.dart --base-url https://portfolio.weyem.in [--dir build/web]
void main(List<String> args) {
  String arg(String name, String fallback) {
    final i = args.indexOf('--$name');
    return i >= 0 && i + 1 < args.length ? args[i + 1] : fallback;
  }

  final baseUrl = arg('base-url', 'https://portfolio.weyem.in').replaceAll(RegExp(r'/+$'), '');
  final dir = Directory(arg('dir', 'build/web'));
  final indexFile = File('${dir.path}/index.html');
  if (!indexFile.existsSync()) {
    stderr.writeln('Missing ${indexFile.path}. Run `flutter build web` first.');
    exit(1);
  }

  final builder = SeoBuilder(
    baseUrl: baseUrl,
    profile: profileContent,
    experience: experienceContent,
    skills: skillsContent,
    projects: projectsContent,
  );

  final template = indexFile.readAsStringSync();
  final today = DateTime.now().toUtc().toIso8601String().substring(0, 10);

  indexFile.writeAsStringSync(builder.homePage(template));
  for (final project in builder.routableProjects) {
    final out = File('${dir.path}/p/${project.key}/index.html')..createSync(recursive: true);
    out.writeAsStringSync(builder.projectPage(template, project));
  }
  File('${dir.path}/sitemap.xml').writeAsStringSync(builder.sitemap(today));

  stdout.writeln(
    'SEO: wrote index.html, ${builder.routableProjects.length} project pages and sitemap.xml to ${dir.path}',
  );
}
