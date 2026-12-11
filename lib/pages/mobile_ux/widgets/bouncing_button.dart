import 'package:flutter/material.dart';
import 'package:simple_ripple_animation/simple_ripple_animation.dart';

class BouncingButton extends StatefulWidget {
  final String icon;
  final String name;
  final VoidCallback onTap;
  final bool showRipple;

  const BouncingButton({
    required this.icon,
    required this.name,
    super.key,
    required this.onTap,
    this.showRipple = false,
  });

  @override
  State<BouncingButton> createState() => _BouncingButtonState();
}

class _BouncingButtonState extends State<BouncingButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  // Defines the scale animation: goes down to 0.8, then back to 1.0
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    // 1. Initialize the AnimationController
    _controller = AnimationController(
      duration: const Duration(milliseconds: 160),
      reverseDuration: const Duration(milliseconds: 450),
      vsync: this,
    );

    // 2. Define the Tween for scaling (1.0 -> 0.8)
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.88,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut, reverseCurve: Curves.elasticOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // 3. Trigger the animation forward (scale down)
  void _onTapDown(TapDownDetails details) {
    _controller.forward();
  }

  // 4. Trigger the animation reverse (scale back up)
  void _onTapUp(TapUpDetails details) {
    _controller.reverse();

    widget.onTap();
  }

  // 5. Handle tap cancellation (e.g., if the user drags off)
  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // Use the down/up handlers to manage the bounce animation
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,

      // 6. Apply the animation using ScaleTransition
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildIcon(),
            const SizedBox(height: 6),
            Text(
              widget.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                shadows: [Shadow(color: Colors.black54, blurRadius: 6)],
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon() {
    Widget child = ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        decoration: ShapeDecoration(
          color: Colors.white,
          shape: ContinuousRectangleBorder(borderRadius: BorderRadius.circular(34)),
          shadows: [BoxShadow(color: Colors.black.withValues(alpha: 0.22), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Container(
          padding: const .all(11),
          child: Image.asset(
            widget.icon,
            height: 30,
            width: 30,
            errorBuilder: (_, _, _) => const SizedBox.square(dimension: 30, child: Icon(Icons.apps_rounded)),
          ),
        ),
      ),
    );
    if (!widget.showRipple) return child;
    return RippleAnimation(
      color: Colors.teal,
      delay: const Duration(milliseconds: 0),
      repeat: true,
      minRadius: 10,
      maxRadius: 60,
      ripplesCount: 4,
      duration: const Duration(milliseconds: 6 * 300),
      child: child,
    );
  }
}
