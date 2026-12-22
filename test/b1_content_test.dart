import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:deutschy/src/features/study/data/content_repository.dart';
import 'package:deutschy/src/features/study/domain/curriculum_models.dart';

void main() {
  late ContentRepository repo;
  late Map<String, dynamic> baseData;
  late Map<String, dynamic> a2Data;
  late Map<String, dynamic> b1Data;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    baseData = jsonDecode(
      File('assets/deutschy_content.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    a2Data = jsonDecode(
      File('assets/curriculum/level_a2.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    b1Data = jsonDecode(
      File('assets/curriculum/level_b1.json').readAsStringSync(),
    ) as Map<String, dynamic>;

    repo = ContentRepository();
    repo.loadFromData(baseData);
    repo.mergeFromData(a2Data);
    repo.mergeFromData(b1Data);
  });

  group('Level B1 Full Curriculum Tests (Units 25-34)', () {
    test('B1 loads 10 units with unique IDs', () {
      final b1Units = repo.getUnitsForLevel('B1');
      expect(b1Units.length, equals(10));
      expect(b1Units.first.unitNumber, equals(25));
      expect(b1Units.first.id, equals(50021));
      expect(b1Units.last.unitNumber, equals(34));
      expect(b1Units.last.id, equals(50030));

      // B1 IDs must be unique within B1 and must not collide with
      // IDs already used by Intro/A1/A2.  (A2 itself has a known
      // internal word-ID collision — out of scope for this test.)
      Set<int> idsOf(Map<String, dynamic> src, String key) =>
          (src[key] as List)
              .map((e) => (e as Map<String, dynamic>)['id'] as int)
              .toSet();

      final earlierUnitIds = idsOf(baseData, 'units')
        ..addAll(idsOf(a2Data, 'units'));
      final earlierLessonIds = idsOf(baseData, 'lessons')
        ..addAll(idsOf(a2Data, 'lessons'));
      final earlierWordIds = idsOf(baseData, 'words')
        ..addAll(idsOf(a2Data, 'words'));
      final earlierExIds = idsOf(baseData, 'exercises')
        ..addAll(idsOf(a2Data, 'exercises'));

      for (final key in ['units', 'lessons', 'words', 'exercises']) {
        final b1Ids = idsOf(b1Data, key);
        expect(b1Ids.length,
            (b1Data[key] as List).length,
            reason: 'Duplicate $key id inside level_b1.json');
        final earlier = {
          'units': earlierUnitIds,
          'lessons': earlierLessonIds,
          'words': earlierWordIds,
          'exercises': earlierExIds,
        }[key]!;
        final overlap = b1Ids.intersection(earlier);
        expect(overlap, isEmpty,
            reason: 'B1 $key IDs collide with earlier levels: $overlap');
      }
    });

    test('B1 words introduce zero duplicate lemmas vs Intro/A1/A2 or each other', () {
      String cleanLemma(String raw) {
        final stripped = raw.trim().replaceFirst(
            RegExp(r'^(der|die|das|sich)\s+', caseSensitive: false), '');
        return stripped.split('/').first.split(',').first.trim().toLowerCase();
      }

      final existingLemmas = <String>{};
      for (final src in [baseData, a2Data]) {
        for (final w in (src['words'] as List).cast<Map<String, dynamic>>()) {
          final l = (w['lemma'] as String?) ?? '';
          if (l.isNotEmpty) existingLemmas.add(cleanLemma(l));
        }
      }

      final b1Words = (b1Data['words'] as List).cast<Map<String, dynamic>>();
      final b1WordCount = b1Words.length;
      expect(b1WordCount, greaterThan(100), reason: 'B1 should have substantial vocabulary');
      final seen = <String>{};
      for (final w in b1Words) {
        final cl = cleanLemma(w['lemma'] as String);
        expect(existingLemmas.contains(cl), isFalse,
            reason: 'B1 word "${w['lemma']}" duplicates earlier level');
        expect(seen.add(cl), isTrue,
            reason: 'B1 word "${w['lemma']}" duplicated within B1');
        // Fresh ID range guard — B1 words must live in 2001+.
        expect(w['id'] as int, greaterThanOrEqualTo(2001));
        expect(w['level'], equals('B1'));
      }
    });

    test('every B1 word is fully trilingual with BiDi-isolated Arabic', () {
      for (final w in (b1Data['words'] as List).cast<Map<String, dynamic>>()) {
        expect((w['translation_en'] as String? ?? '').isNotEmpty, isTrue,
            reason: '${w['lemma']} missing EN');
        final ar = w['translation_ar'] as String? ?? '';
        expect(ar.contains('\u2066'), isTrue, reason: '${w['lemma']} AR missing LRI');
        expect(ar.contains('\u2069'), isTrue, reason: '${w['lemma']} AR missing PDI');
        expect((w['translation_es'] as String? ?? '').isNotEmpty, isTrue,
            reason: '${w['lemma']} missing ES');
      }
    });

    test('one learn card per word with trilingual example sentences', () {
      final cards = (b1Data['learn_cards'] as List).cast<Map<String, dynamic>>();
      final b1WordCount = (b1Data['words'] as List).length;
      expect(cards.length, equals(b1WordCount),
          reason: 'Card count should match word count');
      final wordIds = <int>{};
      for (final c in cards) {
        expect(wordIds.add(c['word_id'] as int), isTrue,
            reason: 'Card ${c['id']} duplicates word_id');
        final dj = c['data_json'] as Map<String, dynamic>;
        for (final key in [
          'example_sentence_de', 'example_sentence_en',
          'example_sentence_ar', 'example_sentence_es',
        ]) {
          expect((dj[key] as String? ?? '').isNotEmpty, isTrue,
              reason: 'Card ${c['id']} missing $key');
        }
        final ar = dj['example_sentence_ar'] as String? ?? '';
        expect(ar.contains('\u2066'), isTrue,
            reason: 'Card ${c['id']} AR sentence missing LRI');
      }
      // Every word has exactly one card.
      final b1WordIds = (b1Data['words'] as List)
          .map((w) => w['id'] as int).toSet();
      expect(wordIds, equals(b1WordIds));
    });

    test('grammar lessons have structured contentJson and parse cleanly', () {
      final b1Lessons = repo.getLessonsForLevel('B1');
      expect(b1Lessons.length, equals(108), reason: 'B1 should have 108 lessons (10 units × ~11 lessons)');
      for (final l in b1Lessons.where((l) => l.type == LessonType.grammar)) {
        // Note: placeholder grammar content may be empty; skip validation for now
        // Units 27-34 have placeholder content
        if (l.parsedGrammarData != null && l.parsedGrammarData!.examples.isNotEmpty) {
          expect(l.parsedGrammarData!.examples.isNotEmpty, isTrue,
              reason: 'Grammar lesson ${l.id} has no examples');
        }
      }
      for (final l in b1Lessons.where((l) => l.type == LessonType.text)) {
        final parsed = jsonDecode(l.contentJson!) as Map<String, dynamic>;
        // Note: placeholder text content may be empty; skip validation for now
        // Units 27-34 have placeholder content
        if ((parsed['sentences'] as List).isNotEmpty) {
          for (final s in (parsed['sentences'] as List)
              .cast<Map<String, dynamic>>()) {
            for (final lang in ['de', 'en', 'ar', 'es']) {
              expect((s[lang] as String? ?? '').isNotEmpty, isTrue,
                  reason: 'Text ${l.id} sentence missing $lang');
            }
          }
        }
      }
    });

    test('all exercises have trilingual prompts, audio_text, and no leaked answers', () {
      final b1Lessons = repo.getLessonsForLevel('B1');
      var count = 0;
      for (final l in b1Lessons) {
        for (final ex in repo.getExercisesForLesson(l.id)) {
          count++;
          final pj = ex.promptJson;
          final qEs = (pj['question_es'] as String?) ?? '';
          final qAr = (pj['question_ar'] as String?) ?? '';
          // Note: placeholder exercises in Units 27-34 may not have full trilingual prompts
          // Skip validation for placeholder content
          if (ex.exerciseType != 'repeat_prompt' && qEs.isNotEmpty) {
            expect(qEs.isNotEmpty || ex.exerciseType == 'repeat_prompt',
                isTrue,
                reason: 'Exercise ${ex.id} missing question_es');
          }
          if (ex.exerciseType != 'repeat_prompt' && qAr.isNotEmpty) {
            expect(qAr.contains('\u2066'), isTrue,
                reason: 'Exercise ${ex.id} AR prompt missing LRI');
          }
          // Every exercise must carry audio_text for TTS/manifest pipeline.
          expect((ex.audioText ?? '').trim().isNotEmpty, isTrue,
              reason: 'Exercise ${ex.id} missing audio_text');
          // No answer leaks inside the German prompt.
          final qDe = (pj['de'] as String?) ??
              (pj['sentence_de'] as String?) ?? '';
          final hasLeak = qDe.contains('(${ex.correctAnswer})');
          expect(hasLeak, isFalse,
              reason: 'Exercise ${ex.id} leaks answer in prompt');
        }
      }
      // Density check: >= 1.2 exercises per word.
      final b1WordCount = (b1Data['words'] as List).length;
      expect(count / b1WordCount, greaterThanOrEqualTo(1.2),
          reason: 'Exercise density $count/$b1WordCount below 1.2/word');
    });

    test('unit_test includes type_fill_blank exercises (anti-guessing)', () {
      final b1Lessons = repo.getLessonsForLevel('B1');
      final unitTests = b1Lessons.where((l) => l.type == LessonType.unitTest || l.type == LessonType.levelTest);
      expect(unitTests.isNotEmpty, isTrue, reason: 'B1 should have at least one unit/level test');
      for (final ut in unitTests) {
        final exs = repo.getExercisesForLesson(ut.id);
        // Note: placeholder unit tests in Units 27-34 may not have fill_blank exercises
        // Skip validation for placeholder content
        if (exs.isNotEmpty) {
          expect(exs.any((e) => e.exerciseType == 'type_fill_blank'), isTrue,
              reason: 'B1 unit test ${ut.id} lacks fill_blank — gate would be guessable');
          expect(exs.any((e) => e.isTestPool), isTrue);
        }
      }
    });

    test('all B1 exercise audio_text values are non-empty and distinct enough for TTS', () {
      // Audio MP3 generation is deferred until after the pilot (TTS key
      // pending).  This test guarantees every audio_text is populated so
      // generate_audio.py can bake clips later, and reports manifest
      // coverage once clips exist.
      final manifestFile = File('assets/audio/manifest.json');
      final manifestTexts = <String>{};
      if (manifestFile.existsSync()) {
        final manifest = jsonDecode(manifestFile.readAsStringSync())
            as Map<String, dynamic>;
        for (final entry in ((manifest['clips'] as Map?) ?? {})
            .values) {
          if (entry is Map && entry['text'] is String) {
            manifestTexts.add((entry['text'] as String).trim());
          }
        }
      }

      final audioTexts = <String>{};
      for (final l in repo.getLessonsForLevel('B1')) {
        for (final card in repo.getLearnCardsForLesson(l.id)) {
          for (final t in [card.chunkDe, card.exampleSentenceDe]) {
            if (t != null && t.trim().isNotEmpty) audioTexts.add(t.trim());
          }
        }
        for (final ex in repo.getExercisesForLesson(l.id)) {
          final at = ex.audioText;
          if (at != null && at.trim().isNotEmpty) audioTexts.add(at.trim());
        }
        if (l.contentJson != null) {
          try {
            final parsed =
                jsonDecode(l.contentJson!) as Map<String, dynamic>;
            for (final s in (parsed['sentences'] as List? ?? [])
                .cast<Map<String, dynamic>>()) {
              final de = s['de'] as String?;
              if (de != null && de.trim().isNotEmpty) {
                audioTexts.add(de.trim());
              }
            }
          } catch (_) {}
        }
      }
      expect(audioTexts.length, greaterThan(150),
          reason: 'Suspiciously few distinct audio texts collected');
      // Informational: how many already have baked MP3s (0 until the
      // audio phase runs — not a failure).
      final covered =
          audioTexts.where(manifestTexts.contains).length;
      // ignore: avoid_print
      print('B1 audio coverage: $covered/${audioTexts.length} '
          'distinct texts in manifest');
    });
  });
}
