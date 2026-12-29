import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';

import '../../../../core/theme/design_system.dart';

/// Data model for a single lesson item hanging off a unit branch.
class StudyTreeLessonItem {
  const StudyTreeLessonItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.isCompleted,
    required this.isNext,
    required this.onTap,
  });

  final String id;
  final String label;
  final IconData icon;
  final bool isCompleted;
  final bool isNext;
  final VoidCallback onTap;
}

/// Data model for a single collapsible unit section in [StudyUnitsTreeMenu].
class StudyTreeUnitSection {
  const StudyTreeUnitSection({
    required this.unitNumber,
    required this.title,
    required this.tone,
    required this.items,
    required this.emptyLabel,
    this.completedCount = 0,
  });

  final int unitNumber;
  final String title;
  final Color tone;
  final List<StudyTreeLessonItem> items;
  final String emptyLabel;
  final int completedCount;
}

/// Curved-branch tree menu for Study units, ported from the `SidebarSubmenu`
/// component using unified [DS] tokens and [LucideIcons].
///
/// Keeps one unit open at a time with a sliding colored rail bar and a curved
/// active branch drawn down to the current/next lesson.
class StudyUnitsTreeMenu extends StatefulWidget {
  const StudyUnitsTreeMenu({
    super.key,
    required this.sections,
    this.levelKey = '',
  });

  final List<StudyTreeUnitSection> sections;
  final String levelKey;

  @override
  State<StudyUnitsTreeMenu> createState() => _StudyUnitsTreeMenuState();
}

class _StudyUnitsTreeMenuState extends State<StudyUnitsTreeMenu> {
  static const double _titleH = 48.0;
  static const double _rowH = 42.0;
  static const double _trunkX = 8.0;
  static const double _bend = 7.0;
  static const double _reach = 22.0;

  late int _openSection;
  late int _activeItem;

  @override
  void initState() {
    super.initState();
    _pickDefault();
  }

