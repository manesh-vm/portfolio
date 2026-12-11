import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/data/content/experience_content.dart';
import 'package:portfolio/data/content/profile_content.dart';
import 'package:portfolio/data/content/projects_content.dart';
import 'package:portfolio/data/content/skills_content.dart';
import 'package:portfolio/utils/seo.dart';

import '../tool/seo_builder.dart';

const _template = '''
<html lang="en"><head>
<meta name="description" content="old">
<link rel="canonical" href="https://example.com/">
<meta property="og:url" content="old">
<meta property="og:title" content="old">
<meta property="og:description" content="old">
<meta name="twitter:title" content="old">
<meta name="twitter:description" content="old">
<script type="application/ld+json">{"old":true}</script>
<title>old</title>
</head><body><div id="loading_overlay"></div></body></html>
''';

final _builder = SeoBuilder(
  baseUrl: 'https://portfolio.weyem.in',
  profile: profileContent,
  experience: experienceContent,
  skills: skillsContent,
  projects: projectsContent,
);

String _jsonLd(String html) {
  final m = RegExp(r'<script type="application/ld\+json">(.*?)</script>', dotAll: true).firstMatch(html)!;
  return m.group(1)!;
}

void main() {
  test('home page has role + location title, description, schema and visible-text mirror', () {
    final html = _builder.homePage(_template);
    final title = Seo.homeTitle(profileContent);

    expect(title.length, lessThanOrEqualTo(65));
    expect(html, contains('<title>$title</title>'));
    expect(Seo.homeDescription(profileContent).length, lessThanOrEqualTo(165));
    expect(html, contains('<h1>Manesh Mohanan'));
    expect(html, contains('Kochi'));
    expect(html, contains('Trivandrum'));
    expect(html, contains('Bangalore'));
    expect(html, contains('rel="canonical" href="https://portfolio.weyem.in/"'));
    expect(html, isNot(contains('"old"')));

    final ld = jsonDecode(_jsonLd(html)) as Map<String, dynamic>;
    final types = (ld['@graph'] as List).map((n) => (n as Map)['@type']).toList();
    expect(types, containsAll(['Person', 'WebSite', 'ProfilePage']));
  });

  test('every routable project gets its own title, canonical and valid JSON-LD', () {
    final projects = _builder.routableProjects;
    expect(projects, isNotEmpty);

    for (final project in projects) {
      final html = _builder.projectPage(_template, project);
      expect(html, contains('<title>${SeoBuilder.esc(Seo.projectTitle(profileContent, project))}</title>'));
      expect(html, contains('href="https://portfolio.weyem.in/p/${project.key}"'));
      expect(Seo.projectDescription(project).length, lessThanOrEqualTo(160));
      expect(() => jsonDecode(_jsonLd(html)), returnsNormally);
    }
  });

  test('sitemap lists home, every project and the resume with lastmod', () {
    final xml = _builder.sitemap('2026-01-01');
    expect(xml, contains('<loc>https://portfolio.weyem.in/</loc>'));
    for (final p in _builder.routableProjects) {
      expect(xml, contains('<loc>https://portfolio.weyem.in/p/${p.key}</loc>'));
    }
    expect(xml, contains(profileContent.resumePath));
    expect(RegExp('<lastmod>2026-01-01</lastmod>').allMatches(xml).length, _builder.routableProjects.length + 2);
  });

  test('a template missing a required tag fails loudly', () {
    expect(() => _builder.homePage('<html><body></body></html>'), throwsStateError);
  });
}
