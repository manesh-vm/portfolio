import 'package:flutter/material.dart';
import 'package:portfolio/theme/web_style.dart';

/// Outlined pill call-to-action.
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
        foregroundColor: WebColors.ink,
        padding: EdgeInsets.symmetric(horizontal: 28, vertical: expanded ? 16 : 20),
        minimumSize: expanded ? const Size.fromHeight(54) : null,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      icon: Icon(icon, size: 20),
      label: Text(label),
    );
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
