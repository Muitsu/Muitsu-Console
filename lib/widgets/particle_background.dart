import 'dart:math';
import 'package:flutter/material.dart';

class ParticleData {
  double x, y;
  double size;
  double baseOpacity;
  double opacity;
  double speedX, speedY;
  double twinkleSpeed;
  double twinklePhase;

  ParticleData({
    required this.x,
    required this.y,
    required this.size,
    required this.baseOpacity,
    this.opacity = 0,
    required this.speedX,
    required this.speedY,
    required this.twinkleSpeed,
    required this.twinklePhase,
  });
}

class ParticleBackground extends StatefulWidget {
  final int particleCount;
  final Color particleColor;
  final double minSize;
  final double maxSize;
  final double minSpeed;
  final double maxSpeed;

  const ParticleBackground({
    super.key,
    this.particleCount = 150,
    this.particleColor = Colors.white,
    this.minSize = 0.5,
    this.maxSize = 2.5,
    this.minSpeed = 0.1,
    this.maxSpeed = 0.5,
  });

  @override
  State<ParticleBackground> createState() => _ParticleBackgroundState();
}

class _ParticleBackgroundState extends State<ParticleBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<ParticleData> _particles = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();

    _initParticles();
  }

  void _initParticles() {
    _particles.clear();
    for (int i = 0; i < widget.particleCount; i++) {
      final angle = _random.nextDouble() * 2 * pi;
      final speed =
          widget.minSpeed +
          _random.nextDouble() * (widget.maxSpeed - widget.minSpeed);
      _particles.add(
        ParticleData(
          x: _random.nextDouble(),
          y: _random.nextDouble(),
          size:
              widget.minSize +
              _random.nextDouble() * (widget.maxSize - widget.minSize),
          baseOpacity: 0.05 + _random.nextDouble() * 0.6,
          opacity: 0,
          speedX: cos(angle) * speed,
          speedY: sin(angle) * speed,
          twinkleSpeed: 0.5 + _random.nextDouble() * 2.0,
          twinklePhase: _random.nextDouble() * 2 * pi,
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value * 2 * pi;
        for (final p in _particles) {
          p.x += p.speedX * 0.001;
          p.y += p.speedY * 0.001;
          if (p.x < -0.05) p.x = 1.05;
          if (p.x > 1.05) p.x = -0.05;
          if (p.y < -0.05) p.y = 1.05;
          if (p.y > 1.05) p.y = -0.05;
          p.opacity =
              p.baseOpacity *
              (0.5 + 0.5 * sin(t * p.twinkleSpeed + p.twinklePhase));
        }
        return CustomPaint(
          painter: _ParticlePainter(
            particles: _particles,
            color: widget.particleColor,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final List<ParticleData> particles;
  final Color color;

  _ParticlePainter({required this.particles, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      if (p.opacity < 0.01) continue;
      final paint = Paint()
        ..color = color.withValues(alpha: p.opacity.clamp(0.0, 1.0))
        ..style = PaintingStyle.fill;
      final px = p.x * size.width;
      final py = p.y * size.height;
      canvas.drawCircle(Offset(px, py), p.size, paint);

      // Glow effect for brighter particles
      if (p.opacity > 0.3 && p.size > 1.5) {
        final glowPaint = Paint()
          ..color = color.withValues(alpha: p.opacity * 0.15)
          ..style = PaintingStyle.fill
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
        canvas.drawCircle(Offset(px, py), p.size * 3, glowPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) => true;
}
