import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';

import '../../../../core/theme/design_system.dart';

/// Data model for a single lesson station on the [StudyPathMap].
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

enum _PillStyle { black, orange, white }

class _PlacedLesson {
  const _PlacedLesson({
    required this.node,
    required this.unitLabel,
    required this.levelBadge,
    required this.center,
    required this.alignLeft,
    required this.style,
    required this.globalIndex,
  });

  final StudyMapLessonNode node;
  final String unitLabel;
  final String? levelBadge;
  final Offset center;
  final bool alignLeft;
  final _PillStyle style;
  final int globalIndex;
}

class _PlacedHeader {
  const _PlacedHeader({
    required this.station,
    required this.topY,
    required this.briefTopY,
  });

  final StudyMapStation station;
  final double topY;
  final double? briefTopY;
}

/// Full-bleed vertical scrollable **Wayfare 3D City Map** for the Study page.
///
/// Renders a crisp architectural vector map (parks, winding river, street grid,
/// boulevards, 3D extruded building blocks, and subtle German district labels)
/// behind alternating pill-shaped lesson stations connected by a winding
/// dashed route path.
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
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  final GlobalKey _nextStationKey = GlobalKey();

  static const double _rowSpacing = 98.0;
  static const double _unitHeaderHeight = 58.0;
  static const double _levelBriefHeight = 82.0;
  static const double _unitGap = 36.0;
  static const double _topPad = 64.0;
  static const double _bottomPad = 112.0;
  static const double _pillHeight = 53.0;

  static const Color _orangeStart = Color(0xFFFF9F43);
  static const Color _orangeEnd = Color(0xFFFF6B2B);
  static const Color _inkLight = Color(0xFF18181B);
  static const Color _inkDark = Color(0xFFF4F4F5);

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _scrollToNextStation() {
    final ctx = _nextStationKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutCubic,
        alignment: 0.35,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DS.isDark(context);
    final stations = widget.stations;
    if (stations.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final leftX = (width * 0.34).clamp(112.0, width * 0.42);
        final rightX = (width * 0.66).clamp(width * 0.58, width - 112.0);
        final maxPillWidth = (width * 0.58).clamp(178.0, 232.0);

        final placedLessons = <_PlacedLesson>[];
        final placedHeaders = <_PlacedHeader>[];

        double cursorY = _topPad;
        int globalIdx = 0;

        for (final station in stations) {
          double? briefTopY;
          if (station.hasLevelBrief) {
            briefTopY = cursorY;
            cursorY += _levelBriefHeight;
          }

          final headerTopY = cursorY;
          cursorY += _unitHeaderHeight;

          placedHeaders.add(
            _PlacedHeader(
              station: station,
              topY: headerTopY,
              briefTopY: briefTopY,
            ),
          );

          for (final node in station.nodes) {
            final alignLeft = globalIdx.isEven;
            final centerY = cursorY + _pillHeight / 2;
            final centerX = alignLeft ? leftX : rightX;
            final style = _PillStyle.values[globalIdx % _PillStyle.values.length];

            placedLessons.add(
              _PlacedLesson(
                node: node,
                unitLabel: station.label,
                levelBadge: station.levelBadge,
                center: Offset(centerX, centerY),
                alignLeft: alignLeft,
                style: style,
                globalIndex: globalIdx,
              ),
            );
            cursorY += _rowSpacing;
            globalIdx++;
          }

          cursorY += _unitGap;
        }

        final totalHeight = cursorY + _bottomPad;
        final hasNext = placedLessons.any((p) => p.node.isNext);

        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: SizedBox(
            width: width,
            height: totalHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
              // 1. Crisp 3D Architectural Vector City Map background
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _WayfareCityMapPainter(isDark: isDark),
                  ),
                ),
              ),

              // 2. Winding dashed route connecting pill stations
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _WindingRoutePainter(
                      points: placedLessons.map((p) => p.center).toList(),
                      completedFlags:
                          placedLessons.map((p) => p.node.isCompleted).toList(),
                      isDark: isDark,
                    ),
                  ),
                ),
              ),

              // 3. Level brief banners & Unit header pills
              for (final header in placedHeaders) ...[
                if (header.briefTopY != null)
                  Positioned(
                    top: header.briefTopY!,
                    left: 16,
                    right: 16,
                    child: _WayfareLevelBrief(
                      station: header.station,
                      isDark: isDark,
                    ),
                  ),
                Positioned(
                  top: header.topY,
                  left: 16,
                  right: 16,
                  child: Center(
                    child: _WayfareUnitHeader(
                      station: header.station,
                      isDark: isDark,
                    ),
                  ),
                ),
              ],

              // 4. Alternating Pill Lesson Stations
              for (final placed in placedLessons)
                Positioned(
                  key: placed.node.isNext ? _nextStationKey : null,
                  top: placed.center.dy - _pillHeight / 2,
                  left: placed.alignLeft ? 14 : null,
                  right: placed.alignLeft ? null : 14,
                  child: _WayfareStationPill(
                    placed: placed,
                    maxWidth: maxPillWidth,
                    height: _pillHeight,
                    isDark: isDark,
                    pulse: _pulseController,
                    orangeStart: _orangeStart,
                    orangeEnd: _orangeEnd,
                    inkLight: _inkLight,
                    inkDark: _inkDark,
                  ),
                ),

              // 5. Floating top-right map utility button (jump to next station)
              if (hasNext)
                Positioned(
                  top: 14,
                  right: 16,
                  child: Material(
                    color: isDark ? const Color(0xFF201F20) : Colors.white,
                    shape: CircleBorder(
                      side: BorderSide(
                        color: isDark
                            ? const Color(0xFF3F3F46)
                            : const Color(0xFFE4E4E7),
                      ),
                    ),
                    elevation: 3,
                    shadowColor: Colors.black.withValues(alpha: 0.14),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _scrollToNextStation,
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: Icon(
                          LucideIcons.navigation,
                          size: 18,
                          color: isDark ? _inkDark : _inkLight,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          ),
        );
      },
    );
  }
}

