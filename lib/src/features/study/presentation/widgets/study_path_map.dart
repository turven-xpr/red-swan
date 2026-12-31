import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';

import '../../../../core/theme/design_system.dart';

/// Data model for a single circular node on the serpentine [StudyPathMap].
class StudyMapLessonNode {
  const StudyMapLessonNode({
    required this.id,
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.isCompleted,
    required this.isNext,
    required this.isLocked,
    required this.stepNumber,
    required this.onTap,
  });

  final String id;
  final String title;
  final IconData icon;
  final Color accentColor;
  final bool isCompleted;
  final bool isNext;
  final bool isLocked;
  final int stepNumber;
  final VoidCallback onTap;
}

/// Data model for a unit ("Station") chapter along the [StudyPathMap].
class StudyMapStation {
  const StudyMapStation({
    required this.unitNumber,
    required this.label,
    required this.completedCount,
    required this.totalCount,
    required this.nodes,
    this.levelBadge,
    this.levelTitle,
    this.levelBrief,
  });

  final int unitNumber;
  final String label;
  final int completedCount;
  final int totalCount;
  final List<StudyMapLessonNode> nodes;
  final String? levelBadge;
  final String? levelTitle;
  final String? levelBrief;

  bool get hasLevelBrief =>
      levelTitle != null && levelTitle!.trim().isNotEmpty;
}

/// Scrollable vertical serpentine learning-path map styled after the mobile
/// Order Tracker prototype, built strictly with [DS] tokens and [LucideIcons].
///
/// Renders a stylized street/park/river map inside a rounded card, with
/// orthogonal rounded-corner paths linking unit ("Station") chapters and
/// circular lesson nodes, a pulsing ring on the next lesson, step badges,
/// and a floating teardrop pin on the learner's current position.
class StudyPathMap extends StatefulWidget {
  const StudyPathMap({
    super.key,
    required this.stations,
    this.levelKey = '',
  });

  final List<StudyMapStation> stations;
  final String levelKey;

  @override
  State<StudyPathMap> createState() => _StudyPathMapState();
}

