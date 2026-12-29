import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_flutter/lucide_flutter.dart';

import '../../../core/config/app_locale.dart';
import '../../../core/i18n/strings.dart';
import '../../../core/i18n/translations.dart';
import '../../../core/theme/design_system.dart';
import '../data/streak_provider.dart';
import '../data/streak_tiers.dart';
import 'widgets/brick_milestone_dialog.dart';
import 'widgets/daily_streak_celebration.dart';

/// Brick Wall Streak screen built strictly on the unified [DS] tokens and
/// Lucide iconography.
class StreakScreen extends ConsumerStatefulWidget {
  const StreakScreen({super.key});

  @override
  ConsumerState<StreakScreen> createState() => _StreakScreenState();
}

class _StreakScreenState extends ConsumerState<StreakScreen> {
  bool _dialogShowing = false;

  void _maybeShowMilestoneDialog(BrickTier? tier) {
    if (tier == null || _dialogShowing) return;
    _dialogShowing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        _dialogShowing = false;
        return;
      }
      await showBrickMilestoneDialog(context, tier: tier);
      if (mounted) {
        await ref.read(streakProvider.notifier).dismissCelebration();
      }
      _dialogShowing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final streak = ref.watch(streakProvider);
    final lang = ref.watch(appLocaleProvider).languageCode;
    final currentTier = streak.currentTier;
    final nextTier = streak.nextTier;

    _maybeShowMilestoneDialog(streak.pendingCelebrationTier);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekDays = List.generate(
      7,
      (i) => today.subtract(Duration(days: 6 - i)),
    );