class _WayfareLevelBrief extends StatelessWidget {
  const _WayfareLevelBrief({
    required this.station,
    required this.isDark,
  });

  final StudyMapStation station;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final badge = station.levelBadge?.trim() ?? '';
    final title = station.levelTitle?.trim() ?? '';
    final brief = station.levelBrief?.trim() ?? '';
    final surface = isDark ? const Color(0xFF1C1B1C) : Colors.white;
    final border =
        isDark ? const Color(0xFF3F3F46) : const Color(0xFF18181B);
    final fg = isDark ? const Color(0xFFF4F4F5) : const Color(0xFF18181B);
    final muted =
        isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          if (badge.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF9F43), Color(0xFFFF6B2B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: const Color(0xFF18181B), width: 1),
              ),
              child: Text(
                badge,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: Color(0xFF18181B),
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
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
                if (brief.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    brief,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: muted,
                    ),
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

class _WayfareUnitHeader extends StatelessWidget {
  const _WayfareUnitHeader({
    required this.station,
    required this.isDark,
  });

  final StudyMapStation station;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? const Color(0xFF201F20) : Colors.white;
    final border =
        isDark ? const Color(0xFF3F3F46) : const Color(0xFFE4E4E7);
    final fg = isDark ? const Color(0xFFF4F4F5) : const Color(0xFF18181B);
    final doneAll =
        station.totalCount > 0 && station.completedCount >= station.totalCount;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: bg.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.30 : 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              station.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: doneAll
                  ? const Color(0xFF16A34A).withValues(alpha: 0.14)
                  : const Color(0xFFFF6B2B).withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '${station.completedCount}/${station.totalCount}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: doneAll
                    ? const Color(0xFF16A34A)
                    : const Color(0xFFFF6B2B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WayfareStationPill extends StatelessWidget {
  const _WayfareStationPill({
    required this.placed,
    required this.maxWidth,
    required this.height,
    required this.isDark,
    required this.pulse,
    required this.orangeStart,
    required this.orangeEnd,
    required this.inkLight,
    required this.inkDark,
  });

  final _PlacedLesson placed;
  final double maxWidth;
  final double height;
  final bool isDark;
  final Animation<double> pulse;
  final Color orangeStart;
  final Color orangeEnd;
  final Color inkLight;
  final Color inkDark;

  @override
  Widget build(BuildContext context) {
    final node = placed.node;
    final style = placed.style;
    final stepText = node.stepNumber.toString().padLeft(2, '0');

    // Colors per Wayfare style
    late final Color titleColor;
    late final Color subtitleColor;
    late final Color borderColor;
    late final Decoration pillDecoration;
    late final Decoration badgeDecoration;
    late final Color badgeTextColor;

    switch (style) {
      case _PillStyle.black:
        pillDecoration = BoxDecoration(
          color: isDark ? const Color(0xFF27272A) : inkLight,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: node.isNext ? orangeEnd : (isDark ? const Color(0xFF52525B) : inkLight),
            width: node.isNext ? 2.2 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.18),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        );
        badgeDecoration = BoxDecoration(
          gradient: LinearGradient(
            colors: [orangeStart, orangeEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
        );
        badgeTextColor = inkLight;
        titleColor = Colors.white;
        subtitleColor = Colors.white.withValues(alpha: 0.78);
        borderColor = inkLight;
        break;

      case _PillStyle.orange:
        pillDecoration = BoxDecoration(
          gradient: LinearGradient(
            colors: [orangeStart, orangeEnd],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: node.isNext ? Colors.white : inkLight,
            width: node.isNext ? 2.4 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: orangeEnd.withValues(alpha: 0.30),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        );
        badgeDecoration = BoxDecoration(
          color: inkLight,
          shape: BoxShape.circle,
        );
        badgeTextColor = Colors.white;
        titleColor = inkLight;
        subtitleColor = inkLight.withValues(alpha: 0.80);
        borderColor = inkLight;
        break;

      case _PillStyle.white:
        final cardBg = isDark ? const Color(0xFF1C1B1C) : Colors.white;
        borderColor = node.isNext
            ? orangeEnd
            : (isDark ? const Color(0xFF52525B) : inkLight);
        pillDecoration = BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: borderColor,
            width: node.isNext ? 2.2 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.38 : 0.10),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        );
        final useOrangeBadge = placed.globalIndex % 2 == 0;
        badgeDecoration = useOrangeBadge
            ? BoxDecoration(
                gradient: LinearGradient(
                  colors: [orangeStart, orangeEnd],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              )
            : BoxDecoration(
                color: isDark ? inkDark : inkLight,
                shape: BoxShape.circle,
              );
        badgeTextColor = useOrangeBadge
            ? inkLight
            : (isDark ? inkLight : Colors.white);
        titleColor = isDark ? inkDark : inkLight;
        subtitleColor =
            isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);
        break;
    }

    final subtitleText = node.isCompleted
        ? 'Completed'
        : node.isNext
            ? 'Continue · ${placed.levelBadge ?? "Next"}'
            : (placed.levelBadge != null && placed.levelBadge!.isNotEmpty)
                ? 'Step ${node.stepNumber} · ${placed.levelBadge}'
                : 'Step ${node.stepNumber}';

    Widget pill = Opacity(
      opacity: node.isLocked ? 0.56 : 1.0,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: node.onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            constraints: BoxConstraints(
              minWidth: 143,
              maxWidth: maxWidth,
              minHeight: height,
            ),
            padding: const EdgeInsets.fromLTRB(5, 5, 15, 5),
            decoration: pillDecoration,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Circular Number / Check / Lock badge
                Container(
                  width: 37,
                  height: 37,
                  decoration: node.isCompleted
                      ? const BoxDecoration(
                          color: Color(0xFF16A34A),
                          shape: BoxShape.circle,
                        )
                      : badgeDecoration,
                  alignment: Alignment.center,
                  child: node.isCompleted
                      ? const Icon(
                          LucideIcons.check,
                          size: 17,
                          color: Colors.white,
                        )
                      : node.isLocked
                          ? Icon(
                              LucideIcons.lock,
                              size: 14,
                              color: badgeTextColor,
                            )
                          : Text(
                              stepText,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: badgeTextColor,
                              ),
                            ),
                ),
                const SizedBox(width: 8.5),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        node.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitleText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: subtitleColor,
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (node.isNext) {
      pill = AnimatedBuilder(
        animation: pulse,
        builder: (context, child) {
          final t = pulse.value;
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              boxShadow: [
                BoxShadow(
                  color: orangeEnd.withValues(alpha: 0.20 + t * 0.28),
                  blurRadius: 12 + t * 14,
                  spreadRadius: 1 + t * 4,
                ),
              ],
            ),
            child: child,
          );
        },
        child: pill,
      );
    }

    return pill;
  }
}

/// Draws the winding dashed route path connecting sequential pill stations.
class _WindingRoutePainter extends CustomPainter {
  const _WindingRoutePainter({
    required this.points,
    required this.completedFlags,
    required this.isDark,
  });

  final List<Offset> points;
  final List<bool> completedFlags;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final basePaint = Paint()
      ..color = (isDark ? const Color(0xFFF4F4F5) : const Color(0xFF18181B))
          .withValues(alpha: isDark ? 0.26 : 0.34)
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final donePaint = Paint()
      ..color = const Color(0xFFFF6B2B).withValues(alpha: 0.78)
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < points.length - 1; i++) {
      final a = points[i];
      final b = points[i + 1];
      final midY = (a.dy + b.dy) / 2;
      final seg = Path()
        ..moveTo(a.dx, a.dy)
        ..cubicTo(a.dx, midY, b.dx, midY, b.dx, b.dy);

      final paint =
          (i < completedFlags.length && completedFlags[i]) ? donePaint : basePaint;
      _drawDashedPath(canvas, seg, paint, dash: 8.0, gap: 8.0);
    }
  }

  void _drawDashedPath(
    Canvas canvas,
    Path path,
    Paint paint, {
    required double dash,
    required double gap,
  }) {
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = (distance + dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WindingRoutePainter oldDelegate) {
    return oldDelegate.points.length != points.length ||
        oldDelegate.isDark != isDark ||
        oldDelegate.completedFlags != completedFlags;
  }
}

