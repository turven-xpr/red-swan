import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:deutschy/src/features/study/data/content_repository.dart';
import 'package:deutschy/src/features/study/domain/curriculum_models.dart';
import 'package:deutschy/src/features/study/domain/unit_test_engine.dart';

void main() {
  late ContentRepository repo;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    final baseData = jsonDecode(
      File('assets/deutschy_content.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final a2Data = jsonDecode(
      File('assets/curriculum/level_a2.json').readAsStringSync(),
    ) as Map<String, dynamic>;

    repo = ContentRepository();
    repo.loadFromData(baseData);
    repo.mergeFromData(a2Data);
  });

  group('UnitTestEngine anti-guessing & dynamic pooling', () {
    test('unitTest expands pool across unit siblings and varies order/selection per attempt', () {
      // Unit 5 Einheitstest (L10011)
      final unitTest = repo.getLessonById(10011)!;
      expect(unitTest.type, equals(LessonType.unitTest));

      final attempt1 = UnitTestEngine.buildSessionExercises(
        repo: repo,
        lesson: unitTest,
        random: Random(1),
      );
      final attempt2 = UnitTestEngine.buildSessionExercises(
        repo: repo,
        lesson: unitTest,
        random: Random(99),
      );

      expect(attempt1.length, equals(UnitTestEngine.defaultTestQuestionCount));
      expect(attempt2.length, equals(UnitTestEngine.defaultTestQuestionCount));

      final ids1 = attempt1.map((e) => e.id).toList();
      final ids2 = attempt2.map((e) => e.id).toList();
      expect(ids1, isNot(equals(ids2)));

      // Should include non-guessable written fill-in-the-blank items from Unit 5
      final hasWritten = attempt1.any(
        (e) => e.exerciseType == 'type_fill_blank' && (e.options == null || e.options!.isEmpty),
      );
      expect(hasWritten, isTrue);
    });

    test('A2 Unit 15 Einheitstest draws from sibling lessons and varies across attempts', () {
      final a2Test = repo.getLessonById(20115)!;
      expect(a2Test.type, equals(LessonType.unitTest));

      final attempt1 = UnitTestEngine.buildSessionExercises(
        repo: repo,
        lesson: a2Test,
        random: Random(7),
      );
      final attempt2 = UnitTestEngine.buildSessionExercises(
        repo: repo,
        lesson: a2Test,
        random: Random(42),
      );

      // Base unit_test had 8 questions; dynamic pooling expands to 15 from Unit 15
      expect(attempt1.length, equals(15));
      expect(
        attempt1.map((e) => e.id).toList(),
        isNot(equals(attempt2.map((e) => e.id).toList())),
      );
    });

    test('regular vocabulary lessons remain deterministic in sortOrder', () {
      final vocab = repo.getLessonById(10101)!;
      expect(vocab.type, equals(LessonType.vocabulary));

      final run1 = UnitTestEngine.buildSessionExercises(
        repo: repo,
        lesson: vocab,
        random: Random(1),
      );
      final run2 = UnitTestEngine.buildSessionExercises(
        repo: repo,
        lesson: vocab,
        random: Random(999),
      );

      expect(run1.map((e) => e.id).toList(), equals(run2.map((e) => e.id).toList()));
    });

    test('effectivePassThreshold enforces 80% for unit/level tests and preserves lesson threshold otherwise', () {
      final unitTest = repo.getLessonById(10011)!;
      final vocab = repo.getLessonById(10101)!;

      expect(UnitTestEngine.effectivePassThreshold(unitTest), equals(0.80));
      expect(UnitTestEngine.effectivePassThreshold(vocab), equals(vocab.passThreshold));
    });
  });
}

