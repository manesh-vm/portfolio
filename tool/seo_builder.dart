import 'dart:convert';

import 'package:portfolio/data/models/models.dart';
import 'package:portfolio/utils/seo.dart';

/// Pure functions that turn portfolio content into crawler-friendly HTML,
/// structured data and a sitemap. Used by `tool/generate_seo.dart` after
/// `flutter build web`; kept free of I/O so it can be unit tested.
class SeoBuilder {
  SeoBuilder({
    required this.baseUrl,
    required this.profile,
    required this.experience,
    required this.skills,
    required this.projects,
  });

  /// Site origin without a trailing slash, e.g. `https://portfolio.weyem.in`.
  final String baseUrl;
  final Profile profile;
  final List<ExperienceItem> experience;
  final List<SkillCategory> skills;
  final List<ProjectItem> projects;

  List<ProjectItem> get routableProjects => projects.where((p) => p.key != null).toList();

  String get _personId => '$baseUrl/#person';

  static String esc(String s) =>
      s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');

  // ---------------------------------------------------------------- pages

  /// Home page HTML derived from the built `index.html` [template].
  String homePage(String template) => _apply(
    template,
    title: Seo.homeTitle(profile),
    description: Seo.homeDescription(profile),
    canonical: '$baseUrl/',
    jsonLd: homeJsonLd(),
    body: homeBody(),
  );

  /// Project page HTML (`/p/<key>/`) derived from the built `index.html` [template].
  String projectPage(String template, ProjectItem project) => _apply(
    template,
    title: Seo.projectTitle(profile, project),
    description: Seo.projectDescription(project),
    canonical: '$baseUrl/p/${project.key}',
    jsonLd: projectJsonLd(project),
    body: projectBody(project),
  );

  String _apply(
    String template, {
    required String title,
    required String description,
    required String canonical,
    required Map<String, Object?> jsonLd,
    required String body,
  }) {
    var html = template;
    html = _replaceOnce(html, RegExp(r'<title>.*?</title>', dotAll: true), '<title>${esc(title)}</title>');
    html = _setMeta(html, 'name="description"', description);
    html = _setMeta(html, 'property="og:title"', title);
    html = _setMeta(html, 'property="og:description"', description);
    html = _setMeta(html, 'property="og:url"', canonical);
    html = _setMeta(html, 'name="twitter:title"', title);
    html = _setMeta(html, 'name="twitter:description"', description);
    html = _replaceOnce(
      html,
      RegExp(r'<link rel="canonical" href="[^"]*">'),
      '<link rel="canonical" href="$canonical">',
    );
    html = _replaceOnce(
      html,
      RegExp(r'<script type="application/ld\+json">.*?</script>', dotAll: true),
      '<script type="application/ld+json">${jsonEncode(jsonLd).replaceAll('<', r'<')}</script>',
    );
    html = _replaceOnce(html, RegExp(r'<body>'), '<body>\n$body');
    return html;
  }

  static String _setMeta(String html, String attr, String value) =>
      _replaceOnce(html, RegExp('<meta $attr content="[^"]*">'), '<meta $attr content="${esc(value)}">');

  static String _replaceOnce(String html, RegExp pattern, String replacement) {
    if (!pattern.hasMatch(html)) {
      throw StateError('SEO template is missing: ${pattern.pattern}');
    }
    return html.replaceFirstMapped(pattern, (_) => replacement);
  }

  // ------------------------------------------------------- hidden content

  /// Text that mirrors what the canvas UI shows, placed off-screen for crawlers.
  String _wrap(String inner) =>
      '<div id="seo-content" aria-hidden="true" style="position:absolute;left:-10000px;top:auto;width:1px;height:1px;overflow:hidden">'
      '<main>$inner</main></div>';

  String homeBody() {
    final b = StringBuffer()
      ..write('<h1>${esc(profile.name)} - ${esc(Seo.role)} in ${esc(profile.locationLine)}</h1>')
      ..write('<p>${esc(profile.title)}. ${esc(profile.tagline)}</p>')
      ..write(
        '<p>${esc(profile.availability)}. Based in ${esc(profile.locationLine)}; open to roles in '
        '${esc(profile.targetCities.join(', '))} and remote.</p>',
      )
      ..write('<h2>About</h2>');
    for (final p in profile.aboutMeParas) {
      b.write('<p>${esc(p)}</p>');
    }
    b.write('<h3>Key achievements</h3><ul>${profile.keyAchievements.map((a) => '<li>${esc(a)}</li>').join()}</ul>');
    b.write('<h2>Experience</h2>');
    for (final e in experience) {
      b.write('<h3>${esc(e.title)} - ${esc(e.company)} (${esc(e.duration)})</h3>');
      b.write('<ul>${e.highlights.map((h) => '<li>${esc(h)}</li>').join()}</ul>');
    }
    b.write('<h2>Projects</h2><ul>');
    for (final p in routableProjects) {
      b.write('<li><a href="$baseUrl/p/${p.key}">${esc(p.title)}</a> (${esc(p.platform)}): ${esc(p.description)}</li>');
    }
    b.write('</ul><h2>Technical expertise</h2>');
    for (final c in skills) {
      b.write('<h3>${esc(c.title)}</h3><p>${esc(c.skills.map((s) => s.label).join(', '))}</p>');
    }
    b.write(
      '<h2>Contact</h2><ul>'
      '<li><a href="mailto:${esc(profile.email)}">${esc(profile.email)}</a></li>'
      '<li><a href="${esc(profile.linkedin)}">LinkedIn</a></li>'
      '<li><a href="${esc(profile.github)}">GitHub</a></li>'
      '<li><a href="$baseUrl${esc(profile.resumePath)}">Resume (PDF)</a></li></ul>',
    );
    return _wrap(b.toString());
  }

