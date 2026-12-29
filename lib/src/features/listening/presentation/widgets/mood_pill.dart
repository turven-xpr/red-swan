import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';

import '../../../../core/theme/design_system.dart';

/// Halftone dot-field motion pattern for [MoodPill].
enum MoodMotion { tide, ripple, rain }

/// Pill-shaped audio card inspired by the React `MoodPill` component.
///
/// Features a circular play/pause button on the left, a gradient-colored
/// halftone dot field on the right 60%, a soft-backed title & subtitle with
/// three mini equalizer bars, and a subtle press scale.
class MoodPill extends StatefulWidget {
  const MoodPill({
    super.key,
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.onTap,
    this.mood = MoodMotion.tide,
    this.playing = false,
    this.speed = 1.0,
    this.hasCaptions = false,
    this.listened = false,
    this.isDownloaded = false,
    this.isDownloading = false,
    this.onDownloadTap,
  });

  final String title;
  final String subtitle;
  final (Color, Color) colors;
  final VoidCallback onTap;
  final MoodMotion mood;
  final bool playing;
  final double speed;
  final bool hasCaptions;
  final bool listened;
  final bool isDownloaded;
  final bool isDownloading;
  final VoidCallback? onDownloadTap;

  @override
  State<MoodPill> createState() => _MoodPillState();
}

