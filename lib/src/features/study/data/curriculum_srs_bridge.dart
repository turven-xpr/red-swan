import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../data/local/app_database.dart';
import '../domain/curriculum_models.dart';
import 'content_repository.dart';

/// Bridges curriculum vocabulary into the SRS flashcard pool.
///
/// When a `vocabulary` lesson is completed, the words it teaches are
/// inserted into the Drift [Flashcards] table so they enter spaced
/// repetition alongside the seed decks.
///
/// Design constraints (per B1 plan):
///   * Gated — only fires for `LessonType.vocabulary`.  Grammar, text,
///     writing, review and test lessons never trigger it.
///   * Idempotent — words already present in the table (matched on the
///     German lemma) are skipped, so replaying or resuming a lesson can
///     never create duplicates.
///   * Triggered by the caller *after* the lesson is marked complete,
///     so partial progress never leaks words into review.
class CurriculumSrsBridge {
  CurriculumSrsBridge(this._ref);

  final Ref _ref;

  /// Syncs the vocabulary words taught by [lessonId] into the SRS pool.
  /// No-op for non-vocabulary lessons or when the repository/database
  /// is unavailable (e.g. unit tests without a Drift executor).
  Future<void> syncLessonToSrs(int lessonId) async {
    try {
      // Ensure curriculum content is loaded before lookups.
      await _ref.read(contentInitProvider.future);
      final repo = _ref.read(contentRepositoryProvider);
      final lesson = repo.getLessonById(lessonId);
      if (lesson == null || lesson.type != LessonType.vocabulary) return;

      final db = _ref.read(appDatabaseProvider);
      final existing = await db.allGermanTerms();

      final cards = <FlashcardsCompanion>[];
      final now = DateTime.now();
      for (final card in repo.getLearnCardsForLesson(lessonId)) {
        final wordId = card.wordId;
        if (wordId == null) continue;
        final word = repo.getWordById(wordId);
        if (word == null) continue;
        final lemma = word.lemma;
        if (existing.contains(lemma)) continue;
        existing.add(lemma); // dedupe within this batch too

        final data = card.dataJson;
        cards.add(FlashcardsCompanion.insert(
          german: lemma,
          english: word.translationEn,
          french: Value(word.translationEs),
          arabic: Value(word.translationAr),
          partOfSpeech: word.pos,
          exampleGerman: Value(
              data['example_sentence_de'] as String? ?? ''),
          exampleEnglish: Value(
              data['example_sentence_en'] as String? ?? ''),
          theme: Value(word.topic),
          level: Value(word.level),
          nextReviewDate: now,
        ));
      }

      if (cards.isNotEmpty) {
        await db.insertMany(cards);
      }
    } catch (_) {
      // SRS sync is best-effort: never block lesson completion on it.
    }
  }
}

final curriculumSrsBridgeProvider =
    Provider<CurriculumSrsBridge>((ref) => CurriculumSrsBridge(ref));
