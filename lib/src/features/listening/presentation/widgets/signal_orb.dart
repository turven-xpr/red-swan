import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Smooth breathing fluid orb inspired by React Bits `SignalOrb`.
///
/// Renders layered pulsing radial gradients, orbiting caustic highlights, and
/// a crisp inner sheen inside a circular frame.
class SignalOrb extends StatefulWidget {
  const SignalOrb({
    super.key,
    this.size = 38,
    this.color = const Color(0xFFF43F5E),
    this.highlight = const Color(0xFF7EFFE4),
    this.speed = 1.0,
    this.paused = false,
  });

  final double size;
  final Color color;
  final Color highlight;
  final double speed;
  final bool paused;

  @override
  State<SignalOrb> createState() => _SignalOrbState();
}

class _SignalOrbState extends State<SignalOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    final ms = (3600 / widget.speed.clamp(0.2, 4.0)).round();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: ms),
    );
    if (!widget.paused) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant SignalOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.paused != oldWidget.paused) {
      if (widget.paused) {
        _controller.stop();
      } else {
        _controller.repeat();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _SignalOrbPainter(
              t: _controller.value,
              color: widget.color,
              highlight: widget.highlight,
            ),
          );
        },
      ),
    );
  }
}

class _SignalOrbPainter extends CustomPainter {
  _SignalOrbPainter({
    required this.t,
    required this.color,
    required this.highlight,
  });

  final double t;
  final Color color;
  final Color highlight;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    final phase = t * math.pi * 2;

    // 1. Subtle outer ambient halo
    final haloRadius = radius * (1.02 + 0.08 * math.sin(phase));
    canvas.drawCircle(
      center,
      haloRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: 0.32),
            highlight.withValues(alpha: 0.14),
            Colors.transparent,
          ],
          stops: const [0.4, 0.78, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: haloRadius)),
    );

    // Clip inner fluid layers to crisp orb circle
    final clipPath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius * 0.88));
    canvas.save();
    canvas.clipPath(clipPath);

    final innerR = radius * 0.88;

    // 2. Deep base gradient
    canvas.drawCircle(
      center,
      innerR,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.25, -0.35),
          radius: 1.15,
          colors: [
            highlight.withValues(alpha: 0.92),
            color,
            Color.lerp(color, const Color(0xFF1A0B14), 0.55)!,
          ],
          stops: const [0.0, 0.56, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: innerR)),
    );

    // 3. Orbiting primary lobe
    final lobe1 = center +
        Offset(
          math.cos(phase) * innerR * 0.28,
          math.sin(phase) * innerR * 0.24,
        );
    canvas.drawCircle(
      lobe1,
      innerR * 0.78,
      Paint()
        ..shader = RadialGradient(
          colors: [
            highlight.withValues(alpha: 0.78),
            highlight.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: lobe1, radius: innerR * 0.78))
        ..blendMode = BlendMode.screen,
    );

    // 4. Counter-orbiting rose pulse lobe
    final lobe2 = center +
        Offset(
          math.cos(-phase + 1.8) * innerR * 0.30,
          math.sin(-phase + 1.8) * innerR * 0.30,
        );
    canvas.drawCircle(
      lobe2,
      innerR * 0.72,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: 0.85),
            color.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: lobe2, radius: innerR * 0.72))
        ..blendMode = BlendMode.softLight,
    );

    // 5. Crisp specular sheen near top-left
    final sheenCenter = center + Offset(-innerR * 0.28, -innerR * 0.30);
    canvas.drawCircle(
      sheenCenter,
      innerR * 0.38,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.55),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(
          Rect.fromCircle(center: sheenCenter, radius: innerR * 0.38),
        ),
    );

    canvas.restore();

    // 6. Subtle glass rim highlight
    canvas.drawCircle(
      center,
      innerR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.8, size.width * 0.025)
        ..color = Colors.white.withValues(alpha: 0.35),
    );
  }

  @override
  bool shouldRepaint(covariant _SignalOrbPainter oldDelegate) {
    return oldDelegate.t != t ||
        oldDelegate.color != color ||
        oldDelegate.highlight != highlight;
  }
}
