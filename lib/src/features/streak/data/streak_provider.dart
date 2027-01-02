import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/config/supabase_config.dart';
import 'streak_tiers.dart';

/// Which daily activity earned today's brick in the learning wall.
enum BrickSource { listening, reading, study }

/// Persisted daily Brick Wall streak state.
///
/// Completing ANY ONE of:
/// - Listening to an audio track
/// - Reading a book page
/// - Completing a lesson in Study
/// places a brick for that day.
///
/// If the learner misses 1+ days (e.g., away for 14 days), the wall does NOT
/// freeze all missed days — it freezes **one** single brick (`cold.png`).
/// Completing 1 task melts that frozen brick back into `fire.png`!
class StreakState {
  const StreakState({
    required this.currentStreak,
    required this.bestStreak,
    required this.activeDateKeys,
    this.dateSources = const {},
    this.celebratedTierIds = const {},
    this.thawedIndices = const {},
    this.isFrozen = false,
    this.pendingCelebrationTier,
    this.pendingDailyCelebration = false,
    this.pendingWasThawed = false,
    this.shouldShowDailyPrompt = false,
  });

  final int currentStreak;
  final int bestStreak;
  final Set<String> activeDateKeys;
  final Map<String, BrickSource> dateSources;
  final Set<String> celebratedTierIds;

  /// 0-based brick indices that were previously frozen (`cold.png`) and
  /// transformed back into `fire.png` when the learner returned.
  final Set<int> thawedIndices;

  /// True when the learner missed one or more full days and a single Cold
  /// Brick is currently holding/freezing their wall until they complete 1 task.
  final bool isFrozen;

  final BrickTier? pendingCelebrationTier;

  /// True right after completing a task that placed today's new brick,
  /// triggering the full-screen vibrant streak celebration popup + vibration.
  final bool pendingDailyCelebration;

  /// True if today's new brick melted a frozen Cold Brick into a Fire Brick.
  final bool pendingWasThawed;

  /// True on the first app open of the day when today's brick has not been
  /// laid yet and the daily reminder popup has not been shown today.
  final bool shouldShowDailyPrompt;

  static const StreakState empty = StreakState(
    currentStreak: 0,
    bestStreak: 0,
    activeDateKeys: {},
    dateSources: {},
    celebratedTierIds: {},
    thawedIndices: {},
    isFrozen: false,
    pendingDailyCelebration: false,
    pendingWasThawed: false,
    shouldShowDailyPrompt: false,
  );

  int get totalBricks => activeDateKeys.length;

  BrickTier get currentTier => BrickTier.currentForTotal(totalBricks);

  BrickTier? get nextTier => BrickTier.nextAfter(currentTier);

  bool get brickPlacedToday => activeDateKeys.contains(dateKey(DateTime.now()));

  BrickSource? get todaySource => dateSources[dateKey(DateTime.now())];

  bool isDateActive(DateTime date) => activeDateKeys.contains(dateKey(date));

  BrickSource? sourceForDate(DateTime date) => dateSources[dateKey(date)];

  static String dateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}

class StreakNotifier extends Notifier<StreakState> {
  static const String _kActiveDates = 'streak_active_dates_v1';
  static const String _kDateSources = 'streak_date_sources_v1';
  static const String _kBestStreak = 'streak_best_v1';
  static const String _kCelebratedTiers = 'streak_celebrated_tiers_v1';
  static const String _kThawedIndices = 'streak_thawed_indices_v1';
  static const String _kLastPromptDate = 'streak_last_prompt_date_v1';

