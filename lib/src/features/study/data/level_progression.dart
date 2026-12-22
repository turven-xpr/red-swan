import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/config/onboarding_pref.dart';

/// CEFR learning-path levels in curriculum order.  'Intro' is the
/// absolute-beginner section and maps to CEFR A0 for cloud sync.
const List<String> kCurriculumLevels = ['Intro', 'A1', 'A2', 'B1', 'B2'];

/// Maps a syllabus level code to the CEFR code stored in Supabase
/// (`profiles.current_level` / `passed_level` use 'A0'..'B2').
String cefrCodeForLevel(String syllabusLevel) {
  if (syllabusLevel == 'Intro') return 'A0';
  return syllabusLevel.toUpperCase();
}

/// Maps an onboarding [StartLevel] to the syllabus level code used by
/// the study path and content repository.
String syllabusLevelForStartLevel(StartLevel level) {
  switch (level) {
    case StartLevel.a0:
      return 'Intro';
    case StartLevel.a1:
      return 'A1';
    case StartLevel.a2:
      return 'A2';
    case StartLevel.b1:
      return 'B1';
    case StartLevel.b2:
      return 'B2';
  }
}

/// Level progression state — two deliberately separate concepts:
///
///   * [studyingLevel] — the level the learner is currently working
///     through.  Initialised from the onboarding start level and
///     advanced automatically when the learner passes that level's
///     gate test.
///   * [passedLevel]   — the highest level whose gate test has been
///     passed.  Monotonic: it can only move forward, never backwards.
///
/// Both persist to SharedPreferences so progress survives restarts
/// and works fully offline (cloud sync is layered on by callers).
class LevelProgression {
  const LevelProgression({this.studyingLevel, this.passedLevel});

  /// Syllabus code ('Intro', 'A1', 'A2', 'B1', 'B2') or null when the
  /// user has not chosen a level yet.
  final String? studyingLevel;

  /// Highest syllabus level whose gate test was passed, or null.
  final String? passedLevel;

  static const empty = LevelProgression();

  /// Index in [kCurriculumLevels], or -1 for null/unknown codes.
  static int levelIndex(String? level) {
    if (level == null) return -1;
    final idx = kCurriculumLevels.indexOf(level);
    return idx;
  }

  /// Whether [level]'s course has been completed (its gate passed,
  /// or a higher level's gate was passed).
  bool isPassed(String level) {
    final passedIdx = levelIndex(passedLevel);
    if (passedIdx < 0) return false;
    return levelIndex(level) >= 0 && levelIndex(level) <= passedIdx;
  }

  /// The next level after [level], or null at the top of the path.
  static String? nextLevelAfter(String level) {
    final idx = levelIndex(level);
    if (idx < 0 || idx >= kCurriculumLevels.length - 1) return null;
    return kCurriculumLevels[idx + 1];
  }
}

class LevelProgressionNotifier extends Notifier<LevelProgression> {
  static const _kStudyingKey = 'deutschy_studying_level_v1';
  static const _kPassedKey = 'deutschy_passed_level_v1';

  @override
  LevelProgression build() {
    _load();
    return LevelProgression.empty;
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      state = LevelProgression(
        studyingLevel: prefs.getString(_kStudyingKey),
        passedLevel: prefs.getString(_kPassedKey),
      );
    } catch (_) {
      // Tolerate storage failure in unit tests or unsupported environments
    }
  }

  /// Records a passed gate test for [level] (a syllabus code such as
  /// 'A2').  Returns the new [LevelProgression] so callers can sync
  /// the result to the cloud profile.
  ///
  /// Rules:
  ///   * [passedLevel] only moves forward — retaking an earlier gate
  ///     never downgrades it.
  ///   * [studyingLevel] advances to the next level only when the
  ///     learner was actually studying the level they just passed —
  ///     passing a review gate while studying a higher level leaves
  ///     the studying level untouched.
  LevelProgression recordGatePass(String level) {
    final passedIdx = LevelProgression.levelIndex(level);
    if (passedIdx < 0) return state;

    final currentPassedIdx = LevelProgression.levelIndex(state.passedLevel);
    final newPassed = currentPassedIdx >= passedIdx
        ? state.passedLevel
        : level;

    // Resolve the effective studying level (stored ?? onboarding).
    final onboarding = ref.read(onboardingPrefsProvider);
    final onboardingLevel = onboarding.startLevel == null
        ? null
        : syllabusLevelForStartLevel(onboarding.startLevel!);
    final studying = state.studyingLevel ??
        onboardingLevel ??
        kCurriculumLevels.first;

    var newStudying = studying;
    final studyingIdx = LevelProgression.levelIndex(studying);
    if (studyingIdx >= 0 && studyingIdx <= passedIdx) {
      newStudying = LevelProgression.nextLevelAfter(level) ?? level;
    }

    final next = LevelProgression(
      studyingLevel: newStudying,
      passedLevel: newPassed,
    );
    state = next;
    _persist(next);
    return next;
  }

  /// Manually sets the studying level (e.g. from a level picker).
  Future<void> setStudyingLevel(String level) async {
    if (LevelProgression.levelIndex(level) < 0) return;
    state = LevelProgression(
      studyingLevel: level,
      passedLevel: state.passedLevel,
    );
    await _persist(state);
  }

  Future<void> _persist(LevelProgression value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (value.studyingLevel != null) {
        await prefs.setString(_kStudyingKey, value.studyingLevel!);
      }
      if (value.passedLevel != null) {
        await prefs.setString(_kPassedKey, value.passedLevel!);
      }
    } catch (_) {
      // Tolerate storage failure
    }
  }
}

final levelProgressionProvider =
    NotifierProvider<LevelProgressionNotifier, LevelProgression>(
        LevelProgressionNotifier.new);

/// The level the learner is currently studying: the stored progression
/// choice, falling back to the onboarding start level, then 'Intro'.
final effectiveStudyingLevelProvider = Provider<String>((ref) {
  final prog = ref.watch(levelProgressionProvider);
  if (prog.studyingLevel != null) return prog.studyingLevel!;
  final onboarding = ref.watch(onboardingPrefsProvider);
  if (onboarding.startLevel != null) {
    return syllabusLevelForStartLevel(onboarding.startLevel!);
  }
  return kCurriculumLevels.first;
});
