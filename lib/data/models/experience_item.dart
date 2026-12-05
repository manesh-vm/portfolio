/// A single role in the work-experience timeline.
class ExperienceItem {
  final String title;
  final String company;
  final String logo;
  final String duration;
  final List<String> highlights;

  const ExperienceItem({
    required this.title,
    required this.company,
    required this.logo,
    required this.duration,
    required this.highlights,
  });
}
