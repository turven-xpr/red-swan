import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Interactive physical page-curl widget ported from the perpendicular-bisector
/// fold geometry of `BookCardDemo`.
///
/// Drag horizontally from the right to peel the current page forward, or from
/// the left to curl the previous page back. Includes dynamic cast shadows on
/// both the revealed page underneath and the folded underside flap, plus a
/// subtle corner-peek hint on first mount.
class PageCurlView extends StatefulWidget {
  const PageCurlView({
    super.key,
    required this.itemCount,
    required this.currentPage,
    required this.itemBuilder,
    required this.onPageChanged,
    this.paperColor = Colors.white,
    this.flapColor = const Color(0xFFF3EFE6),
    this.onTap,
    this.showHint = true,
  });

  final int itemCount;
  final int currentPage;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final ValueChanged<int> onPageChanged;
  final Color paperColor;
  final Color flapColor;
  final VoidCallback? onTap;
  final bool showHint;

  @override
  State<PageCurlView> createState() => _PageCurlViewState();
}

class _PageCurlViewState extends State<PageCurlView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  /// Normalized corner position in `(w, h)` space where:
  /// - `(w, h)` = flat closed page (no curl)
  /// - `(-w, h)` = completely turned to reveal the next page
  Offset? _corner;
  Offset? _animStart;
  Offset? _animEnd;
  bool _animCompleteTurn = false;
  bool _animForward = true;

  bool _dragging = false;
  bool _dragForward = true;
  Offset _dragStartGlobal = Offset.zero;
  Size _lastSize = Size.zero;
  bool _hintScheduled = false;
  bool _interacted = false;

  static const Duration _turnDuration = Duration(milliseconds: 580);
  static const Cubic _turnCurve = Cubic(0.3, 0.1, 0.2, 1.0);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _turnDuration)
      ..addListener(_onTick)
      ..addStatusListener(_onAnimStatus);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTick);
    _controller.removeStatusListener(_onAnimStatus);
    _controller.dispose();
    super.dispose();
  }

  void _scheduleHintIfNeeded() {
    if (!widget.showHint ||
        _hintScheduled ||
        _interacted ||
        widget.itemCount < 2 ||
        widget.currentPage >= widget.itemCount - 1) {
      return;
    }
    _hintScheduled = true;
    Future<void>.delayed(const Duration(milliseconds: 650), () {
      if (!mounted || _interacted || _dragging || _controller.isAnimating) {
        return;
      }
      final w = _lastSize.width;
      final h = _lastSize.height;
      if (w <= 0 || h <= 0) return;

      _animForward = true;
      _animCompleteTurn = false;
      _animStart = Offset(w, h);
      _animEnd = Offset(w - 58, h - 42);
      _controller.duration = const Duration(milliseconds: 420);
      _controller.forward(from: 0).then((_) {
        if (!mounted || _interacted || _dragging) return;
        Future<void>.delayed(const Duration(milliseconds: 220), () {
          if (!mounted || _interacted || _dragging) return;
          _animStart = Offset(w - 58, h - 42);
          _animEnd = Offset(w, h);
          _controller.duration = const Duration(milliseconds: 420);
          _controller.forward(from: 0);
        });
      });
    });
  }

  void _onTick() {
    final start = _animStart;
    final end = _animEnd;
    if (start == null || end == null) return;
    final t = _turnCurve.transform(_controller.value);
    final nextX = start.dx + (end.dx - start.dx) * t;
    final baseY = start.dy + (end.dy - start.dy) * t;
    // Slight arc lift when completing a turn so the curl looks organic.
    final lift = _animCompleteTurn
        ? math.sin(t * math.pi) * (_lastSize.height * 0.14)
        : 0.0;
    setState(() {
      _corner = Offset(nextX, baseY - lift);
    });
  }

  void _onAnimStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    if (_animCompleteTurn) {
      final targetPage = _animForward
          ? (widget.currentPage + 1).clamp(0, widget.itemCount - 1)
          : (widget.currentPage - 1).clamp(0, widget.itemCount - 1);
      setState(() {
        _corner = null;
        _animStart = null;
        _animEnd = null;
        _animCompleteTurn = false;
      });
      if (targetPage != widget.currentPage) {
        widget.onPageChanged(targetPage);
      }
    } else if (_animEnd != null && (_animEnd!.dx - _lastSize.width).abs() < 1) {
      setState(() {
        _corner = null;
        _animStart = null;
        _animEnd = null;
      });
    }
  }

  void _onHorizontalDragStart(DragStartDetails details) {
    _interacted = true;
    _controller.stop();
    final w = _lastSize.width;
    final h = _lastSize.height;
    if (w <= 0 || h <= 0) return;

    _dragStartGlobal = details.globalPosition;
    // Decide direction from touch position: left third turns back if possible.
    final startFromLeft = details.localPosition.dx < w * 0.35;
    if (startFromLeft && widget.currentPage > 0) {
      _dragForward = false;
      _dragging = true;
      setState(() => _corner = Offset(-w, h));
    } else if (widget.currentPage < widget.itemCount - 1) {
      _dragForward = true;
      _dragging = true;
      setState(() => _corner = Offset(w, h));
    } else {
      _dragging = false;
    }
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    if (!_dragging) return;
    final w = _lastSize.width;
    final h = _lastSize.height;
    if (w <= 0 || h <= 0) return;

    final delta = details.globalPosition - _dragStartGlobal;
    final rawX = _dragForward ? (w + delta.dx * 1.35) : (-w + delta.dx * 1.35);
    // Gentle vertical lift as user drags sideways.
    final progress = _dragForward
        ? ((w - rawX) / (2 * w)).clamp(0.0, 1.0)
        : ((rawX + w) / (2 * w)).clamp(0.0, 1.0);
    final rawY = (h + delta.dy * 0.55 - math.sin(progress * math.pi) * 28)
        .clamp(h * 0.45, h);

    setState(() {
      _corner = _constrain(rawX, rawY, w, h);
    });
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    if (!_dragging) return;
    _dragging = false;
    final w = _lastSize.width;
    final h = _lastSize.height;
    final current = _corner ?? Offset(w, h);
    final vx = details.velocity.pixelsPerSecond.dx;

    final shouldComplete = _dragForward
        ? (current.dx < w * 0.42 || vx < -320)
        : (current.dx > -w * 0.42 || vx > 320);

    _animForward = _dragForward;
    _animCompleteTurn = shouldComplete;
    _animStart = current;
    if (_dragForward) {
      _animEnd = shouldComplete ? Offset(-w, h) : Offset(w, h);
    } else {
      _animEnd = shouldComplete ? Offset(w, h) : Offset(-w, h);
    }
    _controller.duration = _turnDuration;
    _controller.forward(from: 0);
  }

  /// Constrains the dragged corner to valid physical book-page bounds.
  static Offset _constrain(double rawX, double rawY, double w, double h) {
    var x = rawX;
    var y = math.min(rawY, h);
    final distBottom = math.sqrt(x * x + (y - h) * (y - h));
    if (distBottom > w && distBottom > 0) {
      x = (x / distBottom) * w;
      y = h + ((y - h) / distBottom) * w;
    }
    final diagonal = math.sqrt(w * w + h * h);
    final distTop = math.sqrt(x * x + y * y);
    if (distTop > diagonal && distTop > 0) {
      x = (x / distTop) * diagonal;
      y = (y / distTop) * diagonal;
    }
    return Offset(x, y);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _lastSize = constraints.biggest;
        if (constraints.maxWidth > 0 && constraints.maxHeight > 0) {
          _scheduleHintIfNeeded();
        }

        final activeCorner = _corner;
        final isCurling = activeCorner != null &&
            (_dragging || _controller.isAnimating) &&
            (activeCorner.dx - constraints.maxWidth).abs() > 0.5;

        // Determine which page is on top (curling) and which is revealed below.
        final topIndex = isCurling
            ? (_dragForward ? widget.currentPage : widget.currentPage - 1)
            : widget.currentPage;
        final underIndex = isCurling
            ? (_dragForward ? widget.currentPage + 1 : widget.currentPage)
            : widget.currentPage;

        final validTop = topIndex.clamp(0, widget.itemCount - 1);
        final validUnder = underIndex.clamp(0, widget.itemCount - 1);

        final fold = isCurling
            ? _FoldGeometry.compute(
                activeCorner.dx,
                activeCorner.dy,
                constraints.maxWidth,
                constraints.maxHeight,
              )
            : null;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onHorizontalDragStart: _onHorizontalDragStart,
          onHorizontalDragUpdate: _onHorizontalDragUpdate,
          onHorizontalDragEnd: _onHorizontalDragEnd,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Revealed page underneath
              if (isCurling && validUnder != validTop)
                ColoredBox(
                  color: widget.paperColor,
                  child: widget.itemBuilder(context, validUnder),
                ),

              // Shadow cast by the curled page onto the page underneath
              if (fold != null)
                IgnorePointer(
                  child: CustomPaint(
                    painter: _FoldShadowPainter(
                      fold: fold,
                      isUnderShadow: true,
                    ),
                  ),
                ),

              // Front page (clipped along the fold line when curling)
              if (fold != null)
                ClipPath(
                  clipper: _PolygonClipper(fold.coverPolygon),
                  child: ColoredBox(
                    color: widget.paperColor,
                    child: widget.itemBuilder(context, validTop),
                  ),
                )
              else
                ColoredBox(
                  color: widget.paperColor,
                  child: widget.itemBuilder(context, validTop),
                ),

              // Backside flap of the curled page + crease shading
              if (fold != null && fold.flapPolygon.length >= 3)
                IgnorePointer(
                  child: CustomPaint(
                    painter: _FlapPainter(
                      fold: fold,
                      flapColor: widget.flapColor,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _FoldGeometry {
  const _FoldGeometry({
    required this.coverPolygon,
    required this.flapPolygon,
    required this.nx,
    required this.ny,
    required this.k,
    required this.depth,
  });

  final List<Offset> coverPolygon;
  final List<Offset> flapPolygon;
  final double nx;
  final double ny;
  final double k;
  final double depth;

  static _FoldGeometry? compute(double rawX, double rawY, double w, double h) {
    final c = _PageCurlViewState._constrain(rawX, rawY, w, h);
    final vx = w - c.dx;
    final vy = h - c.dy;
    final distance = math.sqrt(vx * vx + vy * vy);
    if (distance < 0.5) return null;

    final nx = vx / distance;
    final ny = vy / distance;
    final k = ((w + c.dx) / 2) * nx + ((h + c.dy) / 2) * ny;

    final page = <Offset>[
      Offset.zero,
      Offset(w, 0),
      Offset(w, h),
      Offset(0, h),
    ];

    final cover = _clipHalf(page, nx, ny, k, keepCorner: false);
    final corner = _clipHalf(page, nx, ny, k, keepCorner: true);
    final flap = corner.map((p) {
      final s = p.dx * nx + p.dy * ny - k;
      return Offset(p.dx - 2 * s * nx, p.dy - 2 * s * ny);
    }).toList();

    final depth = (distance / 90.0).clamp(0.0, 1.0);
    return _FoldGeometry(
      coverPolygon: cover,
      flapPolygon: flap,
      nx: nx,
      ny: ny,
      k: k,
      depth: depth,
    );
  }

  static List<Offset> _clipHalf(
    List<Offset> polygon,
    double nx,
    double ny,
    double k, {
    required bool keepCorner,
  }) {
    double side(Offset p) => p.dx * nx + p.dy * ny - k;
    bool inside(double v) => keepCorner ? v > 0 : v <= 0;

    final out = <Offset>[];
    for (var i = 0; i < polygon.length; i++) {
      final a = polygon[i];
      final b = polygon[(i + 1) % polygon.length];
      final sa = side(a);
      final sb = side(b);
      if (inside(sa)) out.add(a);
      if (inside(sa) != inside(sb)) {
        final t = sa / (sa - sb);
        out.add(Offset(a.dx + (b.dx - a.dx) * t, a.dy + (b.dy - a.dy) * t));
      }
    }
    return out;
  }
}

class _PolygonClipper extends CustomClipper<Path> {
  _PolygonClipper(this.points);

  final List<Offset> points;

  @override
  Path getClip(Size size) {
    final path = Path();
    if (points.length < 3) return path;
    path.moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant _PolygonClipper oldClipper) => true;
}

class _FoldShadowPainter extends CustomPainter {
  _FoldShadowPainter({
    required this.fold,
    required this.isUnderShadow,
  });

  final _FoldGeometry fold;
  final bool isUnderShadow;

  @override
  void paint(Canvas canvas, Size size) {
    final start = Offset(fold.nx * fold.k, fold.ny * fold.k);
    final dir = Offset(fold.nx, fold.ny);
    final end = start + dir * 42;

    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.black.withValues(alpha: 0.28 * fold.depth),
          Colors.black.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromPoints(start, end));

    final remaining = _FoldGeometry._clipHalf(
      [
        Offset.zero,
        Offset(size.width, 0),
        Offset(size.width, size.height),
        Offset(0, size.height),
      ],
      fold.nx,
      fold.ny,
      fold.k,
      keepCorner: true,
    );
    if (remaining.length < 3) return;
    final path = Path()..moveTo(remaining.first.dx, remaining.first.dy);
    for (var i = 1; i < remaining.length; i++) {
      path.lineTo(remaining[i].dx, remaining[i].dy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _FoldShadowPainter oldDelegate) => true;
}

class _FlapPainter extends CustomPainter {
  _FlapPainter({
    required this.fold,
    required this.flapColor,
  });

  final _FoldGeometry fold;
  final Color flapColor;

  @override
  void paint(Canvas canvas, Size size) {
    final pts = fold.flapPolygon;
    if (pts.length < 3) return;

    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      path.lineTo(pts[i].dx, pts[i].dy);
    }
    path.close();

    // Soft drop shadow beneath the lifted flap.
    canvas.drawShadow(
      path,
      Colors.black.withValues(alpha: 0.35 * fold.depth),
      12 * fold.depth,
      true,
    );

    // Underside paper fill.
    canvas.drawPath(path, Paint()..color = flapColor);

    // Gradient shading curving away from the fold crease.
    final start = Offset(fold.nx * fold.k, fold.ny * fold.k);
    final end = start - Offset(fold.nx, fold.ny) * 68;
    final shadePaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.black.withValues(alpha: 0.22 * fold.depth),
          Colors.white.withValues(alpha: 0.14 * fold.depth),
          Colors.black.withValues(alpha: 0.04 * fold.depth),
        ],
        stops: const [0.0, 0.28, 1.0],
      ).createShader(Rect.fromPoints(start, end));

    canvas.save();
    canvas.clipPath(path);
    canvas.drawRect(Offset.zero & size, shadePaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FlapPainter oldDelegate) => true;
}