/// Tiles the 390×2400 Wayfare 3D architectural city vector map smoothly across
/// the full scrollable height of the Study page.
class _WayfareCityMapPainter extends CustomPainter {
  const _WayfareCityMapPainter({required this.isDark});

  final bool isDark;

  static const double _tileW = 390.0;
  static const double _tileH = 2400.0;

  static const List<List<double>> _buildings = [
    // x, y, w, h
    [18, 24, 38, 32], [74, 30, 46, 28], [288, 22, 52, 38],
    [22, 124, 44, 36], [274, 134, 40, 44], [328, 122, 36, 52],
    [20, 314, 42, 34], [214, 308, 56, 32], [300, 320, 48, 42],
    [16, 404, 50, 46], [80, 412, 36, 54], [230, 408, 44, 38],
    [30, 534, 54, 40], [104, 540, 38, 44],
    [18, 670, 46, 40], [144, 674, 40, 36], [304, 700, 52, 42],
    [22, 798, 48, 48], [132, 814, 52, 36], [298, 824, 44, 46],
    [248, 1004, 46, 42], [314, 1010, 48, 50],
    [18, 1208, 52, 38], [238, 1194, 44, 42], [302, 1212, 50, 46],
    [20, 1308, 44, 48], [214, 1314, 52, 38],
    [24, 1438, 48, 40], [90, 1446, 42, 46],
    [20, 1600, 46, 34], [132, 1604, 44, 36], [300, 1694, 52, 42], [214, 1704, 46, 48],
    [224, 1882, 48, 40], [298, 1894, 52, 46],
    [22, 2104, 48, 42], [220, 2094, 52, 36], [302, 2104, 46, 44],
    [28, 2244, 56, 44],
  ];