  String projectBody(ProjectItem project) {
    final b = StringBuffer()
      ..write('<h1>${esc(project.title)} - ${esc(project.platform)} app by ${esc(profile.name)}</h1>')
      ..write('<p>${esc(project.description)}</p>');
    for (final entry in project.tags.entries) {
      b.write('<h2>${esc(entry.key)}</h2><p>${esc(entry.value.join(', '))}</p>');
    }
    if (project.links.isNotEmpty) {
      b.write('<h2>Links</h2><ul>');
      for (final l in project.links) {
        b.write('<li><a href="${esc(l.link)}">${esc(l.store)}</a></li>');
      }
      b.write('</ul>');
    }
    b.write('<p><a href="$baseUrl/">${esc(profile.name)} - ${esc(Seo.role)}</a></p>');
    return _wrap(b.toString());
  }

  // ----------------------------------------------------------- JSON-LD

  Map<String, Object?> _person() => {
    '@type': 'Person',
    '@id': _personId,
    'name': profile.name,
    'jobTitle': Seo.role,
    'url': '$baseUrl/',
    'email': 'mailto:${profile.email}',
    'image': '$baseUrl/og-image.png',
    'description': Seo.homeDescription(profile),
    'homeLocation': {
      '@type': 'Place',
      'address': {'@type': 'PostalAddress', 'addressRegion': 'Kerala', 'addressCountry': 'IN'},
    },
    'sameAs': [profile.linkedin, profile.github],
    'knowsAbout': _knowsAbout(),
    'hasOccupation': {
      '@type': 'Occupation',
      'name': Seo.role,
      'description': 'Builds cross-platform mobile, desktop and web apps with Flutter and Dart.',
      'occupationLocation': [
        for (final c in profile.targetCities)
          {
            '@type': 'City',
            'name': c,
            'containedInPlace': {'@type': 'Country', 'name': 'India'},
          },
      ],
      'skills': _knowsAbout().take(12).join(', '),
    },
    'subjectOf': {
      '@type': 'DigitalDocument',
      'name': '${profile.name} - Resume',
      'encodingFormat': 'application/pdf',
      'url': '$baseUrl${profile.resumePath}',
    },
  };

  List<String> _knowsAbout() {
    final labels = <String>{
      'Flutter',
      'Dart',
      'BLoC',
      'Clean Architecture',
      'Riverpod',
      'Offline-first apps',
      'CI/CD',
      for (final c in skills)
        for (final s in c.skills)
          if (s.label.length <= 30) s.label,
    };
    return labels.toList();
  }

  Map<String, Object?> homeJsonLd() => {
    '@context': 'https://schema.org',
    '@graph': [
      _person(),
      {
        '@type': 'WebSite',
        '@id': '$baseUrl/#website',
        'url': '$baseUrl/',
        'name': '${profile.name} - ${Seo.role}',
        'inLanguage': 'en',
        'publisher': {'@id': _personId},
      },
      {
        '@type': 'ProfilePage',
        '@id': '$baseUrl/#profile',
        'url': '$baseUrl/',
        'name': Seo.homeTitle(profile),
        'isPartOf': {'@id': '$baseUrl/#website'},
        'mainEntity': {'@id': _personId},
      },
    ],
  };

  Map<String, Object?> projectJsonLd(ProjectItem project) {
    final url = '$baseUrl/p/${project.key}';
    return {
      '@context': 'https://schema.org',
      '@graph': [
        {
          '@type': 'SoftwareApplication',
          '@id': '$url#app',
          'name': project.title,
          'description': project.description,
          'url': url,
          'applicationCategory': 'BusinessApplication',
          'operatingSystem': project.platform,
          'author': {'@id': _personId},
        },
        {
          '@type': 'BreadcrumbList',
          'itemListElement': [
            {'@type': 'ListItem', 'position': 1, 'name': profile.name, 'item': '$baseUrl/'},
            {'@type': 'ListItem', 'position': 2, 'name': project.title, 'item': url},
          ],
        },
        _person(),
      ],
    };
  }

  // ----------------------------------------------------------- sitemap

  String sitemap(String lastmod) {
    final urls = <String>[
      '$baseUrl/',
      for (final p in routableProjects) '$baseUrl/p/${p.key}',
      '$baseUrl${profile.resumePath}',
    ];
    final b = StringBuffer(
      '<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n',
    );
    for (final u in urls) {
      b.write('  <url>\n    <loc>${esc(u)}</loc>\n    <lastmod>$lastmod</lastmod>\n  </url>\n');
    }
    b.write('</urlset>\n');
    return b.toString();
  }
}