class _StudyPathMapState extends State<StudyPathMap>
    with TickerProviderStateMixin {
  late final AnimationController _pingController;
  late final AnimationController _riseController;

  static const double _rowY = 104.0;
  static const double _stationGap = 182.0;
  static const double _levelBriefExtra = 76.0;
  static const double _topPad = 216.0;
  static const double _bottomPad = 78.0;
  static const double _turnRadius = 16.0;

  @override
  void initState() {
    super.initState();
    _pingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _riseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
  }

  @override
  void dispose() {
    _pingController.dispose();
    _riseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DS.isDark(context);
    final stations = widget.stations;
    if (stations.isEmpty) return const SizedBox.shrink();

    final mapBg = isDark ? const Color(0xFF212124) : const Color(0xFFF5F5F5);
    final waterColor =
        isDark ? const Color(0xFF1F2F3D) : const Color(0xFFD9ECFA);
    final parkColor =
        isDark ? const Color(0xFF1F3024) : const Color(0xFFDDF0E0);
    final streetColor = isDark ? const Color(0xFF2C2C30) : Colors.white;

    return ColoredBox(
      color: mapBg,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : 358.0;
          final layout = _computeLayout(stations, width);

          return SizedBox(
            width: width,
            height: layout.height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // 0. Stylized Germany map background
                Positioned.fill(
                  child: CustomPaint(
                    painter: _MapBackgroundPainter(
                      waterColor: waterColor,
                      parkColor: parkColor,
                      streetColor: streetColor,
                      isDark: isDark,
                    ),
                  ),
                ),

                // 1. Serpentine route (pending + progress highlight)
                Positioned.fill(
                  child: CustomPaint(
                    painter: _SerpentineRoutePainter(
                      path: layout.routePath,
                      progressFraction: layout.activeFraction,
                      pendingColor: DS
                          .textPrimary(context)
                          .withValues(alpha: isDark ? 0.22 : 0.16),
                      activeColor: DS.primary,
                    ),
                  ),
                ),

                // 3. Start badge beside the first node
                if (layout.nodes.isNotEmpty)
                  Positioned(
                    left: _startBadgeX(layout.nodes.first.pos.dx, width) - 14,
                    top: layout.nodes.first.pos.dy - 14,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: DS.surface(context),
                        border: Border.all(
                          color: DS.border(context),
                          width: 1.2,
                        ),
                      ),
                      child: Icon(
                        LucideIcons.flag,
                        size: 13,
                        color: DS.textPrimary(context),
                      ),
                    ),
                  ),

                // 4. End / finish badge below the last node
                if (layout.nodes.isNotEmpty)
                  Positioned(
                    left: layout.nodes.last.pos.dx - 15,
                    top: layout.nodes.last.pos.dy + 34,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: DS.primary,
                        border: Border.all(
                          color: DS.surface(context),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: DS.primary.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        LucideIcons.trophy,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),

                // 5. 3D Isometric Skyline polygon stations
                for (var i = 0; i < layout.nodes.length; i++)
                  _PlacedLessonNode(
                    placed: layout.nodes[i],
                    globalIndex: i,
                    totalNodes: layout.nodes.length,
                    isActivePinTarget: i == layout.activeIndex,
                    riseAnimation: _riseController,
                    floatAnimation: _pingController,
                  ),

                // 6. Level Brief banners & Station chapter header pills (above lines & bases)
                for (final hdr in layout.headers) ...[
                  if (hdr.briefY != null)
                    Positioned(
                      left: 16,
                      right: 16,
                      top: hdr.briefY!,
                      child: _LevelBriefBanner(station: hdr.station),
                    ),
                  Positioned(
                    left: 16,
                    right: 16,
                    top: hdr.y - 14,
                    child: Center(
                      child: _StationHeaderPill(station: hdr.station),
                    ),
                  ),
                ],

                // 7. Floating bobbing GPS pin directly above the next station's top face
                if (layout.activeIndex >= 0 &&
                    layout.activeIndex < layout.nodes.length)
                  AnimatedBuilder(
                    animation: _pingController,
                    builder: (context, _) {
                      final floatOffset =
                          -4.0 * math.sin(_pingController.value * math.pi);
                      final node = layout.nodes[layout.activeIndex];
                      final h = _skylineHeightFor(
                        layout.activeIndex,
                        node.node,
                      );
                      final topZ = h * 20.0 * math.cos(34 * math.pi / 180);
                      final baseY = node.pos.dy + 6;
                      final tipY = baseY - topZ - 10 + floatOffset;
                      return _ActiveLocationPin(
                        target: Offset(node.pos.dx, tipY),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  double _startBadgeX(double firstX, double width) {
    if (firstX < width * 0.5) return math.min(width - 28, firstX + 52);
    return math.max(28, firstX - 52);
  }

  _MapLayout _computeLayout(List<StudyMapStation> stations, double width) {
    final leftX = math.max(46.0, width * 0.145);
    final midX = width * 0.5;
    final rightX = math.min(width - 46.0, width * 0.855);
    final cols = [leftX, midX, rightX];

    final headers = <_StationHeaderPos>[];
    final nodes = <_PlacedNodeData>[];

    double cursorY = _topPad;

    for (var sIdx = 0; sIdx < stations.length; sIdx++) {
      final station = stations[sIdx];
      final hasBrief = station.hasLevelBrief;
      if (sIdx > 0) {
        cursorY += _stationGap + (hasBrief ? _levelBriefExtra : 0.0);
      }

      final headerY = cursorY - 122;
      final briefY = hasBrief ? headerY - 78 : null;
      headers.add(
        _StationHeaderPos(station: station, y: headerY, briefY: briefY),
      );

      final count = station.nodes.length;
      if (count == 0) {
        continue;
      }

      var maxRow = 0;
      for (var j = 0; j < count; j++) {
        final row = j ~/ 3;
        final colInRow = j % 3;
        final itemsInThisRow = math.min(3, count - row * 3);
        maxRow = row;

        double x;
        if (itemsInThisRow == 1) {
          x = midX;
        } else if (itemsInThisRow == 2) {
          x = row.isEven
              ? (colInRow == 0 ? leftX : rightX)
              : (colInRow == 0 ? rightX : leftX);
        } else {
          x = row.isEven ? cols[colInRow] : cols[2 - colInRow];
        }

        nodes.add(
          _PlacedNodeData(
            node: station.nodes[j],
            pos: Offset(x, cursorY + row * _rowY),
          ),
        );
      }

      cursorY += maxRow * _rowY;
    }

    final totalHeight = cursorY + _bottomPad;

    // Determine active node index (next incomplete playable node, else last completed, else 0)
    int activeIdx = nodes.indexWhere((n) => n.node.isNext);
    if (activeIdx < 0) {
      activeIdx = nodes.lastIndexWhere((n) => n.node.isCompleted);
    }
    if (activeIdx < 0) {
      activeIdx = 0;
    }

    final built = _buildRoundedOrthogonalPath(
      nodes.map((n) => n.pos).toList(),
      _turnRadius,
    );
    final activeFraction =
        (activeIdx >= 0 && activeIdx < built.stopFractions.length)
            ? built.stopFractions[activeIdx]
            : 0.0;

    return _MapLayout(
      height: totalHeight,
      headers: headers,
      nodes: nodes,
      routePath: built.path,
      activeIndex: activeIdx,
      activeFraction: activeFraction,
    );
  }

  _BuiltRoute _buildRoundedOrthogonalPath(List<Offset> stops, double turn) {
    final path = Path();
    if (stops.isEmpty) {
      return _BuiltRoute(path: path, stopFractions: const []);
    }
    if (stops.length == 1) {
      path.moveTo(stops.first.dx, stops.first.dy);
      return _BuiltRoute(path: path, stopFractions: const [0.0]);
    }

    final vertices = <Offset>[stops.first];
    final stopVertexIndices = <int>[0];
    for (var i = 1; i < stops.length; i++) {
      final a = stops[i - 1];
      final b = stops[i];
      if ((a.dx - b.dx).abs() > 0.5 && (a.dy - b.dy).abs() > 0.5) {
        final midY = (a.dy + b.dy) / 2;
        vertices.add(Offset(a.dx, midY));
        vertices.add(Offset(b.dx, midY));
      }
      stopVertexIndices.add(vertices.length);
      vertices.add(b);
    }

    final stopSet = stopVertexIndices.toSet();
    final lengths = <double>[0];
    final stopLengths = <double>[0];
    var runningLen = 0.0;

    path.moveTo(vertices.first.dx, vertices.first.dy);
    var prevPoint = vertices.first;

    for (var k = 1; k < vertices.length; k++) {
      final v = vertices[k];
      final prev = vertices[k - 1];
      final next = k + 1 < vertices.length ? vertices[k + 1] : null;
      final isStop = stopSet.contains(k);

      if (next == null || isStop) {
        path.lineTo(v.dx, v.dy);
        runningLen += (v - prevPoint).distance;
        prevPoint = v;
        lengths.add(runningLen);
        if (isStop) stopLengths.add(runningLen);
        continue;
      }

      final inVec = v - prev;
      final outVec = next - v;
      final inLen = inVec.distance;
      final outLen = outVec.distance;
      final r = math.min(turn, math.min(inLen / 2, outLen / 2));

      if (inLen < 0.01 || outLen < 0.01 || r < 0.5) {
        path.lineTo(v.dx, v.dy);
        runningLen += (v - prevPoint).distance;
        prevPoint = v;
        continue;
      }

      final a = v - Offset((inVec.dx / inLen) * r, (inVec.dy / inLen) * r);
      final b = v + Offset((outVec.dx / outLen) * r, (outVec.dy / outLen) * r);

      path.lineTo(a.dx, a.dy);
      runningLen += (a - prevPoint).distance;
      path.quadraticBezierTo(v.dx, v.dy, b.dx, b.dy);
      // Approximate quadratic arc length with 2 segments
      runningLen += (v - a).distance * 0.78 + (b - v).distance * 0.78;
      prevPoint = b;
    }

    final total = runningLen <= 0 ? 1.0 : runningLen;
    final fractions = stopLengths.map((l) => (l / total).clamp(0.0, 1.0)).toList();

    return _BuiltRoute(path: path, stopFractions: fractions);
  }
}

class _StationHeaderPos {
  const _StationHeaderPos({
    required this.station,
    required this.y,
    this.briefY,
  });
  final StudyMapStation station;
  final double y;
  final double? briefY;
}

class _PlacedNodeData {
  const _PlacedNodeData({required this.node, required this.pos});
  final StudyMapLessonNode node;
  final Offset pos;
}

class _BuiltRoute {
  const _BuiltRoute({required this.path, required this.stopFractions});
  final Path path;
  final List<double> stopFractions;
}

class _MapLayout {
  const _MapLayout({
    required this.height,
    required this.headers,
    required this.nodes,
    required this.routePath,
    required this.activeIndex,
    required this.activeFraction,
  });

  final double height;
  final List<_StationHeaderPos> headers;
  final List<_PlacedNodeData> nodes;
  final Path routePath;
  final int activeIndex;
  final double activeFraction;
}

class _LevelBriefBanner extends StatelessWidget {
  const _LevelBriefBanner({required this.station});

  final StudyMapStation station;

  @override
  Widget build(BuildContext context) {
    final isDark = DS.isDark(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: DS.surface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: DS.primary.withValues(alpha: 0.28),
          width: 1.2,
        ),
        boxShadow: isDark
            ? const []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Row(
        children: [
          if (station.levelBadge != null &&
              station.levelBadge!.trim().isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: DS.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                station.levelBadge!.toUpperCase(),
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  station.levelTitle ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DS.subheading(context).copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (station.levelBrief != null &&
                    station.levelBrief!.trim().isNotEmpty) ...[
                  const SizedBox(height: 1),
                  Text(
                    station.levelBrief!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DS.caption(context).copyWith(fontSize: 11.5),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StationHeaderPill extends StatelessWidget {
  const _StationHeaderPill({required this.station});

  final StudyMapStation station;

  @override
  Widget build(BuildContext context) {
    final isDark = DS.isDark(context);
    final hasProgress = station.totalCount > 0;
    final allDone = hasProgress && station.completedCount >= station.totalCount;

    return Container(
      constraints: const BoxConstraints(maxWidth: 270),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
      decoration: BoxDecoration(
        color: DS.surface(context),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: DS.textPrimary(context).withValues(alpha: isDark ? 0.22 : 0.14),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              'Unit ${station.unitNumber} · ${station.label}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: DS.textPrimary(context),
                letterSpacing: -0.1,
              ),
            ),
          ),
          if (hasProgress) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
              decoration: BoxDecoration(
                color: allDone
                    ? DS.success.withValues(alpha: 0.14)
                    : DS.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${station.completedCount}/${station.totalCount}',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: allDone ? DS.success : DS.primary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// Exact 21st.dev contribution-skyline shapes & heights cycling across stations
enum _SkylineShape { octagon, hexagon, circle, square, pentagon, triangle }

const List<_SkylineShape> _kSkylineShapes = [
  _SkylineShape.octagon,
  _SkylineShape.hexagon,
  _SkylineShape.circle,
  _SkylineShape.pentagon,
  _SkylineShape.square,
  _SkylineShape.octagon,
  _SkylineShape.triangle,
  _SkylineShape.hexagon,
  _SkylineShape.circle,
];

const List<double> _kSkylineHeights = [
  3.10, 2.10, 1.05, 2.85, 1.55, 2.45, 0.95, 1.75, 2.95,
  2.75, 1.45, 2.20, 2.80, 1.65, 0.90,
];

const List<(Color, Color)> _kSkylinePalette = [
  (Color(0xFFFF4800), Color(0xFFFFFFFF)), // Flame Orange
  (Color(0xFFFF5400), Color(0xFFFFFFFF)), // Blaze Orange
  (Color(0xFFFF6000), Color(0xFFFFFFFF)), // Pumpkin Spice
  (Color(0xFFFF6D00), Color(0xFFFFFFFF)), // Harvest Orange
  (Color(0xFFFF7900), Color(0xFFFFFFFF)), // Princeton Orange
  (Color(0xFFFF8500), Color(0xFFFFFFFF)), // Deep Saffron
  (Color(0xFFFF9100), Color(0xFFFFFFFF)), // Amber Glow
  (Color(0xFFFF9E00), Color(0xFF3D1600)), // Orange
  (Color(0xFFFFAA00), Color(0xFF3D1600)), // Amber Flame
  (Color(0xFFFFB600), Color(0xFF3D1600)), // Golden Amber
];

double _skylineHeightFor(int index, StudyMapLessonNode node) {
  if (node.isLocked) return 1.05;
  if (node.isNext) return 3.10;
  return _kSkylineHeights[index % _kSkylineHeights.length];
}

class _PlacedLessonNode extends StatefulWidget {
  const _PlacedLessonNode({
    required this.placed,
    required this.globalIndex,
    required this.totalNodes,
    required this.isActivePinTarget,
    required this.riseAnimation,
    required this.floatAnimation,
  });

  final _PlacedNodeData placed;
  final int globalIndex;
  final int totalNodes;
  final bool isActivePinTarget;
  final Animation<double> riseAnimation;
  final Animation<double> floatAnimation;

  @override
  State<_PlacedLessonNode> createState() => _PlacedLessonNodeState();
}

class _PlacedLessonNodeState extends State<_PlacedLessonNode> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final placed = widget.placed;
    final node = placed.node;
    final isDark = DS.isDark(context);

    final shape = _kSkylineShapes[widget.globalIndex % _kSkylineShapes.length];
    final targetH = _skylineHeightFor(widget.globalIndex, node);
    final (Color barColor, Color iconColor) = node.isLocked
        ? (
            isDark ? const Color(0xFF474A54) : const Color(0xFFB4BCC6),
            isDark ? const Color(0xFF9CA3AF) : const Color(0xFF4B5563),
          )
        : (node.isNext
            ? const (Color(0xFFFF4800), Color(0xFFFFFFFF)) // Flame Orange active
            : _kSkylinePalette[widget.globalIndex % _kSkylinePalette.length]);

    const double stageW = 64.0;
    const double stageH = 88.0;
    const double ox = stageW / 2;
    const double oy = stageH - 14.0;
    const double scale = 20.0;
    const double elev = 34.0 * math.pi / 180.0;
    final double ce = math.cos(elev);

    final baseOffsetY = oy - stageH / 2;

    return Positioned(
      left: placed.pos.dx - stageW / 2,
      top: placed.pos.dy - oy + 6,
      width: stageW,
      height: stageH,
      child: Tooltip(
        message: node.title,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: node.onTap,
          child: AnimatedBuilder(
            animation: widget.riseAnimation,
            builder: (context, _) {
              // Staggered wave rise matching 21st.dev contribution-skyline
              const double wave = 0.28;
              final rawDelay = widget.totalNodes > 1
                  ? (math.min(widget.globalIndex, 14) / 14.0) * wave
                  : 0.0;
              final localT =
                  ((widget.riseAnimation.value - rawDelay) / (1.0 - wave))
                      .clamp(0.0, 1.0);
              final rise = 1.0 - math.pow(1.0 - localT, 3).toDouble();
              final z = math.max(
                0.22,
                rise * targetH - (_pressed ? 0.20 : 0.0),
              );

              final topCenterY = oy - z * ce * scale;
              final _ = baseOffsetY;

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: widget.floatAnimation,
                      builder: (context, _) {
                        return CustomPaint(
                          painter: _SkylinePrismPainter(
                            shape: shape,
                            color: barColor,
                            heightZ: z,
                            ox: ox,
                            oy: oy,
                            scale: scale,
                            highlighted: widget.isActivePinTarget || _pressed,
                            isNext: node.isNext,
                            pulse: node.isNext ? widget.floatAnimation.value : 0.0,
                          ),
                        );
                      },
                    ),
                  ),
                  // Icon flattened onto the isometric top face (keep original lesson icon)
                  Positioned(
                    left: ox - 10,
                    top: topCenterY - 10,
                    width: 20,
                    height: 20,
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..scaleByDouble(1.0, 0.62, 1.0, 1.0)
                        ..rotateZ(-math.pi / 4),
                      child: Icon(
                        node.isLocked ? LucideIcons.lock : node.icon,
                        size: 16,
                        color: iconColor,
                      ),
                    ),
                  ),
                  // Crisp green checkmark badge at base for completed stations
                  if (node.isCompleted)
                    Positioned(
                      right: -2,
                      bottom: 2,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF2E9A57),
                          border: Border.all(color: Colors.white, width: 2.0),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.22),
                              blurRadius: 5,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          LucideIcons.check,
                          size: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SkylinePrismPainter extends CustomPainter {
  _SkylinePrismPainter({
    required this.shape,
    required this.color,
    required this.heightZ,
    required this.ox,
    required this.oy,
    required this.scale,
    required this.highlighted,
    this.isNext = false,
    this.pulse = 0.0,
  });

  final _SkylineShape shape;
  final Color color;
  final double heightZ;
  final double ox;
  final double oy;
  final double scale;
  final bool highlighted;
  final bool isNext;
  final double pulse;

  static const double _yaw = math.pi / 4;
  static const double _elev = 34.0 * math.pi / 180.0;

  List<Offset> _shapeVerts() {
    late final int n;
    late final double r;
    late final double offset;
    switch (shape) {
      case _SkylineShape.square:
        n = 4;
        r = 0.68;
        offset = math.pi / 4;
      case _SkylineShape.octagon:
        n = 8;
        r = 0.63;
        offset = math.pi / 8;
      case _SkylineShape.hexagon:
        n = 6;
        r = 0.63;
        offset = math.pi / 6;
      case _SkylineShape.pentagon:
        n = 5;
        r = 0.64;
        offset = math.pi / 4;
      case _SkylineShape.triangle:
        n = 3;
        r = 0.72;
        offset = math.pi / 4;
      case _SkylineShape.circle:
        n = 16;
        r = 0.58;
        offset = 0.0;
    }
    return List.generate(n, (k) {
      final a = offset + (k * 2 * math.pi) / n;
      return Offset(math.cos(a) * r, math.sin(a) * r);
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cs = math.cos(_yaw);
    final sn = math.sin(_yaw);
    final se = math.sin(_elev);
    final ce = math.cos(_elev);

    Offset project(double x, double y, double z) {
      return Offset(
        ox + (x * cs - y * sn) * scale,
        oy + ((x * sn + y * cs) * se - z * ce) * scale,
      );
    }

    Path polyPath(List<Offset> pts) {
      final p = Path()..moveTo(pts[0].dx, pts[0].dy);
      for (var k = 1; k < pts.length; k++) {
        p.lineTo(pts[k].dx, pts[k].dy);
      }
      p.close();
      return p;
    }

    final verts = _shapeVerts();

    // Exact shape-matched pulsing halo around the next station's base
    if (isNext) {
      final haloScale = 1.18 + pulse * 0.24;
      final haloAlpha = (0.72 - pulse * 0.42).clamp(0.18, 0.72);
      final haloPts = verts
          .map((v) => project(v.dx * haloScale, v.dy * haloScale, 0.0))
          .toList();
      final haloPath = polyPath(haloPts);
      canvas.drawPath(
        haloPath,
        Paint()..color = DS.primary.withValues(alpha: haloAlpha * 0.24),
      );
      canvas.drawPath(
        haloPath,
        Paint()
          ..color = DS.primary.withValues(alpha: haloAlpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }

    // Soft ground shadow under the polygon base
    final shadowPts = verts
        .map((v) => project(v.dx, v.dy, -0.02).translate(0, 2))
        .toList();
    canvas.drawPath(
      polyPath(shadowPts),
      Paint()..color = const Color(0xFF18181B).withValues(alpha: 0.14),
    );

    final baseR = (color.r * 255).round();
    final baseG = (color.g * 255).round();
    final baseB = (color.b * 255).round();

    // Front-face culled extruded side faces with directional shading
    final n = verts.length;
    for (var k = 0; k < n; k++) {
      final v0 = verts[k];
      final v1 = verts[(k + 1) % n];
      final dx = v1.dx - v0.dx;
      final dy = v1.dy - v0.dy;
      final len = math.sqrt(dx * dx + dy * dy);
      if (len < 1e-6) continue;
      final nx = dy / len;
      final ny = -dx / len;

      if (nx * sn + ny * cs <= 0.001) continue;

      final shade = (0.76 + 0.08 * ny - 0.08 * nx).clamp(0.58, 0.92);
      final faceColor = Color.fromARGB(
        255,
        (baseR * shade).round().clamp(0, 255),
        (baseG * shade).round().clamp(0, 255),
        (baseB * shade).round().clamp(0, 255),
      );
      final sidePath = polyPath([
        project(v0.dx, v0.dy, 0),
        project(v1.dx, v1.dy, 0),
        project(v1.dx, v1.dy, heightZ),
        project(v0.dx, v0.dy, heightZ),
      ]);
      canvas.drawPath(sidePath, Paint()..color = faceColor);
      canvas.drawPath(
        sidePath,
        Paint()
          ..color = faceColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5,
      );
    }

    // Top polygon face
    final topPts = verts.map((v) => project(v.dx, v.dy, heightZ)).toList();
    final topPath = polyPath(topPts);
    canvas.drawPath(topPath, Paint()..color = color);

    if (isNext) {
      // Crisp white rim fitting the exact top polygon face
      canvas.drawPath(
        topPath,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.92)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    } else if (highlighted) {
      canvas.drawPath(
        topPath,
        Paint()
          ..color = const Color(0xFF18181B).withValues(alpha: 0.32)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.25,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SkylinePrismPainter oldDelegate) {
    return oldDelegate.heightZ != heightZ ||
        oldDelegate.color != color ||
        oldDelegate.shape != shape ||
        oldDelegate.highlighted != highlighted ||
        oldDelegate.isNext != isNext ||
        oldDelegate.pulse != pulse;
  }
}

class _ActiveLocationPin extends StatelessWidget {
  const _ActiveLocationPin({required this.target});

  final Offset target;

  @override
  Widget build(BuildContext context) {
    // target is the exact tip coordinate right above the active tower's top face.
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      left: target.dx - 14,
      top: target.dy - 36,
      width: 28,
      height: 36,
      child: IgnorePointer(
        child: CustomPaint(
          painter: _LocationPinPainter(
            fillColor: DS.primary,
            borderColor: DS.surface(context),
          ),
          child: const Align(
            alignment: Alignment(0, -0.28),
            child: Icon(
              LucideIcons.graduationCap,
              size: 12,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _LocationPinPainter extends CustomPainter {
  _LocationPinPainter({
    required this.fillColor,
    required this.borderColor,
  });

  final Color fillColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final tipY = size.height - 2;

    // Ground shadow
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, tipY), width: 12, height: 4.5),
      Paint()..color = Colors.black.withValues(alpha: 0.20),
    );

    final path = Path()
      ..moveTo(cx, tipY - 1)
      ..cubicTo(cx - 3, tipY - 8, cx - 12, tipY - 13, cx - 12, tipY - 22)
      ..arcToPoint(
        Offset(cx + 12, tipY - 22),
        radius: const Radius.circular(12),
        clockwise: true,
      )
      ..cubicTo(cx + 12, tipY - 13, cx + 3, tipY - 8, cx, tipY - 1)
      ..close();

    canvas.drawPath(path, Paint()..color = fillColor);
    canvas.drawPath(
      path,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  @override
  bool shouldRepaint(covariant _LocationPinPainter oldDelegate) {
    return oldDelegate.fillColor != fillColor ||
        oldDelegate.borderColor != borderColor;
  }
}

class _MapBackgroundPainter extends CustomPainter {
  _MapBackgroundPainter({
    required this.waterColor,
    required this.parkColor,
    required this.streetColor,
    required this.isDark,
  });

  final Color waterColor;
  final Color parkColor;
  final Color streetColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final waterPaint = Paint()
      ..color = waterColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final lakePaint = Paint()..color = waterColor;
    final parkPaint = Paint()..color = parkColor;
    final deepGreen = isDark
        ? const Color(0xFF28422F)
        : const Color(0xFFBBDDC0);
    final treePaint = Paint()..color = deepGreen;
    final trunkPaint = Paint()
      ..color = isDark
          ? const Color(0xFF4A3D33)
          : const Color(0xFFB09B8A);
    final mountainFill = Paint()
      ..color = isDark
          ? const Color(0xFF31353D)
          : const Color(0xFFD9DEE5);
    final snowCap = Paint()
      ..color = isDark
          ? const Color(0xFF4D5460)
          : Colors.white.withValues(alpha: 0.90);
    final landmarkFill = Paint()
      ..color = isDark
          ? const Color(0xFF383A42)
          : const Color(0xFFD3CFC9);
    final landmarkAccent = Paint()
      ..color = isDark
          ? const Color(0xFF4B4E58)
          : const Color(0xFFBEB8B0);

    // Subtle street grid beneath features
    final streetMinor = Paint()
      ..color = streetColor
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    final streetMajor = Paint()
      ..color = streetColor
      ..strokeWidth = 6.5
      ..strokeCap = StrokeCap.round;

    var colIdx = 0;
    for (double x = 36; x <= w - 28; x += 68) {
      canvas.drawLine(
        Offset(x, -10),
        Offset(x, h + 10),
        colIdx == 0 || colIdx == 4 ? streetMinor : streetMajor,
      );
      colIdx++;
    }
    for (double y = 44; y < h; y += 74) {
      canvas.drawLine(
        Offset(-10, y),
        Offset(w + 10, y),
        streetMinor..strokeWidth = 5,
      );
    }

    const double band = 820.0;
    int bandIndex = 0;
    for (double y = 0; y < h; y += band) {
      // Rivers (Rhine / Danube curves)
      final riverA = Path()
        ..moveTo(-24, y + 105)
        ..cubicTo(w * 0.22, y + 60, w * 0.34, y + 185, w * 0.58, y + 165)
        ..cubicTo(w * 0.80, y + 145, w * 0.90, y + 80, w + 24, y + 55);
      canvas.drawPath(riverA, waterPaint);

      final riverB = Path()
        ..moveTo(w + 20, y + 520)
        ..cubicTo(w * 0.72, y + 495, w * 0.62, y + 600, w * 0.36, y + 575)
        ..cubicTo(w * 0.16, y + 555, w * 0.08, y + 625, -20, y + 645);
      canvas.drawPath(riverB, waterPaint..strokeWidth = 17);
      waterPaint.strokeWidth = 22;

      // Soft lakes
      canvas.drawOval(
        Rect.fromCenter(center: Offset(w * 0.18, y + 365), width: 76, height: 42),
        lakePaint,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(w * 0.82, y + 715), width: 64, height: 34),
        lakePaint,
      );

      // Green parks & Schwarzwald forests
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-14, y + 185, 108, 130),
          const Radius.circular(22),
        ),
        parkPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w - 110, y + 295, 124, 152),
          const Radius.circular(24),
        ),
        parkPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.24, y + 650, 120, 96),
          const Radius.circular(20),
        ),
        parkPaint,
      );

      _drawPine(canvas, Offset(24, y + 218), 1.0, treePaint, trunkPaint);
      _drawPine(canvas, Offset(48, y + 236), 0.82, treePaint, trunkPaint);
      _drawPine(canvas, Offset(16, y + 275), 0.90, treePaint, trunkPaint);
      _drawPine(canvas, Offset(w - 28, y + 332), 0.95, treePaint, trunkPaint);
      _drawPine(canvas, Offset(w - 56, y + 356), 0.78, treePaint, trunkPaint);
      _drawPine(canvas, Offset(w - 24, y + 402), 1.05, treePaint, trunkPaint);
      _drawPine(canvas, Offset(w * 0.31, y + 692), 0.85, treePaint, trunkPaint);
      _drawPine(canvas, Offset(w * 0.38, y + 712), 0.75, treePaint, trunkPaint);

      // Bavarian Alps mountain ranges
      _drawMountainRange(
        canvas,
        Offset(w * 0.14, y + 498),
        mountainFill,
        snowCap,
      );
      _drawMountainRange(
        canvas,
        Offset(w * 0.80, y + 210),
        mountainFill,
        snowCap,
      );

      // Famous German landmarks
      final landmarkSlot = bandIndex % 4;
      if (landmarkSlot == 0) {
        _drawBrandenburgGate(canvas, Offset(w * 0.80, y + 92), landmarkFill, landmarkAccent);
        _drawTvTower(canvas, Offset(w * 0.16, y + 124), landmarkFill, landmarkAccent);
      } else if (landmarkSlot == 1) {
        _drawCastle(canvas, Offset(w * 0.22, y + 112), landmarkFill, landmarkAccent);
        _drawCologneCathedral(canvas, Offset(w * 0.80, y + 110), landmarkFill, landmarkAccent);
      } else if (landmarkSlot == 2) {
        _drawCologneCathedral(canvas, Offset(w * 0.18, y + 114), landmarkFill, landmarkAccent);
        _drawHalfTimberedHouse(canvas, Offset(w * 0.80, y + 108), landmarkFill, landmarkAccent);
      } else {
        _drawBrandenburgGate(canvas, Offset(w * 0.20, y + 98), landmarkFill, landmarkAccent);
        _drawCastle(canvas, Offset(w * 0.80, y + 114), landmarkFill, landmarkAccent);
      }

      if (bandIndex.isEven) {
        _drawHalfTimberedHouse(canvas, Offset(w * 0.84, y + 575), landmarkFill, landmarkAccent);
      } else {
        _drawTvTower(canvas, Offset(w * 0.83, y + 580), landmarkFill, landmarkAccent);
      }

      bandIndex++;
    }
  }

  void _drawPine(Canvas canvas, Offset base, double scale, Paint foliage, Paint trunk) {
    final w = 16.0 * scale;
    final h = 14.0 * scale;
    canvas.drawRect(
      Rect.fromCenter(center: Offset(base.dx, base.dy + 3 * scale), width: 3 * scale, height: 6 * scale),
      trunk,
    );
    for (var i = 0; i < 2; i++) {
      final dy = -i * 7.5 * scale;
      final tw = w * (1 - i * 0.22);
      final p = Path()
        ..moveTo(base.dx, base.dy - h + dy)
        ..lineTo(base.dx - tw / 2, base.dy + dy)
        ..lineTo(base.dx + tw / 2, base.dy + dy)
        ..close();
      canvas.drawPath(p, foliage);
    }
  }

  void _drawMountainRange(Canvas canvas, Offset center, Paint fill, Paint snow) {
    final peaks = [
      (dx: -26.0, dy: 8.0, w: 38.0, h: 32.0),
      (dx: 0.0, dy: 0.0, w: 50.0, h: 44.0),
      (dx: 28.0, dy: 10.0, w: 34.0, h: 28.0),
    ];
    for (final pk in peaks) {
      final bx = center.dx + pk.dx;
      final by = center.dy + pk.dy;
      canvas.drawPath(
        Path()
          ..moveTo(bx, by - pk.h)
          ..lineTo(bx - pk.w / 2, by)
          ..lineTo(bx + pk.w / 2, by)
          ..close(),
        fill,
      );
      final capH = pk.h * 0.34;
      final capW = pk.w * 0.34;
      canvas.drawPath(
        Path()
          ..moveTo(bx, by - pk.h)
          ..lineTo(bx - capW / 2, by - pk.h + capH)
          ..lineTo(bx, by - pk.h + capH * 0.8)
          ..lineTo(bx + capW / 2, by - pk.h + capH)
          ..close(),
        snow,
      );
    }
  }

  void _drawBrandenburgGate(Canvas canvas, Offset center, Paint fill, Paint accent) {
    final x = center.dx;
    final y = center.dy;
    canvas.drawRect(Rect.fromCenter(center: Offset(x, y + 16), width: 48, height: 4), accent);
    canvas.drawRect(Rect.fromCenter(center: Offset(x, y - 4), width: 44, height: 7), fill);
    canvas.drawRect(Rect.fromCenter(center: Offset(x, y - 10), width: 22, height: 4), accent);
    canvas.drawCircle(Offset(x, y - 14), 3, accent);
    for (var i = 0; i < 6; i++) {
      canvas.drawRect(Rect.fromLTWH(x - 19.0 + i * 7.0, y - 1, 3, 15), fill);
    }
  }

  void _drawCologneCathedral(Canvas canvas, Offset center, Paint fill, Paint accent) {
    final x = center.dx;
    final y = center.dy;
    canvas.drawRect(Rect.fromCenter(center: Offset(x, y + 8), width: 32, height: 22), fill);
    for (final dx in const [-11.0, 11.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(x + dx, y - 28)
          ..lineTo(x + dx - 5.5, y - 2)
          ..lineTo(x + dx + 5.5, y - 2)
          ..close(),
        accent,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromCenter(center: Offset(x, y + 13), width: 8, height: 12),
        topLeft: const Radius.circular(4),
        topRight: const Radius.circular(4),
      ),
      accent,
    );
  }

  void _drawCastle(Canvas canvas, Offset center, Paint fill, Paint accent) {
    final x = center.dx;
    final y = center.dy;
    canvas.drawRect(Rect.fromCenter(center: Offset(x, y + 6), width: 38, height: 20), fill);
    canvas.drawRect(Rect.fromLTWH(x - 16, y - 12, 8, 28), fill);
    canvas.drawPath(
      Path()
        ..moveTo(x - 12, y - 26)
        ..lineTo(x - 18, y - 12)
        ..lineTo(x - 6, y - 12)
        ..close(),
      accent,
    );
    canvas.drawRect(Rect.fromLTWH(x + 8, y - 6, 8, 22), fill);
    canvas.drawPath(
      Path()
        ..moveTo(x + 12, y - 18)
        ..lineTo(x + 6, y - 6)
        ..lineTo(x + 18, y - 6)
        ..close(),
      accent,
    );
    canvas.drawPath(
      Path()
        ..moveTo(x, y - 12)
        ..lineTo(x - 9, y - 4)
        ..lineTo(x + 9, y - 4)
        ..close(),
      accent,
    );
  }

  void _drawTvTower(Canvas canvas, Offset center, Paint fill, Paint accent) {
    final x = center.dx;
    final y = center.dy;
    canvas.drawPath(
      Path()
        ..moveTo(x - 2, y - 18)
        ..lineTo(x + 2, y - 18)
        ..lineTo(x + 5, y + 18)
        ..lineTo(x - 5, y + 18)
        ..close(),
      fill,
    );
    canvas.drawCircle(Offset(x, y - 10), 8, accent);
    canvas.drawLine(
      Offset(x, y - 18),
      Offset(x, y - 34),
      Paint()
        ..color = accent.color
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawHalfTimberedHouse(Canvas canvas, Offset center, Paint fill, Paint accent) {
    final x = center.dx;
    final y = center.dy;
    canvas.drawRect(Rect.fromCenter(center: Offset(x, y + 8), width: 26, height: 18), fill);
    canvas.drawPath(
      Path()
        ..moveTo(x, y - 14)
        ..lineTo(x - 16, y - 1)
        ..lineTo(x + 16, y - 1)
        ..close(),
      accent,
    );
    final beam = Paint()..color = accent.color..strokeWidth = 1.6;
    canvas.drawLine(Offset(x - 12, y + 8), Offset(x + 12, y + 8), beam);
    canvas.drawLine(Offset(x, y - 1), Offset(x, y + 17), beam);
  }

  @override
  bool shouldRepaint(covariant _MapBackgroundPainter oldDelegate) {
    return oldDelegate.waterColor != waterColor ||
        oldDelegate.parkColor != parkColor ||
        oldDelegate.streetColor != streetColor ||
        oldDelegate.isDark != isDark;
  }
}

class _SerpentineRoutePainter extends CustomPainter {
  _SerpentineRoutePainter({
    required this.path,
    required this.progressFraction,
    required this.pendingColor,
    required this.activeColor,
  });

  final Path path;
  final double progressFraction;
  final Color pendingColor;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      path,
      Paint()
        ..color = pendingColor
        ..strokeWidth = 4.2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    if (progressFraction <= 0) return;

    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final metric = metrics.first;
    final extract = metric.extractPath(
      0,
      metric.length * progressFraction.clamp(0.0, 1.0),
    );
    canvas.drawPath(
      extract,
      Paint()
        ..color = activeColor
        ..strokeWidth = 4.2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _SerpentineRoutePainter oldDelegate) {
    return oldDelegate.progressFraction != progressFraction ||
        oldDelegate.pendingColor != pendingColor ||
        oldDelegate.activeColor != activeColor;
  }
}
