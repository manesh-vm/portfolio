import 'package:flutter/material.dart';

/// Round white shutter button.
class ShutterButton extends StatelessWidget {
  const ShutterButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Take picture',
      child: InkWell(
        onTap: onPressed,
        borderRadius: .circular(50),
        child: Container(
          height: 80,
          width: 80,
          decoration: BoxDecoration(
            shape: .circle,
            border: .all(color: Colors.white, width: 4),
          ),
          padding: const EdgeInsets.all(4),
          child: const DecoratedBox(
            decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}

/// Switches between front and back cameras; disabled with a single camera.
class CameraSwitchButton extends StatelessWidget {
  const CameraSwitchButton({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return _CircleButton(
      tooltip: 'Switch camera',
      onTap: onPressed,
      child: Icon(Icons.cameraswitch, color: onPressed != null ? Colors.white : Colors.white24, size: 28),
    );
  }
}

/// Shows the latest photo; opens it in the gallery viewer.
class LastPhotoButton extends StatelessWidget {
  const LastPhotoButton({super.key, required this.lastPhotoUrl, required this.onPressed});

  final String? lastPhotoUrl;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final url = lastPhotoUrl;

    return _CircleButton(
      tooltip: 'Open last photo',
      onTap: url == null ? null : onPressed,
      child: url == null
          ? const Icon(Icons.photo_library, color: Colors.white38, size: 24)
          : ClipRRect(
              borderRadius: .circular(50),
              child: Image.network(url, fit: BoxFit.cover),
            ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.tooltip, required this.onTap, required this.child});

  final String tooltip;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: .circular(50),
        onTap: onTap,
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: .circle,
            border: Border.all(color: Colors.white38, width: 1),
          ),
          child: child,
        ),
      ),
    );
  }
}
