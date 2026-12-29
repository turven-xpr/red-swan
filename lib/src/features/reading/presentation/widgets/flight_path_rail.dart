import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Paints a single segment of the continuous vertical flight path connecting
/// shelves one after another, with:
/// - solid flown line above the airplane
/// - dashed future line below the airplane
/// - fading contrail immediately behind the airplane
/// - waypoint dot aligned next to this shelf's title
/// - top-down commercial airplane indicator gliding between shelves.
class ShelfFlightPathPainter extends CustomPainter {
  ShelfFlightPathPainter({
    required this.isFirst,
    required this.isLast,
    required this.waypointY,
    required this.shelfIndex,
    required this.planeShelfPos,
    required this.direction,
    required this.planeColor,
    required this.lineVisited,
    required this.lineFuture,
    required this.contrailColor,
    required this.nodeVisited,
    required this.nodeFuture,
    required this.nodeFillColor,
  });

  final bool isFirst;
  final bool isLast;
  final double waypointY;
  final int shelfIndex;
  final double planeShelfPos;
  final int direction; // +1 down (0°), -1 up (180°)
  final Color planeColor;
  final Color lineVisited;
  final Color lineFuture;
  final Color contrailColor;
  final Color nodeVisited;
  final Color nodeFuture;
  final Color nodeFillColor;

  static const double nodeRadius = 4.2;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final topY = isFirst ? waypointY : 0.0;
    final bottomY = isLast ? waypointY : size.height;

    final dist = shelfIndex - planeShelfPos; // >0 future, <0 visited, ~0 plane here
    final planeLocalY = _planeLocalY(size.height);

    // 1. Line segments (solid visited vs dashed future)
    if (dist < -0.5) {
      // Entire segment is above the airplane -> solid visited
      _drawSolid(canvas, x, topY, bottomY);
    } else if (dist > 0.5) {
      // Entire segment is below the airplane -> dashed future
      _drawDashed(canvas, x, topY, bottomY);
    } else {
      // Airplane is inside this shelf segment!
      final py = planeLocalY.clamp(topY, bottomY);
      _drawSolid(canvas, x, topY, math.max(topY, py - 10.0));
      _drawDashed(canvas, x, math.min(bottomY, py + 10.0), bottomY);

      // Luminous fading contrail immediately behind the airplane
      const span = 54.0;
      final trailStart = direction == -1
          ? math.min(bottomY, py + span)
          : math.max(topY, py - span);
      if ((py - trailStart).abs() > 2.0) {
        final rect = Rect.fromPoints(Offset(x, trailStart), Offset(x, py));
        final paint = Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: direction == -1
                ? [contrailColor, contrailColor.withValues(alpha: 0.0)]
                : [contrailColor.withValues(alpha: 0.0), contrailColor],
          ).createShader(rect)
          ..strokeWidth = 1.9
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(x, trailStart), Offset(x, py), paint);
      }
    }

    // 2. Waypoint circle next to the shelf title (hidden directly under plane)
    final planeNearNode =
        dist >= -0.5 && dist <= 0.5 && (planeLocalY - waypointY).abs() < 11.0;
    if (!planeNearNode) {
      if (shelfIndex < planeShelfPos) {
        canvas.drawCircle(
          Offset(x, waypointY),
          nodeRadius,
          Paint()
            ..color = nodeVisited
            ..style = PaintingStyle.fill,
        );
      } else {
        // Fill hollow node with page background so line doesn't show through
        canvas.drawCircle(
          Offset(x, waypointY),
          nodeRadius,
          Paint()
            ..color = nodeFillColor
            ..style = PaintingStyle.fill,
        );
        canvas.drawCircle(
          Offset(x, waypointY),
          nodeRadius,
          Paint()
            ..color = nodeFuture
            ..strokeWidth = 1.6
            ..style = PaintingStyle.stroke,
        );
      }
    }

    // 3. Draw the top-down airplane when it belongs to this segment
    if (dist >= -0.5 && dist <= 0.5) {
      final py = planeLocalY.clamp(topY, bottomY);
      final angleDeg = direction == -1 ? 180.0 : 0.0;
      canvas.save();
      canvas.translate(x, py);
      canvas.rotate(angleDeg * math.pi / 180.0);
      _drawAirplane(canvas, planeColor);
      canvas.restore();
    }
  }

  /// Maps fractional `planeShelfPos` around `shelfIndex` to a local Y offset.
  double _planeLocalY(double height) {
    final frac = planeShelfPos - shelfIndex; // -0.5 .. +0.5
    if (frac >= 0) {
      // Moving from waypointY toward bottom of this shelf
      return waypointY + (height - waypointY) * (frac / 0.5);
    } else {
      // Moving from top of this shelf toward waypointY
      return waypointY + waypointY * (frac / 0.5);
    }
  }

  void _drawSolid(Canvas canvas, double x, double fromY, double toY) {
    if (toY <= fromY) return;
    canvas.drawLine(
      Offset(x, fromY),
      Offset(x, toY),
      Paint()
        ..color = lineVisited
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawDashed(Canvas canvas, double x, double fromY, double toY) {
    if (toY <= fromY) return;
    final paint = Paint()
      ..color = lineFuture
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    const dash = 4.5;
    const gap = 5.0;
    double y = fromY;
    while (y < toY) {
      final end = math.min(toY, y + dash);
      canvas.drawLine(Offset(x, y), Offset(x, end), paint);
      y += dash + gap;
    }
  }

  void _drawAirplane(Canvas canvas, Color color) {
    final path = Path()
      ..moveTo(0, 10.6)
      ..cubicTo(-1.05, 10.6, -1.65, 9.5, -1.65, 7.9)
      ..lineTo(-1.65, 2.4)
      ..lineTo(-9.3, -0.85)
      ..cubicTo(-9.9, -1.15, -10.15, -1.85, -9.85, -2.45)
      ..cubicTo(-9.6, -3.0, -9.1, -3.2, -8.5, -3.0)
      ..lineTo(-1.65, -0.95)
      ..lineTo(-1.65, -5.9)
      ..lineTo(-4.2, -7.6)
      ..cubicTo(-4.55, -7.85, -4.65, -8.3, -4.45, -8.65)
      ..cubicTo(-4.25, -9.0, -3.9, -9.1, -3.55, -8.95)
      ..lineTo(0, -8.0)
      ..lineTo(3.55, -8.95)
      ..cubicTo(3.9, -9.1, 4.25, -9.0, 4.45, -8.65)
      ..cubicTo(4.65, -8.3, 4.55, -7.85, 4.2, -7.6)
      ..lineTo(1.65, -5.9)
      ..lineTo(1.65, -0.95)
      ..lineTo(8.5, -3.0)
      ..cubicTo(9.1, -3.2, 9.6, -3.0, 9.85, -2.45)
      ..cubicTo(10.15, -1.85, 9.9, -1.15, 9.3, -0.85)
      ..lineTo(1.65, 2.4)
      ..lineTo(1.65, 7.9)
      ..cubicTo(1.65, 9.5, 1.05, 10.6, 0, 10.6)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant ShelfFlightPathPainter oldDelegate) {
    return oldDelegate.planeShelfPos != planeShelfPos ||
        oldDelegate.direction != direction ||
        oldDelegate.isFirst != isFirst ||
        oldDelegate.isLast != isLast ||
        oldDelegate.planeColor != planeColor;
  }
}
