import 'dart:math';

import '../data/content_repository.dart';
import 'curriculum_models.dart';

/// Builds dynamic, anti-guessing question sets for unit and level tests.
///
/// Instead of replaying the same fixed list of questions on every attempt,
/// [buildSessionExercises] draws from the unit's (or level's) entire exercise
/// pool, mixes written `type_fill_blank` prompts with audio/choice items, and
/// shuffles both selection and order per attempt.
class UnitTestEngine {
  UnitTestEngine._();

  static const int defaultTestQuestionCount = 15;
  static const double defaultTestPassThreshold = 0.80;

  /// Returns the effective pass threshold (0.0–1.0) for [lesson].
  static double effectivePassThreshold(CurriculumLesson lesson) {
    if (lesson.type == LessonType.unitTest || lesson.type == LessonType.levelTest) {
      return lesson.passThreshold > defaultTestPassThreshold
          ? lesson.passThreshold
          : defaultTestPassThreshold;
    }
    return lesson.passThreshold;
  }

  /// Builds the exercise list for one lesson attempt.
  ///
  /// Regular lessons keep their authored `sortOrder`. Unit tests and level tests
  /// dynamically sample from the broader unit/level pool using [random].
  static List<CurriculumExercise> buildSessionExercises({
    required ContentRepository repo,
    required CurriculumLesson lesson,
    Random? random,
    int targetCount = defaultTestQuestionCount,
  }) {
    final baseExercises = repo.getExercisesForLesson(lesson.id);
    if (lesson.type != LessonType.unitTest && lesson.type != LessonType.levelTest) {
      return baseExercises;
    }

    final rng = random ?? Random();
    final poolById = <int, CurriculumExercise>{};

    for (final ex in baseExercises) {
      poolById[ex.id] = ex;
    }

    // Expand pool across all sibling lessons in the same unit (or level for levelTest)
    final siblingLessons = lesson.type == LessonType.levelTest
        ? repo.getLessonsForLevel(lesson.level)
        : (lesson.unitId != null
            ? repo.getLessonsForUnit(lesson.unitId!)
            : const <CurriculumLesson>[]);

    for (final sibling in siblingLessons) {
      for (final ex in repo.getExercisesForLesson(sibling.id)) {
        if (ex.exerciseType == 'repeat_prompt') continue;
        poolById.putIfAbsent(ex.id, () => ex);
      }
    }

    if (poolById.isEmpty) return baseExercises;

    // Deduplicate by (correctAnswer + prompt de) so identical drills don't repeat in one test
    final seenSignatures = <String>{};
    final writtenPool = <CurriculumExercise>[];
    final choicePool = <CurriculumExercise>[];

    for (final ex in poolById.values) {
      final sig = '${ex.exerciseType}|${ex.correctAnswer.trim().toLowerCase()}|${ex.promptJson['de'] ?? ex.prompt}';
      if (!seenSignatures.add(sig)) continue;

      final isWritten = ex.exerciseType == 'type_fill_blank' &&
          (ex.options == null || ex.options!.isEmpty);
      if (isWritten) {
        writtenPool.add(ex);
      } else {
        choicePool.add(ex);
      }
    }

    writtenPool.shuffle(rng);
    choicePool.shuffle(rng);

    final desiredTotal = min(targetCount, writtenPool.length + choicePool.length);
    // Reserve up to ~40% of the test for non-guessable written items when available
    final writtenQuota = min(writtenPool.length, max(1, (desiredTotal * 0.4).round()));

    final selected = <CurriculumExercise>[
      ...writtenPool.take(writtenQuota),
    ];

    final remainingNeeded = desiredTotal - selected.length;
    selected.addAll(choicePool.take(remainingNeeded));

    // If choicePool had fewer than remainingNeeded, top up from writtenPool
    if (selected.length < desiredTotal && writtenPool.length > writtenQuota) {
      selected.addAll(writtenPool.skip(writtenQuota).take(desiredTotal - selected.length));
    }

    selected.shuffle(rng);
    return selected;
  }
}

