/// Personal details and copy used across the hero, about and contact sections.
class Profile {
  final String name;

  /// Role headline shown under the name in the hero, e.g. "Senior Flutter Engineer".
  final String title;

  /// Recruiter-facing availability line shown as a badge at the top of the hero.
  final String availability;

  /// The single supporting line shown under the title in the hero.
  final String tagline;
  final String designation;

  /// Home region used in titles, descriptions and structured data, e.g. "Kerala, India".
  final String locationLine;

  /// Cities (including alternate spellings) the candidate is open to working in.
  final List<String> targetCities;
  final String summary;
  final List<String> aboutMeParas;
  final List<String> keyAchievements;
  final String email;
  final String phone;
  final String linkedin;
  final String github;

  /// Site-relative path of the resume PDF, served from `web/`. Its file name is
  /// what visitors get when they save it; the short `/resume.pdf` link
  /// redirects here (see `web/404.html`).
  final String resumePath;

  const Profile({
    required this.name,
    required this.title,
    required this.availability,
    required this.tagline,
    required this.designation,
    required this.locationLine,
    required this.targetCities,
    required this.summary,
    required this.aboutMeParas,
    required this.keyAchievements,
    required this.email,
    required this.phone,
    required this.linkedin,
    required this.github,
    required this.resumePath,
  });

  /// Absolute URL of the resume on whichever host is serving the site
  /// (production, a preview or localhost).
  String get resumeUrl => Uri.base.resolve(resumePath).toString();

  /// Phone number without whitespace, suitable for `tel:` links.
  String get phoneDialable => phone.replaceAll(RegExp(r'\s+'), '');
}
