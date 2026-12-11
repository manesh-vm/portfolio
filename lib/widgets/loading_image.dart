import 'package:flutter/material.dart';

/// Asset image that shows a softly pulsing placeholder until the first frame
/// is decoded, then fades in. Drop-in for the common [Image.asset] arguments.
class LoadingImage extends StatelessWidget {
  const LoadingImage(
    this.asset, {
    super.key,
    this.fit,
    this.alignment = Alignment.center,
    this.cacheWidth,
    this.semanticLabel,
    this.excludeFromSemantics = false,
    this.placeholder = const Color(0xFFE6E8F5),
    this.errorBuilder,
  });

  final String asset;
  final BoxFit? fit;
  final AlignmentGeometry alignment;
  final int? cacheWidth;
  final String? semanticLabel;
  final bool excludeFromSemantics;
  final Color placeholder;
  final ImageErrorWidgetBuilder? errorBuilder;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      fit: fit,
      alignment: alignment,
      cacheWidth: cacheWidth,
      semanticLabel: semanticLabel,
      excludeFromSemantics: excludeFromSemantics,
      errorBuilder: errorBuilder,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        return Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: _Pulse(color: placeholder, visible: frame == null),
              ),
            ),
            AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOut,
              child: child,
            ),
          ],
        );
      },
    );
  }
}

class _Pulse extends StatefulWidget {
  const _Pulse({required this.color, required this.visible});

  final Color color;
  final bool visible;

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  // Pulses a few times then rests, so a slow or failed load never animates forever.
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))
    ..repeat(reverse: true, count: 6);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: widget.visible ? 1 : 0,
      duration: const Duration(milliseconds: 350),
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) =>
            ColoredBox(color: Color.lerp(widget.color, Colors.white, 0.55 * Curves.easeInOut.transform(_c.value))!),
      ),
    );
  }
}
