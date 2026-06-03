import 'package:flutter/material.dart';

class GlowCursorOverlay extends StatefulWidget {
  final Widget child;
  final double size;

  /// Default is 24. Try 16 for small, 40 for large, 64 for extra large.
  const GlowCursorOverlay({super.key, required this.child, this.size = 64});

  @override
  State<GlowCursorOverlay> createState() => _GlowCursorOverlayState();
}

class _GlowCursorOverlayState extends State<GlowCursorOverlay> {
  Offset _position = Offset.zero;
  bool _visible = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final half = widget.size / 2;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerMove: (e) {
        setState(() {
          _position = e.position;
          _visible = true;
        });
      },
      onPointerDown: (_) => setState(() => _isPressed = true),
      onPointerUp: (_) => setState(() => _isPressed = false),
      onPointerHover: (e) {
        setState(() {
          _position = e.position;
          _visible = true;
        });
      },
      child: Stack(
        alignment: Alignment.topLeft,
        children: [
          widget.child,

          if (_visible)
            Positioned(
              left: _position.dx - half,
              top: _position.dy - half,
              child: IgnorePointer(
                child: CustomPaint(
                  size: Size(widget.size, widget.size),
                  painter: _GlowCursorPainter(
                    isPressed: _isPressed,
                    scale: widget.size / 24, // 24 is the base size
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GlowCursorPainter extends CustomPainter {
  final bool isPressed;
  final double scale;

  _GlowCursorPainter({this.isPressed = false, this.scale = 1.0});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Layer 1: Outer haze
    final outerGlow = Paint()
      ..color = const Color(
        0xFF4488FF,
      ).withValues(alpha: isPressed ? 0.08 : 0.04)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    canvas.drawCircle(center, 18 * scale, outerGlow);

    // Layer 2: Mid ring
    final midGlow = Paint()
      ..color = const Color(
        0xFF6699FF,
      ).withValues(alpha: isPressed ? 0.25 : 0.12)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(center, 10 * scale, midGlow);

    // Layer 3: Inner bright halo
    final innerGlow = Paint()
      ..color = const Color(0xFF88BBFF).withValues(alpha: isPressed ? 0.5 : 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(center, 5 * scale, innerGlow);

    // Layer 4: Solid white core
    final core = Paint()
      ..color = Colors.white.withValues(alpha: isPressed ? 1.0 : 0.85);
    canvas.drawCircle(center, 2 * scale, core);

    // Layer 5: Hot pinpoint
    final pinpoint = Paint()
      ..color = const Color(
        0xFFFFFFFF,
      ).withValues(alpha: isPressed ? 1.0 : 0.95);
    canvas.drawCircle(center, 1 * scale, pinpoint);
  }

  @override
  bool shouldRepaint(covariant _GlowCursorPainter oldDelegate) {
    return oldDelegate.isPressed != isPressed || oldDelegate.scale != scale;
  }
}
