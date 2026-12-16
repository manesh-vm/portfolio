import 'package:flutter/material.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/network_photo.dart';

const Color _chip = Color(0xFF2B2B2B);

/// Big solid white shutter button, as in One UI.
class ShutterButton extends StatefulWidget {
  const ShutterButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<ShutterButton> createState() => _ShutterButtonState();
}

class _ShutterButtonState extends State<ShutterButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Take picture',
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _down ? 0.9 : 1,
          duration: const Duration(milliseconds: 90),
          child: Container(
            height: 66,
            width: 66,
            decoration: const BoxDecoration(color: Color(0xFFFAFAF7), shape: BoxShape.circle),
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
    return Semantics(
      button: true,
      label: 'Switch camera',
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Container(
          width: 46,
          height: 46,
          decoration: const BoxDecoration(color: _chip, shape: BoxShape.circle),
          child: Icon(
            Icons.flip_camera_ios_outlined,
            color: onPressed != null ? Colors.white : Colors.white24,
            size: 22,
          ),
        ),
      ),
    );
  }
}

/// Round preview of the latest photo; opens it in the gallery viewer.
class LastPhotoButton extends StatelessWidget {
  const LastPhotoButton({super.key, required this.lastPhotoUrl, required this.onPressed});

  final String? lastPhotoUrl;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final url = lastPhotoUrl;
    return Semantics(
      button: true,
      label: 'Open last photo',
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: url == null ? null : onPressed,
        child: Container(
          width: 46,
          height: 46,
          decoration: const BoxDecoration(color: _chip, shape: BoxShape.circle),
          clipBehavior: Clip.antiAlias,
          child: url == null ? null : NetworkPhoto(url: url),
        ),
      ),
    );
  }
}

/// Rule-of-thirds grid over the viewfinder.
class ViewfinderGrid extends StatelessWidget {
  const ViewfinderGrid({super.key});

  @override
  Widget build(BuildContext context) => const IgnorePointer(
    child: CustomPaint(painter: _GridPainter(), size: Size.infinite),
  );
}

class _GridPainter extends CustomPainter {
  const _GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..strokeWidth = 0.8;
    for (var i = 1; i < 3; i++) {
      canvas.drawLine(Offset(size.width * i / 3, 0), Offset(size.width * i / 3, size.height), paint);
      canvas.drawLine(Offset(0, size.height * i / 3), Offset(size.width, size.height * i / 3), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) => false;
}

/// Thin ring with a plus that shows where focus was set.
class FocusRing extends StatelessWidget {
  const FocusRing({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: 64, height: 64, child: CustomPaint(painter: _FocusPainter()));
  }
}

class _FocusPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    final c = size.center(Offset.zero);
    canvas.drawCircle(c, size.width * 0.38, paint);
    canvas.drawLine(c.translate(-4, 0), c.translate(4, 0), paint);
    canvas.drawLine(c.translate(0, -4), c.translate(0, 4), paint);
    canvas.drawLine(Offset(0, c.dy), Offset(size.width * 0.12, c.dy), paint);
    canvas.drawLine(Offset(size.width, c.dy), Offset(size.width * 0.88, c.dy), paint);
  }

  @override
  bool shouldRepaint(_FocusPainter oldDelegate) => false;
}

/// Pill of zoom steps (.6, 1x, 2, 3, 10) with the current one highlighted.
class ZoomPill extends StatelessWidget {
  const ZoomPill({super.key, required this.stops, required this.selected, required this.onSelected});

  final List<double> stops;
  final int selected;
  final ValueChanged<int> onSelected;

  static String label(double value, {required bool active}) {
    final text = value < 1 ? '.${(value * 10).round()}' : '${value.round()}';
    return active ? '$text×' : text;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: _chip, borderRadius: BorderRadius.circular(40)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < stops.length; i++)
            Semantics(
              button: true,
              selected: i == selected,
              label: 'Zoom ${stops[i]}x',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelected(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  constraints: const BoxConstraints(minWidth: 32),
                  height: 28,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                  decoration: BoxDecoration(
                    color: i == selected ? const Color(0xFF5A5A5A) : Colors.transparent,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: ExcludeSemantics(
                    child: Text(
                      label(stops[i], active: i == selected),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: i == selected ? 13 : 12,
                        fontWeight: FontWeight.w700,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Small round button with four dots (the camera's extra options).
class DotsButton extends StatelessWidget {
  const DotsButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    Widget dot() => Container(
      width: 4.5,
      height: 4.5,
      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
    );
    return Tooltip(
      message: 'More options',
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(color: _chip, shape: BoxShape.circle),
          child: Center(
            child: SizedBox(
              width: 14,
              height: 14,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [dot(), dot()]),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [dot(), dot()]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// PHOTO / VIDEO / NIGHT / MORE, with PHOTO centered and the labels on the right cut off at the edge.
class ModeSelector extends StatelessWidget {
  const ModeSelector({super.key, required this.onOther});

  final ValueChanged<String> onOther;

  @override
  Widget build(BuildContext context) {
    Widget mode(String name, {bool active = false}) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: active ? null : () => onOther(name),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            name,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              color: active ? Colors.white : const Color(0xFF8E8E8E),
              fontSize: 13,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 28,
      child: Row(
        children: [
          const Spacer(),
          mode('PHOTO', active: true),
          Expanded(
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.centerLeft,
                maxWidth: double.infinity,
                child: Row(mainAxisSize: MainAxisSize.min, children: [mode('VIDEO'), mode('NIGHT'), mode('MORE')]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Icon (or text) button of the top bar.
class TopBarButton extends StatelessWidget {
  const TopBarButton({super.key, required this.tooltip, required this.onPressed, this.icon, this.text});

  final String tooltip;
  final VoidCallback onPressed;
  final IconData? icon;
  final String? text;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: text != null
              ? Text(
                  text!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    decoration: TextDecoration.none,
                  ),
                )
              : Icon(icon, color: Colors.white, size: 19),
        ),
      ),
    );
  }
}
