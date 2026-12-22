import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:deutschy/src/features/study/data/content_repository.dart';
import 'package:deutschy/src/features/study/domain/curriculum_models.dart';
import 'package:deutschy/src/features/study/domain/exercise_localizer.dart';

void main() {
  late ContentRepository repo;
  late Map<String, dynamic> baseData;
  late Map<String, dynamic> a2Data;
  late Map<String, dynamic> manifestClips;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    baseData = jsonDecode(
      File('assets/deutschy_content.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    a2Data = jsonDecode(
      File('assets/curriculum/level_a2.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final manifest = jsonDecode(
      File('assets/audio/manifest.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    manifestClips = (manifest['clips'] as Map<String, dynamic>?) ?? {};

    repo = ContentRepository();
    repo.loadFromData(baseData);
    repo.mergeFromData(a2Data);
  });

  group('Level A2 (Units 15–24) Integration & Integrity Tests', () {
    test('all 10 A2 units (15–24) load alongside Intro & A1 with zero unit-number collision', () {
      final a1Units = repo.getUnitsForLevel('A1');
      final a2Units = repo.getUnitsForLevel('A2');

      expect(a1Units.any((u) => u.unitNumber == 13), isTrue);
      expect(a1Units.any((u) => u.unitNumber == 14), isTrue);
      expect(a2Units.length, equals(10));
      for (var num = 15; num <= 24; num++) {
        expect(a2Units.any((u) => u.unitNumber == num), isTrue,
            reason: 'Missing A2 Unit $num');
      }
    });

    test('all A2 vocabulary lessons have 7 Learn Cards with tap-to-translate metadata', () {
      final a2Lessons = repo.getLessonsForLevel('A2');
      final vocabLessons = a2Lessons
          .where((l) => l.type == LessonType.vocabulary && l.titleDe.startsWith('Wortschatz'))
          .toList();
      expect(vocabLessons.length, equals(20));

      for (final lesson in vocabLessons) {
        final cards = repo.getLearnCardsForLesson(lesson.id);
        expect(cards.length, equals(7), reason: 'Lesson ${lesson.id} card count');
        for (final card in cards) {
          final wt = card.dataJson['word_translations'];
          expect(wt is Map && wt.isNotEmpty, isTrue,
              reason: 'Card ${card.id} missing word_translations');
          expect((card.localizedTranslation('en') ?? '').isNotEmpty, isTrue);
          expect((card.localizedTranslation('es') ?? '').isNotEmpty, isTrue);
          expect(card.translationAr, contains('\u2066'));
          expect(card.translationAr, contains('\u2069'));
        }
      }
    });

    test('all 140 A2 words introduce zero duplicate lemmas vs Intro/A1 or each other', () {
      String cleanLemma(String raw) {
        final stripped = raw.trim().replaceFirst(
            RegExp(r'^(der|die|das|sich)\s+', caseSensitive: false), '');
        return stripped.split('/').first.split(',').first.trim().toLowerCase();
      }

      final baseLemmas = <String>{};
      for (final w in (baseData['words'] as List).cast<Map<String, dynamic>>()) {
        final l = (w['lemma'] as String?) ?? '';
        if (l.isNotEmpty) baseLemmas.add(cleanLemma(l));
      }
      for (final c in (baseData['learn_cards'] as List).cast<Map<String, dynamic>>()) {
        final dj = c['data_json'] as Map<String, dynamic>?;
        final ch = (dj?['chunk_de'] as String?)?.trim() ?? '';
        if (ch.isNotEmpty && ch.split(' ').length <= 2) {
          baseLemmas.add(cleanLemma(ch));
        }
      }

      final a2Words = (a2Data['words'] as List).cast<Map<String, dynamic>>();
      expect(a2Words.length, equals(140));
      final seenA2 = <String>{};
      for (final w in a2Words) {
        final cl = cleanLemma(w['lemma'] as String);
        expect(baseLemmas.contains(cl), isFalse,
            reason: 'A2 word "${w['lemma']}" duplicates Intro/A1');
        expect(seenA2.add(cl), isTrue,
            reason: 'A2 word "${w['lemma']}" duplicated within A2');
      }
    });

    test('all A2 grammar and text lessons have structured contentJson and 0 leaked answers', () {
      final a2Lessons = repo.getLessonsForLevel('A2');
      expect(a2Lessons.length, equals(71));

      for (final l in a2Lessons) {
        if (l.type == LessonType.grammar) {
          expect(l.parsedGrammarData, isNotNull,
              reason: 'Grammar lesson ${l.id} missing parsedGrammarData');
          expect(l.parsedGrammarData!.examples.isNotEmpty, isTrue);
        } else if (l.type == LessonType.text) {
          expect(l.contentJson, isNotNull);
          final parsed = jsonDecode(l.contentJson!) as Map<String, dynamic>;
          expect((parsed['sentences'] as List).isNotEmpty, isTrue);
          expect((parsed['questions'] as List).isNotEmpty, isTrue);
        }

        final exs = repo.getExercisesForLesson(l.id);
        for (final ex in exs) {
          final pj = ex.promptJson;
          final qDe = (pj['de'] as String?) ?? '';
          final qEs = (pj['question_es'] as String?) ?? '';
          final qAr = (pj['question_ar'] as String?) ?? '';
          final hasLeak = RegExp(r'___[^()]*\([^)]+\)').hasMatch(qDe) &&
              qDe.contains('(${ex.correctAnswer})');
          expect(hasLeak, isFalse, reason: 'Exercise ${ex.id} leaks answer');
          expect(qEs.isNotEmpty, isTrue,
              reason: 'Exercise ${ex.id} missing question_es');
          expect(qAr, contains('\u2066'));
          expect(qAr, contains('\u2069'));
        }
      }
    });

    test('A2 match_pairs options dynamically localize into Arabic and Spanish', () {
      expect(ExerciseLocalizer.localizeOption('instruction', 'ar'), contains('التعليمات'));
      expect(ExerciseLocalizer.localizeOption('instruction', 'es'), equals('la instrucción'));
      expect(ExerciseLocalizer.localizeOption('public announcement', 'ar'), contains('إعلان صوتي'));
      expect(ExerciseLocalizer.localizeOption('to justify / give reasons', 'ar'), contains('يبرّر'));

      for (final l in repo.getLessonsForLevel('A2')) {
        for (final ex in repo.getExercisesForLesson(l.id)) {
          if (ex.exerciseType == 'match_pairs') {
            expect(ExerciseLocalizer.shouldLocalizeOptions(ex), isTrue,
                reason: 'A2 match_pairs ex ${ex.id} options should localize');
          }
        }
      }
    });

    test('every A2 Learn Card and reading passage audio text exists in manifest.json and on disk', () {
      final manifestTexts = <String, String>{};
      for (final entry in manifestClips.values) {
        if (entry is Map<String, dynamic>) {
          final txt = (entry['text'] as String?)?.trim();
          final file = entry['file'] as String?;
          if (txt != null && file != null) {
            manifestTexts[txt] = file;
          }
        }
      }

      for (final l in repo.getLessonsForLevel('A2')) {
        for (final card in repo.getLearnCardsForLesson(l.id)) {
          for (final txt in [card.chunkDe, card.exampleSentenceDe]) {
            if (txt != null && txt.trim().isNotEmpty) {
              final file = manifestTexts[txt.trim()];
              expect(file, isNotNull, reason: 'Missing audio in manifest for "$txt"');
              expect(File('assets/audio/$file').existsSync(), isTrue,
                  reason: 'Missing MP3 file assets/audio/$file');
            }
          }
        }
      }
    });
  });
}