  @override
  void didUpdateWidget(covariant StudyUnitsTreeMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.levelKey != widget.levelKey ||
        oldWidget.sections.length != widget.sections.length) {
      _pickDefault();
    }
  }

  void _pickDefault() {
    if (widget.sections.isEmpty) {
      _openSection = 0;
      _activeItem = 0;
      return;
    }
    // Open the first unit that has an incomplete lesson, otherwise unit 0.
    var sIdx = widget.sections.indexWhere(
      (s) => s.items.any((it) => !it.isCompleted),
    );
    if (sIdx < 0) sIdx = 0;
    final items = widget.sections[sIdx].items;
    var iIdx = items.indexWhere((it) => it.isNext);
    if (iIdx < 0) iIdx = items.indexWhere((it) => !it.isCompleted);
    if (iIdx < 0) iIdx = 0;
    _openSection = sIdx;
    _activeItem = iIdx;
  }

  void _selectSection(int sIdx) {
    if (sIdx == _openSection) return;
    final items = widget.sections[sIdx].items;
    var iIdx = items.indexWhere((it) => it.isNext);
    if (iIdx < 0) iIdx = 0;
    setState(() {
      _openSection = sIdx;
      _activeItem = iIdx;
    });
  }

  @override
  Widget build(BuildContext context) {
    final sections = widget.sections;
    if (sections.isEmpty) return const SizedBox.shrink();

    final isDark = DS.isDark(context);
    final safeSection = _openSection.clamp(0, sections.length - 1);
    final activeTone = sections[safeSection].tone;

    return Container(
      padding: const EdgeInsets.fromLTRB(DS.s24 - 2, DS.s16, DS.s16, DS.s16),
      decoration: BoxDecoration(
        color: DS.surface(context),
        borderRadius: BorderRadius.circular(DS.rXl),
        border: Border.all(color: DS.border(context), width: 1),
        boxShadow: isDark
            ? const []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.045),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Stack(
        children: [
          // Left 1px rail
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(color: DS.border(context)),
            ),
          ),

          // Sliding colored section indicator bar centered on the rail
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            left: -1,
            top: safeSection * _titleH + 12,
            width: 3,
            height: 24,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              decoration: BoxDecoration(
                color: activeTone,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),

          // Sections list
          Padding(
            padding: const EdgeInsets.only(left: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var s = 0; s < sections.length; s++) ...[
                  _UnitTitleRow(
                    section: sections[s],
                    height: _titleH,
                    open: s == safeSection,
                    onTap: () => _selectSection(s),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: s == safeSection
                        ? _UnitBranchesBody(
                            section: sections[s],
                            activeIndex: _activeItem,
                            rowHeight: _rowH,
                            trunkX: _trunkX,
                            bend: _bend,
                            reach: _reach,
                            onPick: (idx) {
                              setState(() => _activeItem = idx);
                              sections[s].items[idx].onTap();
                            },
                          )
                        : const SizedBox.shrink(),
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

class _UnitTitleRow extends StatelessWidget {
  const _UnitTitleRow({
    required this.section,
    required this.height,
    required this.open,
    required this.onTap,
  });

  final StudyTreeUnitSection section;
  final double height;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final total = section.items.length;
    final done = section.completedCount;
    final allDone = total > 0 && done >= total;

    return InkWell(
      borderRadius: BorderRadius.circular(DS.rSm),
      onTap: onTap,
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            Expanded(
              child: Text(
                section.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: open ? FontWeight.w700 : FontWeight.w500,
                  letterSpacing: -0.2,
                  color: open
                      ? DS.textPrimary(context)
                      : DS.textSecondary(context),
                ),
              ),
            ),
            if (total > 0) ...[
              const SizedBox(width: DS.s8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: allDone
                      ? DS.success.withValues(alpha: 0.12)
                      : (open
                          ? section.tone.withValues(alpha: 0.12)
                          : DS.surfaceMuted(context)),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$done/$total',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: allDone
                        ? DS.success
                        : (open ? section.tone : DS.textSecondary(context)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _UnitBranchesBody extends StatelessWidget {
  const _UnitBranchesBody({
    required this.section,
    required this.activeIndex,
    required this.rowHeight,
    required this.trunkX,
    required this.bend,
    required this.reach,
    required this.onPick,
  });

  final StudyTreeUnitSection section;
  final int activeIndex;
  final double rowHeight;
  final double trunkX;
  final double bend;
  final double reach;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final items = section.items;
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(4, 2, 4, 12),
        child: Row(
          children: [
            Icon(
              LucideIcons.lock,
              size: 14,
              color: DS.textSecondary(context),
            ),
            const SizedBox(width: DS.s8),
            Expanded(
              child: Text(
                section.emptyLabel,
                style: DS.caption(context),
              ),
            ),
          ],
        ),
      );
    }

    final safeActive = activeIndex.clamp(0, items.length - 1);
    final totalH = items.length * rowHeight;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SizedBox(
        height: totalH,
        child: Stack(
          children: [
            // Curved tree lines (base border tree + animated colored active branch)
            Positioned(
              left: 0,
              top: 0,
              width: reach,
              height: totalH,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: safeActive * rowHeight + rowHeight / 2),
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                builder: (context, activeY, _) {
                  return CustomPaint(
                    painter: _TreeBranchesPainter(
                      itemCount: items.length,
                      rowHeight: rowHeight,
                      trunkX: trunkX,
                      bend: bend,
                      reach: reach,
                      activeY: activeY,
                      baseColor: DS.border(context),
                      activeColor: section.tone,
                    ),
                  );
                },
              ),
            ),

            // Lesson rows
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < items.length; i++)
                  _BranchLessonItem(
                    item: items[i],
                    height: rowHeight,
                    active: i == safeActive,
                    tone: section.tone,
                    onTap: () => onPick(i),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BranchLessonItem extends StatelessWidget {
  const _BranchLessonItem({
    required this.item,
    required this.height,
    required this.active,
    required this.tone,
    required this.onTap,
  });

  final StudyTreeLessonItem item;
  final double height;
  final bool active;
  final Color tone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iconColor = active
        ? tone
        : (item.isCompleted ? DS.success : DS.textSecondary(context));

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(DS.rSm),
        onTap: onTap,
        child: SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.only(left: 30, right: 6),
            child: Row(
              children: [
                Icon(
                  item.isCompleted ? LucideIcons.circleCheck : item.icon,
                  size: 16.5,
                  color: iconColor,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                      color: active
                          ? DS.textPrimary(context)
                          : DS.textSecondary(context),
                    ),
                  ),
                ),
                if (active)
                  Icon(
                    LucideIcons.chevronRight,
                    size: 15,
                    color: tone,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TreeBranchesPainter extends CustomPainter {
  _TreeBranchesPainter({
    required this.itemCount,
    required this.rowHeight,
    required this.trunkX,
    required this.bend,
    required this.reach,
    required this.activeY,
    required this.baseColor,
    required this.activeColor,
  });

  final int itemCount;
  final double rowHeight;
  final double trunkX;
  final double bend;
  final double reach;
  final double activeY;
  final Color baseColor;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (itemCount <= 0) return;

    final lastMid = (itemCount - 1) * rowHeight + rowHeight / 2;

    final basePaint = Paint()
      ..color = baseColor
      ..strokeWidth = 1.25
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final treePath = Path()
      ..moveTo(trunkX, 0)
      ..lineTo(trunkX, lastMid - bend);

    for (var i = 0; i < itemCount; i++) {
      final y = i * rowHeight + rowHeight / 2;
      treePath
        ..moveTo(trunkX, y - bend)
        ..quadraticBezierTo(trunkX, y, trunkX + bend, y)
        ..lineTo(reach, y);
    }
    canvas.drawPath(treePath, basePaint);

    // Highlighted curved branch to the active lesson
    final activePaint = Paint()
      ..color = activeColor
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final litPath = Path()
      ..moveTo(trunkX, 0)
      ..lineTo(trunkX, activeY - bend)
      ..quadraticBezierTo(trunkX, activeY, trunkX + bend, activeY)
      ..lineTo(reach, activeY);
    canvas.drawPath(litPath, activePaint);
  }

  @override
  bool shouldRepaint(covariant _TreeBranchesPainter oldDelegate) {
    return oldDelegate.activeY != activeY ||
        oldDelegate.itemCount != itemCount ||
        oldDelegate.baseColor != baseColor ||
        oldDelegate.activeColor != activeColor;
  }
}