    return Scaffold(
      backgroundColor: DS.background(context),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(DS.s16, DS.s24, DS.s16, DS.s32),
          children: [
            // Centered hero counter
            Stack(
              alignment: Alignment.center,
              children: [
                Column(
                  children: [
                    Image.asset(
                      currentTier.assetPath,
                      width: 68,
                      height: 40,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.medium,
                    ),
                    const SizedBox(height: DS.s12),
                    Text(
                      '${streak.currentStreak}',
                      style: DS.display(context),
                    ),
                    const SizedBox(height: DS.s4),
                    Text(
                      t(context, Str.streakKeepGoing).toUpperCase(),
                      style: DS.label(
                        context,
                        color: DS.textSecondary(context),
                      ).copyWith(letterSpacing: 1.2),
                    ),
                    const SizedBox(height: DS.s8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: DS.s12,
                        vertical: DS.s4,
                      ),
                      decoration: BoxDecoration(
                        color: streak.brickPlacedToday
                            ? DS.success.withValues(alpha: 0.12)
                            : DS.surfaceMuted(context),
                        borderRadius: BorderRadius.circular(DS.rXl),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            streak.brickPlacedToday
                                ? LucideIcons.circleCheck
                                : LucideIcons.sparkles,
                            size: 13,
                            color: streak.brickPlacedToday
                                ? DS.success
                                : DS.textSecondary(context),
                          ),
                          const SizedBox(width: DS.s4),
                          Text(
                            streak.brickPlacedToday
                                ? t(context, Str.streakCheckedIn)
                                : t(context, brickTierLabelKey(currentTier)),
                            style: DS.caption(
                              context,
                              color: streak.brickPlacedToday
                                  ? DS.success
                                  : DS.textSecondary(context),
                            ).copyWith(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (kDebugMode)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: IconButton(
                      tooltip: 'Preview celebration',
                      icon: Icon(
                        LucideIcons.partyPopper,
                        size: 18,
                        color: DS.textSecondary(context),
                      ),
                      onPressed: () => showDailyStreakCelebration(
                        context,
                        streak: streak,
                        wasThawed: streak.thawedIndices.isNotEmpty,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: DS.s24),

            // Brick Wall card
            Container(
              padding: const EdgeInsets.all(DS.s16),
              decoration: DS.card(context, radius: DS.rLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(
                        LucideIcons.layoutGrid,
                        size: 16,
                        color: DS.primary,
                      ),
                      const SizedBox(width: DS.s8),
                      Expanded(
                        child: Text(
                          t(context, Str.streakTitle),
                          style: DS.subheading(context),
                        ),
                      ),
                      Text(
                        t(context, brickTierLabelKey(currentTier)),
                        style: DS.caption(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: DS.s12),
                  _BrickWallCanvas(
                    brickCount: streak.totalBricks,
                    brickPlacedToday: streak.brickPlacedToday,
                    isFrozen: streak.isFrozen,
                    thawedIndices: streak.thawedIndices,
                  ),
                  if (streak.isFrozen) ...[
                    const SizedBox(height: DS.s12),
                    Container(
                      padding: const EdgeInsets.all(DS.s12),
                      decoration: BoxDecoration(
                        color: BrickTier.coldAccent.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(DS.rMd),
                        border: Border.all(
                          color: BrickTier.coldAccent.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          Image.asset(
                            BrickTier.coldAssetPath,
                            width: 32,
                            height: 18,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(width: DS.s12),
                          Expanded(
                            child: Text(
                              t(context, Str.streakFrozenBanner),
                              style: DS.caption(
                                context,
                                color: DS.isDark(context)
                                    ? const Color(0xFF7DD3FC)
                                    : const Color(0xFF0369A1),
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

            const SizedBox(height: DS.s12),

            // Next Milestone card
            _NextMilestoneCard(
              totalBricks: streak.totalBricks,
              currentTier: currentTier,
              nextTier: nextTier,
            ),

            const SizedBox(height: DS.s12),

            // Minimal weekly indicator strip
            Container(
              padding: const EdgeInsets.all(DS.s16),
              decoration: DS.card(context, radius: DS.rLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t(context, Str.streakThisWeek),
                    style: DS.subheading(context),
                  ),
                  const SizedBox(height: DS.s16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (var i = 0; i < weekDays.length; i++)
                        _DayDot(
                          label: _weekdayShort(weekDays[i].weekday - 1, lang),
                          dayNumber: weekDays[i].day,
                          isActive: streak.isDateActive(weekDays[i]),
                          isToday: weekDays[i].isAtSameMomentAs(today),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: DS.s12),

            // Summary stat cards (neutral, clean hierarchy)
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: LucideIcons.trophy,
                    value: '${streak.bestStreak}',
                    label: t(context, Str.streakBest),
                  ),
                ),
                const SizedBox(width: DS.s12),
                Expanded(
                  child: _StatCard(
                    icon: LucideIcons.layers,
                    value: '${streak.totalBricks}',
                    label: t(context, Str.streakTotalDays),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _weekdayShort(int mondayIndex, String lang) {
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
    const en = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return en[mondayIndex];
  }
}

/// Visual staggered masonry brick wall built bottom-to-top.
class _BrickWallCanvas extends StatelessWidget {
  const _BrickWallCanvas({
    required this.brickCount,
    required this.brickPlacedToday,
    required this.isFrozen,
    required this.thawedIndices,
  });

  final int brickCount;
  final bool brickPlacedToday;
  final bool isFrozen;
  final Set<int> thawedIndices;

  static const int _cols = 6;
  static const int _minRows = 4;

  @override
  Widget build(BuildContext context) {
    final totalSlotsNeeded = brickCount + (brickPlacedToday ? 0 : 1);
    final rows = math.max(_minRows, (totalSlotsNeeded / _cols).ceil());

    return Container(
      padding: const EdgeInsets.all(DS.s8),
      decoration: BoxDecoration(
        color: DS.surfaceMuted(context),
        borderRadius: BorderRadius.circular(DS.rMd),
        border: Border.all(color: DS.border(context), width: 1),
      ),
      child: Column(
        children: [
          for (var rowFromTop = 0; rowFromTop < rows; rowFromTop++) ...[
            if (rowFromTop > 0) const SizedBox(height: DS.s4),
            _buildRow(context, rows - 1 - rowFromTop),
          ],
        ],
      ),
    );
  }

  Widget _buildRow(BuildContext context, int rowIndex) {
    final offset = rowIndex.isOdd;

    return Row(
      children: [
        if (offset)
          Expanded(
            flex: 1,
            child: _WallBrick(
              filled: (rowIndex * _cols) < brickCount,
              isNextSlot: false,
              isFrozenSlot: false,
              isThawed: thawedIndices.contains(rowIndex * _cols),
              shadeIndex: rowIndex + 1,
            ),
          ),
        for (var col = 0; col < _cols; col++) ...[
          if (col > 0 || offset) const SizedBox(width: DS.s4),
          Builder(builder: (context) {
            final slotIndex = rowIndex * _cols + col;
            final filled = slotIndex < brickCount;
            final isNext = !brickPlacedToday && slotIndex == brickCount;
            return Expanded(
              flex: 2,
              child: _WallBrick(
                filled: filled,
                isNextSlot: isNext,
                isFrozenSlot: isNext && isFrozen,
                isThawed: thawedIndices.contains(slotIndex),
                shadeIndex: slotIndex,
              ),
            );
          }),
        ],
        if (!offset) ...[
          const SizedBox(width: DS.s4),
          Expanded(
            flex: 1,
            child: _WallBrick(
              filled: (rowIndex * _cols + _cols - 1) < brickCount,
              isNextSlot: false,
              isFrozenSlot: false,
              isThawed: thawedIndices.contains(rowIndex * _cols + _cols - 1),
              shadeIndex: rowIndex + 2,
            ),
          ),
        ],
      ],
    );
  }
}

class _WallBrick extends StatelessWidget {
  const _WallBrick({
    required this.filled,
    required this.isNextSlot,
    required this.isFrozenSlot,
    required this.isThawed,
    required this.shadeIndex,
  });

  final bool filled;
  final bool isNextSlot;
  final bool isFrozenSlot;
  final bool isThawed;
  final int shadeIndex;

  @override
  Widget build(BuildContext context) {
    final brickNumber = shadeIndex + 1;
    final tier = BrickTier.forBrickNumber(brickNumber);

    if (filled) {
      final assetPath = isThawed ? BrickTier.fire.assetPath : tier.assetPath;
      return SizedBox(
        height: 26,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(DS.rSm / 2),
          child: Image.asset(
            assetPath,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
          ),
        ),
      );
    }

    if (isFrozenSlot) {
      return Container(
        height: 26,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(DS.rSm / 2),
          border: Border.all(
            color: BrickTier.coldAccent.withValues(alpha: 0.9),
            width: 1.5,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(DS.rSm / 2),
          child: Image.asset(
            BrickTier.coldAssetPath,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
          ),
        ),
      );
    }

    return Container(
      height: 26,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(DS.rSm / 2),
        color: isNextSlot
            ? DS.primary.withValues(alpha: 0.10)
            : DS.surface(context).withValues(alpha: DS.isDark(context) ? 0.3 : 0.7),
        border: Border.all(
          color: isNextSlot ? DS.primary : DS.border(context),
          width: isNextSlot ? 1.5 : 0.8,
        ),
      ),
      child: isNextSlot
          ? const Center(
              child: Icon(
                LucideIcons.plus,
                size: 13,
                color: DS.primary,
              ),
            )
          : null,
    );
  }
}

class _NextMilestoneCard extends StatelessWidget {
  const _NextMilestoneCard({
    required this.totalBricks,
    required this.currentTier,
    required this.nextTier,
  });

  final int totalBricks;
  final BrickTier currentTier;
  final BrickTier? nextTier;

  @override
  Widget build(BuildContext context) {
    if (nextTier == null) {
      return Container(
        padding: const EdgeInsets.all(DS.s16),
        decoration: DS.card(context, radius: DS.rLg),
        child: Row(
          children: [
            Image.asset(currentTier.assetPath, width: 32, height: 18),
            const SizedBox(width: DS.s12),
            Expanded(
              child: Text(
                t(context, Str.streakMaxTierReached),
                style: DS.subheading(context, color: DS.primary),
              ),
            ),
          ],
        ),
      );
    }

    final spanStart =
        currentTier == BrickTier.classic ? 0 : currentTier.requiredDays;
    final spanEnd = nextTier!.requiredDays;
    final progress =
        ((totalBricks - spanStart) / math.max(1, spanEnd - spanStart))
            .clamp(0.0, 1.0);
    final percent = (progress * 100).round();
    final remaining = math.max(0, spanEnd - totalBricks);
    final nextName = t(context, brickTierLabelKey(nextTier!));

    return Container(
      padding: const EdgeInsets.all(DS.s16),
      decoration: DS.card(context, radius: DS.rLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                LucideIcons.flame,
                size: 16,
                color: DS.primary,
              ),
              const SizedBox(width: DS.s8),
              Expanded(
                child: Text(
                  nextName,
                  style: DS.subheading(context),
                ),
              ),
              Image.asset(
                nextTier!.assetPath,
                width: 30,
                height: 17,
                fit: BoxFit.contain,
              ),
            ],
          ),
          const SizedBox(height: DS.s12),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(DS.rSm),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: DS.surfaceMuted(context),
                    valueColor: const AlwaysStoppedAnimation<Color>(DS.primary),
                  ),
                ),
              ),
              const SizedBox(width: DS.s12),
              Text(
                '$percent%',
                style: DS.caption(
                  context,
                  color: DS.textPrimary(context),
                ).copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: DS.s8),
          Text(
            t(context, Str.streakNextTierIn, args: ['$remaining', nextName]),
            style: DS.caption(context),
          ),
        ],
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.label,
    required this.dayNumber,
    required this.isActive,
    required this.isToday,
  });

  final String label;
  final int dayNumber;
  final bool isActive;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: DS.label(
            context,
            color: isToday ? DS.primary : DS.textSecondary(context),
          ),
        ),
        const SizedBox(height: DS.s4),
        Text(
          '$dayNumber',
          style: DS.caption(
            context,
            color: isToday ? DS.textPrimary(context) : DS.textSecondary(context),
          ).copyWith(fontWeight: isToday ? FontWeight.w700 : FontWeight.w500),
        ),
        const SizedBox(height: DS.s8),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive
                ? DS.primary
                : (isToday
                    ? DS.primary.withValues(alpha: 0.10)
                    : DS.surfaceMuted(context)),
            border: isToday && !isActive
                ? Border.all(color: DS.primary, width: 1.5)
                : (!isActive
                    ? Border.all(color: DS.border(context), width: 1)
                    : null),
          ),
          child: isActive
              ? const Icon(
                  LucideIcons.check,
                  size: 16,
                  color: Colors.white,
                )
              : null,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(DS.s16),
      decoration: DS.card(context, radius: DS.rLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: DS.surfaceMuted(context),
              borderRadius: BorderRadius.circular(DS.rMd),
            ),
            child: Icon(
              icon,
              size: 18,
              color: DS.textPrimary(context),
            ),
          ),
          const SizedBox(height: DS.s12),
          Text(
            value,
            style: DS.heading(context).copyWith(fontSize: 28),
          ),
          const SizedBox(height: DS.s4),
          Text(
            label,
            style: DS.caption(context),
          ),
        ],
      ),
    );
  }
}
