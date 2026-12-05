import 'package:flutter/material.dart';
import 'package:portfolio/theme/app_colors.dart';

/// Large outlined call-to-action used in the "Get In Touch" section.
class ContactButton extends StatelessWidget {
  const ContactButton({super.key, required this.icon, required this.label, required this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.accent,
        side: const BorderSide(color: AppColors.accent, width: 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
        textStyle: const TextStyle(fontSize: 16),
      ),
      icon: Icon(icon),
      label: Text(label),
    );
  }
}