  @override
  StreakState build() {
    _load();
    return StreakState.empty;
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedList = prefs.getStringList(_kActiveDates) ?? const <String>[];
      final activeSet = savedList.toSet();
      final savedBest = prefs.getInt(_kBestStreak) ?? 0;
      final celebrated =
          (prefs.getStringList(_kCelebratedTiers) ?? const <String>[]).toSet();
      final thawedRaw =
          prefs.getStringList(_kThawedIndices) ?? const <String>[];
      final thawedSet = thawedRaw
          .map((e) => int.tryParse(e))
          .whereType<int>()
          .toSet();

      final sources = <String, BrickSource>{};
      final rawSources = prefs.getString(_kDateSources);
      if (rawSources != null && rawSources.isNotEmpty) {
        final decoded = jsonDecode(rawSources);
        if (decoded is Map) {
          for (final entry in decoded.entries) {
            final parsed = _parseSource(entry.value?.toString());
            if (parsed != null) {
              sources[entry.key.toString()] = parsed;
            }
          }
        }
      }

      final frozen = _detectFrozen(activeSet);
      // The Cold Brick preserves the learner's wall across missed days, so
      // the streak counter always matches the bricks built on the wall.
      final current = activeSet.length;
      final best = current > savedBest ? current : savedBest;
      final unlockedTier = BrickTier.currentForTotal(activeSet.length);
      final pending = (unlockedTier != BrickTier.classic &&
              !celebrated.contains(unlockedTier.id))
          ? unlockedTier
          : null;

      final todayKey = StreakState.dateKey(DateTime.now());
      final lastPromptDate = prefs.getString(_kLastPromptDate);
      final shouldPrompt =
          !activeSet.contains(todayKey) && lastPromptDate != todayKey;

      state = StreakState(
        currentStreak: current,
        bestStreak: best,
        activeDateKeys: activeSet,
        dateSources: sources,
        celebratedTierIds: celebrated,
        thawedIndices: thawedSet,
        isFrozen: frozen,
        pendingCelebrationTier: pending,
        shouldShowDailyPrompt: shouldPrompt,
      );
    } catch (_) {
      // Keep default empty state when storage is unavailable.
    }
    await syncFromCloud();
  }

  /// Syncs streak summary (`current_streak`, `longest_streak`, `last_activity_date`)
  /// with Supabase `public.profiles`.
  Future<void> syncFromCloud() async {
    if (!SupabaseConfig.isConfigured) return;
    final su = SupabaseConfig.client.auth.currentUser;
    if (su == null) return;
    try {
      final row = await SupabaseConfig.client
          .from('profiles')
          .select('current_streak, longest_streak, last_activity_date')
          .eq('id', su.id)
          .maybeSingle();
      if (row == null) return;

      final cloudCurrent = (row['current_streak'] as num?)?.toInt() ?? 0;
      final cloudBest = (row['longest_streak'] as num?)?.toInt() ?? 0;
      final cloudLast = row['last_activity_date']?.toString();

      final nextDates = <String>{...state.activeDateKeys};
      if (cloudLast != null && cloudLast.isNotEmpty) {
        nextDates.add(cloudLast);
      }
      final mergedCurrent =
          cloudCurrent > state.currentStreak ? cloudCurrent : state.currentStreak;
      final mergedBest =
          cloudBest > state.bestStreak ? cloudBest : state.bestStreak;

      if (mergedCurrent != state.currentStreak ||
          mergedBest != state.bestStreak ||
          nextDates.length != state.activeDateKeys.length) {
        state = StreakState(
          currentStreak: mergedCurrent,
          bestStreak: mergedBest,
          activeDateKeys: nextDates,
          dateSources: state.dateSources,
          celebratedTierIds: state.celebratedTierIds,
          thawedIndices: state.thawedIndices,
          isFrozen: state.isFrozen,
          pendingCelebrationTier: state.pendingCelebrationTier,
          pendingDailyCelebration: state.pendingDailyCelebration,
          pendingWasThawed: state.pendingWasThawed,
          shouldShowDailyPrompt: state.shouldShowDailyPrompt,
        );
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList(_kActiveDates, nextDates.toList()..sort());
        await prefs.setInt(_kBestStreak, mergedBest);
      }
    } catch (_) {
      // Non-fatal offline fallback.
    }
  }

  /// Places today's brick earned from [source]. Returns `true` if this call
  /// laid a brand-new brick for today (false if today already had one).
  ///
  /// If the wall was frozen (`isFrozen == true`), completing this task melts
  /// the single Cold Brick into a **Fire Brick** (`fire.png`).
  Future<bool> recordBrick(BrickSource source) async {
    final todayKey = StreakState.dateKey(DateTime.now());
    final alreadyPlaced = state.activeDateKeys.contains(todayKey);
    final wasFrozen = state.isFrozen;

    final updatedDates = <String>{...state.activeDateKeys, todayKey};
    final updatedSources = <String, BrickSource>{
      ...state.dateSources,
      if (!alreadyPlaced) todayKey: source,
    };

    final updatedThawed = <int>{...state.thawedIndices};
    if (!alreadyPlaced && wasFrozen) {
      // The newly laid brick replaces the frozen slot with a Fire Brick.
      updatedThawed.add(updatedDates.length - 1);
    }

    final current = updatedDates.length;
    final best = current > state.bestStreak ? current : state.bestStreak;
    final previousTier = state.currentTier;
    final newTier = BrickTier.currentForTotal(updatedDates.length);

    BrickTier? pending = state.pendingCelebrationTier;
    if (!alreadyPlaced &&
        newTier != previousTier &&
        newTier != BrickTier.classic &&
        !state.celebratedTierIds.contains(newTier.id)) {
      pending = newTier;
    }

    state = StreakState(
      currentStreak: current,
      bestStreak: best,
      activeDateKeys: updatedDates,
      dateSources: updatedSources,
      celebratedTierIds: state.celebratedTierIds,
      thawedIndices: updatedThawed,
      isFrozen: false,
      pendingCelebrationTier: pending,
      pendingDailyCelebration: !alreadyPlaced,
      pendingWasThawed: !alreadyPlaced && wasFrozen,
    );

    if (!alreadyPlaced) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList(_kActiveDates, updatedDates.toList()..sort());
        await prefs.setInt(_kBestStreak, best);
        final serialized = updatedSources.map((k, v) => MapEntry(k, v.name));
        await prefs.setString(_kDateSources, jsonEncode(serialized));
        await prefs.setStringList(
          _kThawedIndices,
          (updatedThawed.toList()..sort()).map((e) => '$e').toList(),
        );
      } catch (_) {
        // In-memory state still reflects today's brick.
      }

      if (SupabaseConfig.isConfigured) {
        final su = SupabaseConfig.client.auth.currentUser;
        if (su != null) {
          unawaited(
            SupabaseConfig.client.from('profiles').upsert({
              'id': su.id,
              'current_streak': current,
              'longest_streak': best,
              'last_activity_date': todayKey,
              'updated_at': DateTime.now().toIso8601String(),
            }).then((_) {}, onError: (_) {}),
          );
        }
      }
    }

    return !alreadyPlaced;
  }

  /// Marks today's daily reminder popup as shown so it appears at most once
  /// per calendar day.
  Future<void> markDailyPromptShown() async {
    if (!state.shouldShowDailyPrompt) return;
    state = StreakState(
      currentStreak: state.currentStreak,
      bestStreak: state.bestStreak,
      activeDateKeys: state.activeDateKeys,
      dateSources: state.dateSources,
      celebratedTierIds: state.celebratedTierIds,
      thawedIndices: state.thawedIndices,
      isFrozen: state.isFrozen,
      pendingCelebrationTier: state.pendingCelebrationTier,
      pendingDailyCelebration: state.pendingDailyCelebration,
      pendingWasThawed: state.pendingWasThawed,
      shouldShowDailyPrompt: false,
    );

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _kLastPromptDate,
        StreakState.dateKey(DateTime.now()),
      );
    } catch (_) {
      // In-memory state already prevents re-showing this session.
    }
  }

  /// Clears the pending full-screen daily streak celebration flag.
  void dismissDailyCelebration() {
    if (!state.pendingDailyCelebration) return;
    state = StreakState(
      currentStreak: state.currentStreak,
      bestStreak: state.bestStreak,
      activeDateKeys: state.activeDateKeys,
      dateSources: state.dateSources,
      celebratedTierIds: state.celebratedTierIds,
      thawedIndices: state.thawedIndices,
      isFrozen: state.isFrozen,
      pendingCelebrationTier: state.pendingCelebrationTier,
      pendingDailyCelebration: false,
      pendingWasThawed: false,
    );
  }

  /// Marks the currently pending tier milestone popup as seen so it won't
  /// re-appear on subsequent visits.
  Future<void> dismissCelebration() async {
    final tier = state.pendingCelebrationTier;
    if (tier == null) return;

    final updatedCelebrated = <String>{...state.celebratedTierIds, tier.id};
    state = StreakState(
      currentStreak: state.currentStreak,
      bestStreak: state.bestStreak,
      activeDateKeys: state.activeDateKeys,
      dateSources: state.dateSources,
      celebratedTierIds: updatedCelebrated,
      thawedIndices: state.thawedIndices,
      isFrozen: state.isFrozen,
      pendingCelebrationTier: null,
    );

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _kCelebratedTiers,
        updatedCelebrated.toList()..sort(),
      );
    } catch (_) {
      // In-memory state already cleared pending celebration.
    }
  }

  /// True when the learner has at least one past brick, hasn't checked in
  /// today or yesterday, and therefore missed 1+ full days.
  bool _detectFrozen(Set<String> activeDates) {
    if (activeDates.isEmpty) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayKey = StreakState.dateKey(today);
    final yesterdayKey =
        StreakState.dateKey(today.subtract(const Duration(days: 1)));
    return !activeDates.contains(todayKey) &&
        !activeDates.contains(yesterdayKey);
  }

  static BrickSource? _parseSource(String? raw) {
    if (raw == null) return null;
    for (final s in BrickSource.values) {
      if (s.name == raw) return s;
    }
    return null;
  }
}

final streakProvider =
    NotifierProvider<StreakNotifier, StreakState>(StreakNotifier.new);