  static const List<(String, double, double)> _labels = [
    ('TIER-GARTEN', 26, 248),
    ('MITTE PARK', 255, 610),
    ('KREUZBERG', 20, 1080),
    ('FRIEDRICHSHAIN', 245, 1520),
    ('PRENZLAUER BERG', 24, 1965),
    ('CHARLOTTENBURG', 248, 2295),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final bgColor = isDark ? const Color(0xFF141313) : const Color(0xFFF1F2F4);
    final parkColor = isDark ? const Color(0xFF1B2720) : const Color(0xFFE3ECE6);
    final riverColor = isDark ? const Color(0xFF1D2B36) : const Color(0xFFDCE6EE);
    final riverEdge = isDark
        ? const Color(0xFF283A47).withValues(alpha: 0.45)
        : const Color(0xFFCFDCE7).withValues(alpha: 0.35);
    final streetColor = isDark ? const Color(0xFF222124) : Colors.white;
    final boulevardCasing = isDark ? const Color(0xFF2E2D32) : const Color(0xFFE4E4E7);
    final bldgShadow = isDark ? const Color(0xFF0A0A0B) : const Color(0xFFD4D4D8);
    final bldgTop = isDark ? const Color(0xFF232225) : Colors.white;
    final bldgBorder = isDark ? const Color(0xFF3F3F46) : const Color(0xFFE4E4E7);
    final labelColor = isDark ? const Color(0xFF71717A) : const Color(0xFF71717A);

    canvas.drawRect(Offset.zero & size, Paint()..color = bgColor);

    final sx = size.width / _tileW;
    final tiles = (size.height / _tileH).ceil();

    final parkPaint = Paint()..color = parkColor;
    final riverPaint = Paint()
      ..color = riverColor
      ..strokeWidth = 46 * sx
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final riverEdgePaint = Paint()
      ..color = riverEdge
      ..strokeWidth = 48 * sx
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final streetPaint = Paint()
      ..color = streetColor
      ..strokeWidth = 5 * sx
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final blvdCasingPaint = Paint()
      ..color = boulevardCasing
      ..strokeWidth = 14 * sx
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final blvdCorePaint = Paint()
      ..color = streetColor
      ..strokeWidth = 10 * sx
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final shadowPaint = Paint()..color = bldgShadow;
    final topPaint = Paint()..color = bldgTop;
    final borderPaint = Paint()
      ..color = bldgBorder
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    for (int t = 0; t < tiles; t++) {
      final oy = t * _tileH;
      canvas.save();
      canvas.translate(0, oy);

      // Parks & Green spaces
      void drawPoly(List<Offset> pts) {
        final p = Path()..moveTo(pts.first.dx * sx, pts.first.dy);
        for (int i = 1; i < pts.length; i++) {
          p.lineTo(pts[i].dx * sx, pts[i].dy);
        }
        p.close();
        canvas.drawPath(p, parkPaint);
      }

      drawPoly(const [Offset(0, 180), Offset(145, 160), Offset(160, 310), Offset(0, 340)]);
      drawPoly(const [Offset(240, 520), Offset(390, 490), Offset(390, 710), Offset(255, 680)]);
      drawPoly(const [Offset(0, 980), Offset(130, 960), Offset(145, 1170), Offset(0, 1190)]);
      drawPoly(const [Offset(250, 1420), Offset(390, 1390), Offset(390, 1620), Offset(235, 1590)]);
      drawPoly(const [Offset(15, 1860), Offset(165, 1840), Offset(180, 2060), Offset(0, 2080)]);
      drawPoly(const [Offset(260, 2180), Offset(390, 2160), Offset(390, 2380), Offset(245, 2360)]);

      // Winding river
      final river = Path()
        ..moveTo(235 * sx, 0)
        ..cubicTo(210 * sx, 180, 120 * sx, 260, 145 * sx, 440)
        ..cubicTo(170 * sx, 620, 290 * sx, 700, 255 * sx, 890)
        ..cubicTo(220 * sx, 1080, 105 * sx, 1160, 135 * sx, 1350)
        ..cubicTo(165 * sx, 1540, 285 * sx, 1620, 245 * sx, 1820)
        ..cubicTo(205 * sx, 2020, 110 * sx, 2120, 155 * sx, 2400);
      canvas.drawPath(river, riverEdgePaint);
      canvas.drawPath(river, riverPaint);

      // Secondary streets
      const hStreets = [
        (80.0, 115.0), (220.0, 195.0), (360.0, 395.0), (510.0, 480.0),
        (650.0, 690.0), (810.0, 775.0), (950.0, 990.0), (1110.0, 1075.0),
        (1260.0, 1295.0), (1410.0, 1375.0), (1560.0, 1600.0), (1720.0, 1685.0),
        (1870.0, 1910.0), (2020.0, 1985.0), (2170.0, 2210.0), (2320.0, 2290.0),
      ];
      for (final (y1, y2) in hStreets) {
        canvas.drawLine(Offset(0, y1), Offset(size.width, y2), streetPaint);
      }
      canvas.drawLine(Offset(55 * sx, 0), Offset(72 * sx, _tileH), streetPaint);
      canvas.drawLine(Offset(125 * sx, 0), Offset(108 * sx, _tileH), streetPaint);
      canvas.drawLine(Offset(295 * sx, 0), Offset(315 * sx, _tileH), streetPaint);
      canvas.drawLine(Offset(355 * sx, 0), Offset(340 * sx, _tileH), streetPaint);

      // Major boulevards & bridges
      final blvd = Path()
        ..moveTo(0, 295)..lineTo(size.width, 265)
        ..moveTo(0, 740)..lineTo(size.width, 790)
        ..moveTo(0, 1190)..lineTo(size.width, 1145)
        ..moveTo(0, 1640)..lineTo(size.width, 1685)
        ..moveTo(0, 2090)..lineTo(size.width, 2045)
        ..moveTo(190 * sx, 0)
        ..cubicTo(195 * sx, 600, 185 * sx, 1200, 195 * sx, 2400);
      canvas.drawPath(blvd, blvdCasingPaint);
      canvas.drawPath(blvd, blvdCorePaint);

      // 3D Extruded architectural building blocks
      for (final b in _buildings) {
        final x = b[0] * sx;
        final y = b[1];
        final w = b[2] * sx;
        final h = b[3];
        final shadow = RRect.fromRectAndRadius(
          Rect.fromLTWH(x + 4, y + 4, w, h),
          const Radius.circular(4),
        );
        final top = RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, w, h),
          const Radius.circular(4),
        );
        canvas.drawRRect(shadow, shadowPaint);
        canvas.drawRRect(top, topPaint);
        canvas.drawRRect(top, borderPaint);
      }

      // Subtle German district labels
      for (final (text, lx, ly) in _labels) {
        final tp = TextPainter(
          text: TextSpan(
            text: text,
            style: TextStyle(
              color: labelColor.withValues(alpha: isDark ? 0.55 : 0.72),
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(lx * sx, ly));
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _WayfareCityMapPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
