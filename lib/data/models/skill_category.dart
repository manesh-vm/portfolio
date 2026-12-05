/// A titled group of skills (e.g. "Architecture & State Management").
class SkillCategory {
  final String title;
  final List<Skill> skills;

  const SkillCategory({required this.title, required this.skills});
}

/// A single skill, optionally with an icon asset.
class Skill {
  final String label;
  final String? assetPng;

  const Skill({required this.label, this.assetPng});
}