class _MoodPillState extends State<MoodPill>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  bool _pressed = false;
  double _time = 1.7;

  @override
  void initState() {
    super.initState();
    if (widget.playing) {
      _startAnimation();
    }
  }

  @override
  void didUpdateWidget(covariant MoodPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.playing && !oldWidget.playing) {
      _startAnimation();
    } else if (!widget.playing && oldWidget.playing) {
      _stopAnimation();
    }
  }

  void _startAnimation() {
    _controller ??= AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..addListener(() {
        setState(() {
          _time = 1.7 + (_controller!.value * 60.0 * widget.speed);
        });
      });
    _controller!.repeat();
  }

  void _stopAnimation() {
    _controller?.stop();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DS.isDark(context);
    final surface = DS.surface(context);
    final fg = DS.textPrimary(context);
    final muted = DS.textSecondary(context);

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: Container(
          height: 66,
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: widget.listened
                  ? DS.primary
                  : widget.playing
                      ? widget.colors.$1.withValues(alpha: 0.55)
                      : DS.border(context),
              width: (widget.listened || widget.playing) ? 1.6 : 1.0,
            ),
            boxShadow: isDark
                ? const []
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              // Right-side halftone dot field (62% width)
              Align(
                alignment: Alignment.centerRight,
                child: FractionallySizedBox(
                  widthFactor: 0.62,
                  heightFactor: 1.0,
                  child: CustomPaint(
                    painter: _MoodDotFieldPainter(
                      fromColor: widget.colors.$1,
                      toColor: widget.colors.$2,
                      mood: widget.mood,
                      time: _time,
                      playing: widget.playing,
                    ),
                  ),
                ),
              ),

              // Foreground content: circular play button + soft-backed text
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.only(left: 9, right: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                    // Circular play/pause button
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: fg,
                      ),
                      child: Center(
                        child: Transform.translate(
                          offset: widget.playing
                              ? Offset.zero
                              : const Offset(1.0, 0),
                          child: Icon(
                            widget.playing
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            size: 24,
                            color: surface,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 11),

                    // Soft backing for readable text over dots
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: surface.withValues(alpha: 0.78),
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: [
                              BoxShadow(
                                color: surface.withValues(alpha: 0.78),
                                blurRadius: 10,
                                spreadRadius: 3,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DS.subheading(context).copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.2,
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (widget.hasCaptions) ...[
                                    const Icon(
                                      LucideIcons.captions,
                                      size: 11,
                                      color: DS.success,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      'CC',
                                      style: DS.label(context, color: DS.success)
                                          .copyWith(fontSize: 9.5),
                                    ),
                                    if (widget.subtitle.isNotEmpty)
                                      const SizedBox(width: 6),
                                  ],
                                  if (widget.subtitle.isNotEmpty)
                                    Flexible(
                                      child: Text(
                                        widget.subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: DS.caption(context, color: muted)
                                            .copyWith(fontSize: 11),
                                      ),
                                    ),
                                  const SizedBox(width: 7),
                                  _MiniEqBars(
                                    color: fg,
                                    playing: widget.playing,
                                    time: _time,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (widget.onDownloadTap != null) ...[
                      const SizedBox(width: 8),
                      _DownloadPillButton(
                        isDownloaded: widget.isDownloaded,
                        isDownloading: widget.isDownloading,
                        onTap: widget.onDownloadTap!,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DownloadPillButton extends StatelessWidget {
  const _DownloadPillButton({
    required this.isDownloaded,
    required this.isDownloading,
    required this.onTap,
  });

  final bool isDownloaded;
  final bool isDownloading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final surface = DS.surface(context);
    final fg = DS.textPrimary(context);

    return Material(
      color: surface.withValues(alpha: 0.90),
      shape: CircleBorder(
        side: BorderSide(
          color: isDownloaded
              ? DS.success.withValues(alpha: 0.45)
              : DS.border(context),
          width: 1,
        ),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: isDownloading ? null : onTap,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Center(
            child: isDownloading
                ? SizedBox(
                    width: 15,
                    height: 15,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: DS.primary,
                    ),
                  )
                : Icon(
                    isDownloaded
                        ? LucideIcons.circleCheck
                        : LucideIcons.download,
                    size: 16,
                    color: isDownloaded ? DS.success : fg,
                  ),
          ),
        ),
      ),
    );
  }
}

class _MiniEqBars extends StatelessWidget {
  const _MiniEqBars({
    required this.color,
    required this.playing,
    required this.time,
  });

  final Color color;
  final bool playing;
  final double time;

  @override
  Widget build(BuildContext context) {
    const speeds = [5.5, 4.1, 4.8];
    const phases = [0.0, 1.3, 2.5];

    return SizedBox(
      height: 11,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            Container(
              width: 2,
              height: playing
                  ? 11 *
                      (0.25 +
                          0.75 *
                              (0.5 +
                                  0.5 * math.sin(time * speeds[i] + phases[i])))
                  : 3.0,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MoodDotFieldPainter extends CustomPainter {
  _MoodDotFieldPainter({
    required this.fromColor,
    required this.toColor,
    required this.mood,
    required this.time,
    required this.playing,
  });

  final Color fromColor;
  final Color toColor;
  final MoodMotion mood;
  final double time;
  final bool playing;

  static const double _gap = 7.0;

  double _field(double x, double y, double t, double w, double h) {
    switch (mood) {
      case MoodMotion.tide:
        return 0.5 +
            0.5 *
                math.sin(
                  x * 0.045 + math.sin(y * 0.09 + t * 0.7) * 1.8 - t * 1.6,
                );
      case MoodMotion.ripple:
        final dx = x - w * 0.82;
        final dy = y - h / 2;
        final dist = math.sqrt(dx * dx + dy * dy);
        return 0.5 + 0.5 * math.sin(dist * 0.16 - t * 4.0);
      case MoodMotion.rain:
        final offset = (math.sin(x * 12.9898) * 43758.5453).abs() % 1.0;
        final head = ((t * 0.7 + offset) % 1.0) * h * 1.6;
        final tail = head - y;
        return (tail >= 0 && tail < h) ? 1.0 - tail / h : 0.2;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w <= 0 || h <= 0) return;

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [fromColor, toColor],
      ).createShader(Offset.zero & size);

    final scaleFactor = playing ? 1.0 : 0.65;

    for (double x = _gap / 2; x < w; x += _gap) {
      final xRatio = x / w;
      for (double y = _gap / 2; y < h; y += _gap) {
        final f = _field(x, y, time, w, h);
        final r = (0.5 + f * f * 3.0) * xRatio * scaleFactor;
        if (r > 0.15) {
          canvas.drawCircle(Offset(x, y), r, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MoodDotFieldPainter oldDelegate) {
    return oldDelegate.time != time ||
        oldDelegate.playing != playing ||
        oldDelegate.mood != mood ||
        oldDelegate.fromColor != fromColor ||
        oldDelegate.toColor != toColor;
  }
}
