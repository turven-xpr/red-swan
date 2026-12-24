import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Book reader page-turn widget with a smooth **inward page curl** effect.
///
/// As a page turns forward or backward, its trailing edge bows gently inward
/// with a cylindrical highlight-and-shadow gradient and casts a soft shadow
/// onto the revealed page underneath — without showing a harsh folded flap.
///
/// Supports both interactive drag gestures and smooth programmatic auto-flips
/// when [currentPage] updates during synced audiobook playback.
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

  /// Normalized turn progress in `[0.0, 1.0]`:
  /// - `0.0` = top page sits flat covering the view
  /// - `1.0` = top page has curled completely off to the left
  double _progress = 0.0;
  double _animStart = 0.0;
  double _animEnd = 0.0;
  bool _animCompleteTurn = false;
  bool _isTurning = false;

  bool _dragging = false;
  bool _dragForward = true;
  double _dragStartX = 0.0;
  double _dragStartProgress = 0.0;
  double _dragNormalizedY = 0.5;
  Size _lastSize = Size.zero;

  int? _autoFromPage;
  int? _autoToPage;
  int? _lastCommittedPage;

  static const Duration _turnDuration = Duration(milliseconds: 480);
  static const Cubic _turnCurve = Cubic(0.25, 0.9, 0.3, 1.0);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _turnDuration)
      ..addListener(_onTick)
      ..addStatusListener(_onAnimStatus);
  }

  @override
  void didUpdateWidget(covariant PageCurlView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentPage != widget.currentPage &&
        !_dragging &&
        _lastSize.width > 0) {
      // Ignore the echo from our own manual drag completion.
      if (_lastCommittedPage == widget.currentPage) {
        _lastCommittedPage = null;
        return;
      }
      _lastCommittedPage = null;
      if (_controller.isAnimating) {
        _controller.stop();
      }
      final forward = widget.currentPage > oldWidget.currentPage;
      _autoFromPage = oldWidget.currentPage;
      _autoToPage = widget.currentPage;
      _dragForward = forward;
      _dragNormalizedY = 0.5;
      _isTurning = true;
      _animCompleteTurn = true;
      _animStart = forward ? 0.0 : 1.0;
      _animEnd = forward ? 1.0 : 0.0;
      _progress = _animStart;
      _controller.duration = _turnDuration;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTick);
    _controller.removeStatusListener(_onAnimStatus);
    _controller.dispose();
    super.dispose();
  }

  void _onTick() {
    final t = _turnCurve.transform(_controller.value);
    setState(() {
      _progress = _animStart + (_animEnd - _animStart) * t;
    });
  }

  void _onAnimStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    final wasAuto = _autoToPage != null;
    final completedForward = _dragForward;
    final shouldCommit = _animCompleteTurn;

    setState(() {
      _isTurning = false;
      _progress = 0.0;
      _animCompleteTurn = false;
      _autoFromPage = null;
      _autoToPage = null;
    });

    if (!wasAuto && shouldCommit) {
      final target = completedForward
          ? (widget.currentPage + 1).clamp(0, widget.itemCount - 1)
          : (widget.currentPage - 1).clamp(0, widget.itemCount - 1);
      if (target != widget.currentPage) {
        _lastCommittedPage = target;
        widget.onPageChanged(target);
      }
    }
  }

  void _onHorizontalDragStart(DragStartDetails details) {
    if (_controller.isAnimating) {
      _controller.stop();
    }
    final w = _lastSize.width;
    final h = _lastSize.height;
    if (w <= 0 || h <= 0) return;

    _dragStartX = details.globalPosition.dx;
    _dragNormalizedY = (details.localPosition.dy / h).clamp(0.18, 0.82);
    _autoFromPage = null;
    _autoToPage = null;

    if (details.localPosition.dx < w * 0.35 && widget.currentPage > 0) {
      _dragForward = false;
      _dragging = true;
      _isTurning = true;
      _dragStartProgress = 1.0;
      setState(() => _progress = 1.0);
    } else if (widget.currentPage < widget.itemCount - 1) {
      _dragForward = true;
      _dragging = true;
      _isTurning = true;
      _dragStartProgress = 0.0;
      setState(() => _progress = 0.0);
    } else {
      _dragging = false;
    }
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    if (!_dragging) return;
    final w = _lastSize.width;
    final h = _lastSize.height;
    if (w <= 0 || h <= 0) return;

    final dx = details.globalPosition.dx - _dragStartX;
    final nextProgress = (_dragStartProgress - (dx / w)).clamp(0.0, 1.0);
    final nextY = (details.localPosition.dy / h).clamp(0.18, 0.82);
    setState(() {
      _progress = nextProgress;
      _dragNormalizedY = nextY;
    });
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    if (!_dragging) return;
    _dragging = false;

    final vx = details.velocity.pixelsPerSecond.dx;
    final bool shouldComplete;
    if (_dragForward) {
      shouldComplete = _progress > 0.32 || vx < -320;
      _animEnd = shouldComplete ? 1.0 : 0.0;
    } else {
      shouldComplete = _progress < 0.68 || vx > 320;
      _animEnd = shouldComplete ? 0.0 : 1.0;
    }

    _animStart = _progress;
    _animCompleteTurn = shouldComplete;
    _controller.duration = _turnDuration;
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _lastSize = constraints.biggest;
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        final isAutoTurn = _autoFromPage != null && _autoToPage != null;
        final int topIndex;
        final int underIndex;

        if (_isTurning) {
          if (isAutoTurn) {
            topIndex = _dragForward ? _autoFromPage! : _autoToPage!;
            underIndex = _dragForward ? _autoToPage! : _autoFromPage!;
          } else {
            topIndex = _dragForward
                ? widget.currentPage
                : widget.currentPage - 1;
            underIndex = _dragForward
                ? widget.currentPage + 1
                : widget.currentPage;
          }
        } else {
          topIndex = widget.currentPage;
          underIndex = widget.currentPage;
        }

        final validTop = topIndex.clamp(0, widget.itemCount - 1);
        final validUnder = underIndex.clamp(0, widget.itemCount - 1);

        // Bell-shaped intensity curve peaking in the middle of the turn.
        final curlIntensity =
            _isTurning ? math.sin(_progress * math.pi).clamp(0.0, 1.0) : 0.0;
        // Edge x-position sweeping from right (w) to left (0).
        final foldX = w * (1.0 - _progress);
        // How deeply the trailing edge bows inward toward the spine.
        final bowDepth = math.min(w * 0.11, 34.0) * curlIntensity;
        // Subtle inward perspective tilt anchored on the left (spine) edge.
        final inwardTilt = _isTurning ? (-_progress * 0.16 * curlIntensity) : 0.0;
        // Width of the cylindrical paper curl shading band.
        final curlBandWidth = math.max(18.0, math.min(54.0, w * 0.15)) *
            (0.45 + 0.55 * curlIntensity);

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onHorizontalDragStart: _onHorizontalDragStart,
          onHorizontalDragUpdate: _onHorizontalDragUpdate,
          onHorizontalDragEnd: _onHorizontalDragEnd,
          child: ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Revealed page underneath (stays crisp and flat)
                if (_isTurning && validUnder != validTop)
                  ColoredBox(
                    color: widget.paperColor,
                    child: widget.itemBuilder(context, validUnder),
                  ),

                // Soft shadow cast onto the revealed page by the inward curl
                if (_isTurning && curlIntensity > 0.01)
                  IgnorePointer(
                    child: CustomPaint(
                      size: Size(w, h),
                      painter: _InwardCurlShadowPainter(
                        foldX: foldX,
                        bowDepth: bowDepth,
                        controlY: h * _dragNormalizedY,
                        intensity: curlIntensity,
                        shadowWidth: math.min(44.0, w * 0.12),
                      ),
                    ),
                  ),

                // Top page clipped with an inward-curving edge + cylinder shading
                if (_isTurning)
                  ClipPath(
                    clipper: _InwardCurlClipper(
                      foldX: foldX,
                      bowDepth: bowDepth,
                      controlY: h * _dragNormalizedY,
                    ),
                    child: Transform(
                      alignment: Alignment.centerLeft,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.00085)
                        ..rotateY(inwardTilt),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ColoredBox(
                            color: widget.paperColor,
                            child: widget.itemBuilder(context, validTop),
                          ),
                          // Cylindrical inward-curl shading & highlight ridge
                          IgnorePointer(
                            child: CustomPaint(
                              size: Size(w, h),
                              painter: _InwardCurlShadingPainter(
                                foldX: foldX,
                                bowDepth: bowDepth,
                                controlY: h * _dragNormalizedY,
                                intensity: curlIntensity,
                                bandWidth: curlBandWidth,
                                flapColor: widget.flapColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ColoredBox(
                    color: widget.paperColor,
                    child: widget.itemBuilder(context, validTop),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

Path _buildInwardEdgePath(
  Size size,
  double foldX,
  double bowDepth,
  double controlY,
) {
  final w = size.width;
  final h = size.height;
  // Slightly inset top/bottom corners; the middle bows further inward (left).
  final edgeTop = (foldX + bowDepth * 0.25).clamp(0.0, w);
  final edgeBottom = (foldX + bowDepth * 0.25).clamp(0.0, w);
  final edgePeak = (foldX - bowDepth).clamp(0.0, w);

  return Path()
    ..moveTo(0, 0)
    ..lineTo(edgeTop, 0)
    ..quadraticBezierTo(edgePeak, controlY, edgeBottom, h)
    ..lineTo(0, h)
    ..close();
}

class _InwardCurlClipper extends CustomClipper<Path> {
  _InwardCurlClipper({
    required this.foldX,
    required this.bowDepth,
    required this.controlY,
  });

  final double foldX;
  final double bowDepth;
  final double controlY;

  @override
  Path getClip(Size size) {
    return _buildInwardEdgePath(size, foldX, bowDepth, controlY);
  }

  @override
  bool shouldReclip(covariant _InwardCurlClipper oldClipper) {
    return oldClipper.foldX != foldX ||
        oldClipper.bowDepth != bowDepth ||
        oldClipper.controlY != controlY;
  }
}

/// Draws the soft cast shadow onto the revealed page right beyond the curl edge.
class _InwardCurlShadowPainter extends CustomPainter {
  _InwardCurlShadowPainter({
    required this.foldX,
    required this.bowDepth,
    required this.controlY,
    required this.intensity,
    required this.shadowWidth,
  });

  final double foldX;
  final double bowDepth;
  final double controlY;
  final double intensity;
  final double shadowWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final edgeTop = (foldX + bowDepth * 0.25).clamp(0.0, size.width);
    final edgeBottom = (foldX + bowDepth * 0.25).clamp(0.0, size.width);
    final edgePeak = (foldX - bowDepth).clamp(0.0, size.width);

    final shadowPath = Path()
      ..moveTo(edgeTop, 0)
      ..lineTo(edgeTop + shadowWidth, 0)
      ..quadraticBezierTo(
        edgePeak + shadowWidth,
        controlY,
        edgeBottom + shadowWidth,
        h,
      )
      ..lineTo(edgeBottom, h)
      ..quadraticBezierTo(edgePeak, controlY, edgeTop, 0)
      ..close();

    final rect = Rect.fromLTWH(
      (edgePeak).clamp(0.0, size.width),
      0,
      shadowWidth + bowDepth * 1.25,
      h,
    );

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.black.withValues(alpha: 0.24 * intensity),
          Colors.black.withValues(alpha: 0.09 * intensity),
          Colors.transparent,
        ],
        stops: const [0.0, 0.35, 1.0],
      ).createShader(rect);

    canvas.drawPath(shadowPath, paint);
  }

  @override
  bool shouldRepaint(covariant _InwardCurlShadowPainter oldDelegate) {
    return oldDelegate.foldX != foldX ||
        oldDelegate.bowDepth != bowDepth ||
        oldDelegate.controlY != controlY ||
        oldDelegate.intensity != intensity;
  }
}

/// Draws the cylindrical inward-curl shading and glossy ridge on the top page.
class _InwardCurlShadingPainter extends CustomPainter {
  _InwardCurlShadingPainter({
    required this.foldX,
    required this.bowDepth,
    required this.controlY,
    required this.intensity,
    required this.bandWidth,
    required this.flapColor,
  });

  final double foldX;
  final double bowDepth;
  final double controlY;
  final double intensity;
  final double bandWidth;
  final Color flapColor;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final leftX = (foldX - bowDepth - bandWidth).clamp(0.0, size.width);
    final rightX = (foldX + bowDepth * 0.25 + 2.0).clamp(0.0, size.width);
    if (rightX <= leftX) return;

    final rect = Rect.fromLTRB(leftX, 0, rightX, h);
    final shadePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.transparent,
          Colors.black.withValues(alpha: 0.08 * intensity),
          Colors.white.withValues(alpha: 0.28 * intensity),
          flapColor.withValues(alpha: 0.32 * intensity),
          Colors.black.withValues(alpha: 0.20 * intensity),
        ],
        stops: const [0.0, 0.35, 0.62, 0.84, 1.0],
      ).createShader(rect);

    canvas.drawRect(rect, shadePaint);

    // Subtle crisp edge line following the curved trailing border
    final edgeTop = (foldX + bowDepth * 0.25).clamp(0.0, size.width);
    final edgeBottom = (foldX + bowDepth * 0.25).clamp(0.0, size.width);
    final edgePeak = (foldX - bowDepth).clamp(0.0, size.width);

    final edgePath = Path()
      ..moveTo(edgeTop, 0)
      ..quadraticBezierTo(edgePeak, controlY, edgeBottom, h);

    canvas.drawPath(
      edgePath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = Colors.black.withValues(alpha: 0.14 * intensity),
    );
  }

  @override
  bool shouldRepaint(covariant _InwardCurlShadingPainter oldDelegate) {
    return oldDelegate.foldX != foldX ||
        oldDelegate.bowDepth != bowDepth ||
        oldDelegate.controlY != controlY ||
        oldDelegate.intensity != intensity ||
        oldDelegate.bandWidth != bandWidth ||
        oldDelegate.flapColor != flapColor;
  }
}
