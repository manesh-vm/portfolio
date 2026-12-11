import 'package:flutter/material.dart';
import 'package:portfolio/theme/app_colors.dart';

/// Large outlined call-to-action used in the "Get In Touch" section.
class ContactButton extends StatelessWidget {
  const ContactButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.expanded = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  /// Full-width, taller variant used on phones.
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final button = OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.accent,
        side: const BorderSide(color: AppColors.accent, width: 1.5),
        padding: EdgeInsets.symmetric(horizontal: 30, vertical: expanded ? 16 : 20),
        minimumSize: expanded ? const Size.fromHeight(52) : null,
        textStyle: const TextStyle(fontSize: 16),
      ),
      icon: Icon(icon),
      label: Text(label),
    );
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
