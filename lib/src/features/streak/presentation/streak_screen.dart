import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/config/app_locale.dart';
import '../../../core/i18n/strings.dart';
import '../../../core/i18n/translations.dart';
import '../../../core/theme/design_system.dart';
import '../data/streak_provider.dart';
import 'widgets/daily_streak_celebration.dart';

const _kWeeklyGoalDaysKey = 'streak_weekly_goal_days_v1';

/// Orange-themed Ardeo-style study streak screen with a weekly goal ring
/// (editable in place) and an interactive multi-week activity heatmap.
///
/// Built strictly on [DS] tokens and [LucideIcons], wired to [streakProvider].
class StreakScreen extends ConsumerStatefulWidget {
  const StreakScreen({super.key});

  @override
  ConsumerState<StreakScreen> createState() => _StreakScreenState();
}

class _StreakScreenState extends ConsumerState<StreakScreen> {
  int _weeklyGoalDays = 5;
  bool _editingGoal = false;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _loadGoal();
  }

  Future<void> _loadGoal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getInt(_kWeeklyGoalDaysKey);
      if (saved != null && saved >= 1 && saved <= 7 && mounted) {
        setState(() => _weeklyGoalDays = saved);
      }
    } catch (_) {
      // Keep default 5 days/week goal.
    }
  }

  Future<void> _setGoal(int days) async {
    final clamped = days.clamp(1, 7);
    setState(() => _weeklyGoalDays = clamped);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kWeeklyGoalDaysKey, clamped);
    } catch (_) {
      // In-memory state already updated.
    }
  }

  @override
  Widget build(BuildContext context) {
    final streak = ref.watch(streakProvider);
    final lang = ref.watch(appLocaleProvider).languageCode;
    final isDark = DS.isDark(context);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final last7 = List.generate(
      7,
      (i) => today.subtract(Duration(days: 6 - i)),
    );
    final activeLast7 = last7.where(streak.isDateActive).length;
    final goalPct = (activeLast7 / math.max(1, _weeklyGoalDays)).clamp(0.0, 1.0);
    final remainingDays = math.max(0, _weeklyGoalDays - activeLast7);

    // Rich orange streak tile (matches Deutschy primary orange with crisp text)
    final streakTileBg = isDark
        ? Color.lerp(DS.primary, Colors.black, 0.34)!
        : Color.lerp(DS.primary, Colors.black, 0.16)!;
    const onStreakTile = Color(0xFFFFFBF8);
    final onStreakMuted = onStreakTile.withValues(alpha: 0.84);

    // Deep warm charcoal goal tile
    final goalTileBg =
        isDark ? const Color(0xFF231C18) : const Color(0xFF1A1512);
    const onGoalTile = Color(0xFFF9F3EE);
    final onGoalMuted = onGoalTile.withValues(alpha: 0.68);

    return Scaffold(
      backgroundColor: DS.background(context),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(DS.s16, DS.s16, DS.s16, DS.s32),
          children: [
            // Outer Ardeo-style soft container framing the streak & goal tiles
            Container(
              padding: const EdgeInsets.all(DS.s12),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF191512)
                    : Color.lerp(DS.surface(context), DS.primary, 0.05)!,
                borderRadius: BorderRadius.circular(DS.rXl + 4),
                border: Border.all(color: DS.border(context), width: 1),
              ),
              child: Column(
                children: [
                  // 1. ORANGE FIRE STREAK TILE
                  _OrangeStreakTile(
                    bgColor: streakTileBg,
                    fgColor: onStreakTile,
                    mutedColor: onStreakMuted,
                    streak: streak,
                    last7: last7,
                    today: today,
                    activeLast7: activeLast7,
                    lang: lang,
                    onPreviewCelebration: kDebugMode
                        ? () => showDailyStreakCelebration(
                              context,
                              streak: streak,
                              wasThawed: streak.thawedIndices.isNotEmpty,
                            )
                        : null,
                  ),

                  const SizedBox(height: DS.s12),

                  // 2. DEEP CHARCOAL WEEKLY GOAL TILE (editable in place)
                  _WeeklyGoalTile(
                    bgColor: goalTileBg,
                    fgColor: onGoalTile,
                    mutedColor: onGoalMuted,
                    goalDays: _weeklyGoalDays,
                    activeLast7: activeLast7,
                    pct: goalPct,
                    remainingDays: remainingDays,
                    totalDays: streak.totalBricks,
                    editing: _editingGoal,
                    onToggleEdit: () =>
                        setState(() => _editingGoal = !_editingGoal),
                    onGoalChange: _setGoal,
                  ),

                  const SizedBox(height: DS.s12),

                  // 3. INTERACTIVE MULTI-WEEK HEATMAP CARD
                  _HeatmapCard(
                    streak: streak,
                    today: today,
                    selectedDate: _selectedDate,
                    onSelectDate: (d) => setState(() => _selectedDate = d),
                    lang: lang,
                  ),
                ],
              ),
            ),

            if (streak.isFrozen) ...[
              const SizedBox(height: DS.s12),
              Container(
                padding: const EdgeInsets.all(DS.s12),
                decoration: BoxDecoration(
                  color: DS.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(DS.rMd),
                  border: Border.all(
                    color: DS.primary.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      LucideIcons.flame,
                      size: 18,
                      color: DS.primary,
                    ),
                    const SizedBox(width: DS.s8),
                    Expanded(
                      child: Text(
                        t(context, Str.streakFrozenBanner),
                        style: DS.caption(
                          context,
                          color: DS.textPrimary(context),
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OrangeStreakTile extends StatelessWidget {
  const _OrangeStreakTile({
    required this.bgColor,
    required this.fgColor,
    required this.mutedColor,
    required this.streak,
    required this.last7,
    required this.today,
    required this.activeLast7,
    required this.lang,
    this.onPreviewCelebration,
  });

  final Color bgColor;
  final Color fgColor;
  final Color mutedColor;
  final StreakState streak;
  final List<DateTime> last7;
  final DateTime today;
  final int activeLast7;
  final String lang;
  final VoidCallback? onPreviewCelebration;

  @override
  Widget build(BuildContext context) {
    final checkedInToday = streak.brickPlacedToday;

    return Container(
      padding: const EdgeInsets.all(DS.s16 + 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(DS.rXl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top label + Best streak badge
          Row(
            children: [
              Expanded(
                child: Text(
                  checkedInToday
                      ? t(context, Str.streakCheckedIn)
                      : t(context, Str.streakKeepGoing),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: mutedColor,
                  ),
                ),
              ),
              if (onPreviewCelebration != null)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  tooltip: 'Preview celebration',
                  icon: Icon(
                    LucideIcons.partyPopper,
                    size: 15,
                    color: mutedColor,
                  ),
                  onPressed: onPreviewCelebration,
                ),
              const SizedBox(width: DS.s4),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: fgColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.trophy, size: 12.5, color: fgColor),
                    const SizedBox(width: 5),
                    Text(
                      '${t(context, Str.streakBest)} ${streak.bestStreak}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: fgColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: DS.s12),

          // Hero counter with orange fire icon
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${streak.currentStreak}',
                style: TextStyle(
                  fontSize: 72,
                  height: 0.92,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -3,
                  color: fgColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: DS.s12),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: fgColor.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.local_fire_department_rounded,
                        size: 24,
                        color: fgColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      t(context, Str.streakTitle),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: DS.s24),

          // This week vertical bars
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${t(context, Str.streakThisWeek)} · $activeLast7/7',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: mutedColor,
                ),
              ),
              Text(
                checkedInToday ? '✓' : '•',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: fgColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: DS.s8),
          Row(
            children: [
              for (var i = 0; i < last7.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: _WeekBarCell(
                    label: last7[i].isAtSameMomentAs(today)
                        ? _todayShort(lang)
                        : _weekdayTwo(last7[i].weekday - 1, lang),
                    active: streak.isDateActive(last7[i]),
                    isToday: last7[i].isAtSameMomentAs(today),
                    fgColor: fgColor,
                    mutedColor: mutedColor,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _WeekBarCell extends StatelessWidget {
  const _WeekBarCell({
    required this.label,
    required this.active,
    required this.isToday,
    required this.fgColor,
    required this.mutedColor,
  });

  final String label;
  final bool active;
  final bool isToday;
  final Color fgColor;
  final Color mutedColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 58,
          decoration: BoxDecoration(
            color: fgColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
            border: isToday
                ? Border.all(color: fgColor, width: 1.5)
                : null,
          ),
          clipBehavior: Clip.antiAlias,
          alignment: Alignment.bottomCenter,
          child: AnimatedFractionallySizedBox(
            duration: const Duration(milliseconds: 520),
            curve: Curves.easeOutCubic,
            heightFactor: active ? 1.0 : (isToday ? 0.18 : 0.10),
            widthFactor: 1.0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: active ? fgColor : fgColor.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: isToday ? fgColor : mutedColor,
          ),
        ),
      ],
    );
  }
}

class _WeeklyGoalTile extends StatelessWidget {
  const _WeeklyGoalTile({
    required this.bgColor,
    required this.fgColor,
    required this.mutedColor,
    required this.goalDays,
    required this.activeLast7,
    required this.pct,
    required this.remainingDays,
    required this.totalDays,
    required this.editing,
    required this.onToggleEdit,
    required this.onGoalChange,
  });

  final Color bgColor;
  final Color fgColor;
  final Color mutedColor;
  final int goalDays;
  final int activeLast7;
  final double pct;
  final int remainingDays;
  final int totalDays;
  final bool editing;
  final VoidCallback onToggleEdit;
  final ValueChanged<int> onGoalChange;

  @override
  Widget build(BuildContext context) {
    final pctInt = (pct * 100).round();

    return Container(
      padding: const EdgeInsets.all(DS.s16 + 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(DS.rXl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Weekly goal',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: mutedColor,
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: onToggleEdit,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: fgColor.withValues(alpha: 0.24),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    editing ? LucideIcons.x : LucideIcons.pencil,
                    size: 14,
                    color: fgColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: DS.s12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: editing
                ? Column(
                    key: const ValueKey('edit'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Days per week',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: mutedColor,
                        ),
                      ),
                      const SizedBox(height: DS.s12),
                      Row(
                        children: [
                          _CircleStepBtn(
                            icon: LucideIcons.minus,
                            enabled: goalDays > 1,
                            fgColor: fgColor,
                            onTap: () => onGoalChange(goalDays - 1),
                          ),
                          Expanded(
                            child: Center(
                              child: Text(
                                '$goalDays',
                                style: TextStyle(
                                  fontSize: 46,
                                  height: 1,
                                  fontWeight: FontWeight.w600,
                                  color: fgColor,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          _CircleStepBtn(
                            icon: LucideIcons.plus,
                            enabled: goalDays < 7,
                            fgColor: fgColor,
                            onTap: () => onGoalChange(goalDays + 1),
                          ),
                        ],
                      ),
                      const SizedBox(height: DS.s16),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: fgColor,
                          foregroundColor: bgColor,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 10,
                          ),
                        ),
                        onPressed: onToggleEdit,
                        icon: const Icon(LucideIcons.check, size: 15),
                        label: const Text(
                          'Done',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  )
                : Column(
                    key: const ValueKey('view'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      '$pctInt',
                                      style: TextStyle(
                                        fontSize: 52,
                                        height: 1,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: -2,
                                        color: fgColor,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      '%',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: mutedColor,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: DS.s8),
                                Text(
                                  '$activeLast7 of $goalDays days, last 7 days',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: mutedColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 96,
                            height: 96,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                TweenAnimationBuilder<double>(
                                  tween: Tween<double>(begin: 0, end: pct),
                                  duration: const Duration(milliseconds: 700),
                                  curve: Curves.easeOutCubic,
                                  builder: (context, value, _) {
                                    return CustomPaint(
                                      size: const Size(96, 96),
                                      painter: _GoalRingPainter(
                                        progress: value,
                                        trackColor:
                                            fgColor.withValues(alpha: 0.14),
                                        accentColor: DS.primary,
                                      ),
                                    );
                                  },
                                ),
                                const Icon(
                                  Icons.local_fire_department_rounded,
                                  size: 26,
                                  color: DS.primary,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: DS.s16),
                      Container(
                        padding: const EdgeInsets.only(top: DS.s12),
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(
                              color: fgColor.withValues(alpha: 0.14),
                              width: 1,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'To go',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: mutedColor,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: DS.primary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        remainingDays == 0
                                            ? 'Goal met'
                                            : '$remainingDays ${remainingDays == 1 ? 'day' : 'days'}',
                                        style: TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                          color: fgColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t(context, Str.streakTotalDays),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: mutedColor,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '$totalDays days',
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: fgColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _CircleStepBtn extends StatelessWidget {
  const _CircleStepBtn({
    required this.icon,
    required this.enabled,
    required this.fgColor,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final Color fgColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.35,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: enabled ? onTap : null,
        child: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: fgColor.withValues(alpha: 0.12),
          ),
          child: Icon(icon, size: 18, color: fgColor),
        ),
      ),
    );
  }
}

class _GoalRingPainter extends CustomPainter {
  _GoalRingPainter({
    required this.progress,
    required this.trackColor,
    required this.accentColor,
  });

  final double progress;
  final Color trackColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const stroke = 10.0;
    final radius = (math.min(size.width, size.height) - stroke) / 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..strokeWidth = stroke
        ..style = PaintingStyle.stroke,
    );

    if (progress > 0) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * progress.clamp(0.0, 1.0),
        false,
        Paint()
          ..color = accentColor
          ..strokeWidth = stroke
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GoalRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.accentColor != accentColor;
  }
}

class _HeatmapCard extends StatelessWidget {
  const _HeatmapCard({
    required this.streak,
    required this.today,
    required this.selectedDate,
    required this.onSelectDate,
    required this.lang,
  });

  final StreakState streak;
  final DateTime today;
  final DateTime? selectedDate;
  final ValueChanged<DateTime?> onSelectDate;
  final String lang;

  static const double _cell = 15.0;
  static const double _gap = 4.0;
  static const double _rowLabelW = 30.0;

  @override
  Widget build(BuildContext context) {
    final isDark = DS.isDark(context);
    final emptyCell = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.065);

    return Container(
      padding: const EdgeInsets.all(DS.s16),
      decoration: DS.card(context, radius: DS.rXl),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final availW = constraints.maxWidth - _rowLabelW;
          final cols = math.max(
            10,
            math.min(20, ((availW + _gap) / (_cell + _gap)).floor()),
          );

          // Build Monday-first weeks ending with today's week
          final lead = (today.weekday - 1) % 7; // Mon=0..Sun=6
          final totalDays = (cols - 1) * 7 + lead + 1;
          final startDay = today.subtract(Duration(days: totalDays - 1));
          final activeInWindow = List.generate(
            totalDays,
            (i) => startDay.add(Duration(days: i)),
          ).where(streak.isDateActive).length;

          // Month labels over the first column starting in each month
          final monthLabels = <({int col, String text})>[];
          for (var c = 0; c < cols; c++) {
            final colStart = startDay.add(Duration(days: c * 7));
            final prev = monthLabels.isNotEmpty ? monthLabels.last : null;
            if (c == 0 ? colStart.day <= 21 : colStart.day <= 7) {
              if (prev == null || c - prev.col >= 3) {
                monthLabels.add((col: c, text: _monthShort(colStart.month)));
              }
            }
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Last $cols weeks',
                          style: DS.subheading(context),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Every day you studied',
                          style: DS.caption(context),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Active days',
                        style: DS.label(
                          context,
                          color: DS.textSecondary(context),
                        ).copyWith(fontSize: 10),
                      ),
                      Text(
                        '$activeInWindow',
                        style: DS.subheading(context).copyWith(fontSize: 17),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: DS.s12),

              // Month labels row
              SizedBox(
                height: 16,
                child: Padding(
                  padding: const EdgeInsets.only(left: _rowLabelW),
                  child: Stack(
                    children: [
                      for (final m in monthLabels)
                        Positioned(
                          left: m.col * ((availW + _gap) / cols),
                          top: 0,
                          child: Text(
                            m.text,
                            style: DS.label(
                              context,
                              color: DS.textSecondary(context),
                            ).copyWith(fontSize: 10),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 4),

              // Weekday labels + grid
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: _rowLabelW,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var r = 0; r < 7; r++) ...[
                          if (r > 0) const SizedBox(height: _gap),
                          SizedBox(
                            height: _cell,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                r == 0
                                    ? 'Mon'
                                    : r == 2
                                        ? 'Wed'
                                        : r == 4
                                            ? 'Fri'
                                            : '',
                                style: DS.label(
                                  context,
                                  color: DS.textSecondary(context),
                                ).copyWith(fontSize: 9.5),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (var c = 0; c < cols; c++)
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: c < cols - 1 ? _gap : 0,
                              ),
                              child: Column(
                                children: [
                                  for (var r = 0; r < 7; r++) ...[
                                    if (r > 0) const SizedBox(height: _gap),
                                    Builder(builder: (context) {
                                      final offset = c * 7 + r;
                                      final date =
                                          startDay.add(Duration(days: offset));
                                      if (date.isAfter(today)) {
                                        return const SizedBox(height: _cell);
                                      }
                                      final active = streak.isDateActive(date);
                                      final isToday =
                                          date.isAtSameMomentAs(today);
                                      final isSelected = selectedDate != null &&
                                          date.isAtSameMomentAs(selectedDate!);
                                      final cellColor = active
                                          ? DS.primary
                                          : emptyCell;
                                      return GestureDetector(
                                        onTap: () => onSelectDate(
                                          isSelected ? null : date,
                                        ),
                                        child: Container(
                                          height: _cell,
                                          decoration: BoxDecoration(
                                            color: cellColor,
                                            borderRadius:
                                                BorderRadius.circular(4),
                                            border: isSelected
                                                ? Border.all(
                                                    color:
                                                        DS.textPrimary(context),
                                                    width: 1.8,
                                                  )
                                                : (isToday
                                                    ? Border.all(
                                                        color: DS.textPrimary(
                                                                context)
                                                            .withValues(
                                                          alpha: 0.55,
                                                        ),
                                                        width: 1.3,
                                                      )
                                                    : null),
                                          ),
                                        ),
                                      );
                                    }),
                                  ],
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: DS.s12),

              // Readout + orange legend
              Row(
                children: [
                  Expanded(
                    child: Text(
                      selectedDate != null
                          ? '${_fullDateLabel(selectedDate!)}: ${streak.isDateActive(selectedDate!) ? 'Studied' : 'Rest day'}'
                          : 'Tap a day to inspect',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DS.caption(context).copyWith(fontSize: 11.5),
                    ),
                  ),
                  const SizedBox(width: DS.s8),
                  Text(
                    'Less',
                    style: DS.label(
                      context,
                      color: DS.textSecondary(context),
                    ).copyWith(fontSize: 10),
                  ),
                  const SizedBox(width: 5),
                  for (final alpha in const [0.0, 0.30, 0.55, 0.80, 1.0]) ...[
                    Container(
                      width: 11,
                      height: 11,
                      margin: const EdgeInsets.only(right: 3),
                      decoration: BoxDecoration(
                        color: alpha == 0.0
                            ? emptyCell
                            : DS.primary.withValues(alpha: alpha),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ],
                  const SizedBox(width: 2),
                  Text(
                    'More',
                    style: DS.label(
                      context,
                      color: DS.textSecondary(context),
                    ).copyWith(fontSize: 10),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

String _todayShort(String lang) {
  if (lang == 'ar') return 'اليوم';
  if (lang == 'de') return 'Heute';
  if (lang == 'es') return 'Hoy';
  return 'Today';
}

String _weekdayTwo(int mondayIndex, String lang) {
  if (lang == 'ar') {
    const ar = ['إث', 'ثل', 'أر', 'خم', 'جم', 'سب', 'أح'];
    return ar[mondayIndex];
  }
  if (lang == 'de') {
    const de = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
    return de[mondayIndex];
  }
  if (lang == 'es') {
    const es = ['Lu', 'Ma', 'Mi', 'Ju', 'Vi', 'Sá', 'Do'];
    return es[mondayIndex];
  }
  const en = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];
  return en[mondayIndex];
}

String _monthShort(int month) {
  const mon = [
    '',
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return mon[month.clamp(1, 12)];
}

String _fullDateLabel(DateTime d) {
  const dow = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return '${dow[d.weekday - 1]}, ${d.day} ${_monthShort(d.month)}';
}
