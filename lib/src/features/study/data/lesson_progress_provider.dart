import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/config/supabase_config.dart';
import 'curriculum_srs_bridge.dart';

/// Tracks which lessons the user has completed/passed.
/// Persisted in SharedPreferences and synced to Supabase `user_lesson_progress`.
class LessonProgressNotifier extends Notifier<Set<int>> {
  static const _kCompletedKey = 'deutschy_completed_lessons_v1';

  @override
  Set<int> build() {
    _loadAndSync();
    return const {};
  }

  Future<void> _loadAndSync() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_kCompletedKey);
      if (list != null) {
        state = list.map((e) => int.tryParse(e)).whereType<int>().toSet();
      }
    } catch (_) {
      // Tolerate storage failure in unit tests or unsupported environments
    }
    await syncFromCloud();
  }

  /// Pulls completed lessons from Supabase and merges with local progress.
  Future<void> syncFromCloud() async {
    if (!SupabaseConfig.isConfigured) return;
    final su = SupabaseConfig.client.auth.currentUser;
    if (su == null) return;
    try {
      final rows = await SupabaseConfig.client
          .from('user_lesson_progress')
          .select('lesson_id')
          .eq('user_id', su.id);
      final cloudIds = <int>{};
      for (final row in rows) {
        final lid = (row['lesson_id'] as num?)?.toInt();
        if (lid != null) cloudIds.add(lid);
      }

      final localOnly = state.difference(cloudIds);
      if (localOnly.isNotEmpty) {
        await SupabaseConfig.client.from('user_lesson_progress').upsert(
              localOnly
                  .map((id) => {'user_id': su.id, 'lesson_id': id, 'score': 100})
                  .toList(),
              onConflict: 'user_id,lesson_id',
            );
      }

      final merged = {...state, ...cloudIds};
      if (merged.length != state.length) {
        state = merged;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList(
          _kCompletedKey,
          merged.map((id) => id.toString()).toList(),
        );
      }
    } catch (_) {
      // Offline or unauthenticated: local SharedPreferences remains intact.
    }
  }

  bool isCompleted(int lessonId) => state.contains(lessonId);

  Future<void> markLessonCompleted(int lessonId) async {
    if (state.contains(lessonId)) return;
    final next = Set<int>.from(state)..add(lessonId);
    state = next;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _kCompletedKey,
        next.map((id) => id.toString()).toList(),
      );
    } catch (_) {
      // Tolerate storage failure
    }

    if (SupabaseConfig.isConfigured) {
      final su = SupabaseConfig.client.auth.currentUser;
      if (su != null) {
        unawaited(
          SupabaseConfig.client.from('user_lesson_progress').upsert(
            {'user_id': su.id, 'lesson_id': lessonId, 'score': 100},
            onConflict: 'user_id,lesson_id',
          ).then((_) {}, onError: (_) {}),
        );
      }
    }

    // Bridge completed vocabulary lessons into the SRS pool.
    // ignore: unawaited_futures
    ref.read(curriculumSrsBridgeProvider).syncLessonToSrs(lessonId);
  }

  Future<void> resetProgress() async {
    state = const {};
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kCompletedKey);
    } catch (_) {
      // Tolerate
    }
  }
}

final lessonProgressProvider =
    NotifierProvider<LessonProgressNotifier, Set<int>>(LessonProgressNotifier.new);

