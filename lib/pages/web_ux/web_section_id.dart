import 'package:flutter/material.dart';

/// Scroll targets on the single-page web layout.
enum WebSectionId {
  home,
  about(label: 'About', icon: Icons.person),
  projects(label: 'Work', icon: Icons.code),
  experience(label: 'Experience', icon: Icons.work),
  skills,
  contact(label: 'Contact', icon: Icons.mail);

  const WebSectionId({this.label, this.icon});

  /// Nav label; null for sections not listed in the nav bar / drawer.
  final String? label;
  final IconData? icon;

  /// Sections shown in the app bar and drawer, in order.
  static List<WebSectionId> get navItems => values.where((s) => s.label != null).toList();
}

/// Callback used by nav widgets to scroll to a section.
typedef OnNavigateToSection = void Function(WebSectionId section);
