import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/curriculum_models.dart';
import '../domain/exercise_localizer.dart';

Map<String, dynamic> _decodeCurriculumJson(String raw) =>
    jsonDecode(raw) as Map<String, dynamic>;

/// Repository that manages and queries the read-only curriculum content.
///
/// Builds pre-sorted `Map` indexes at load time so all unit, lesson, exercise,
/// learn-card, and word lookups run in O(1) without repeated linear scans.
class ContentRepository {
  ContentRepository({
    List<String> assetPaths = const [
      'assets/deutschy_content.json',
      'assets/curriculum/level_a2.json',
      'assets/curriculum/level_b1.json',
      'assets/curriculum/level_b2.json',
    ],
  }) : _assetPaths = assetPaths;

  final List<String> _assetPaths;
  bool _initialized = false;
  final List<CurriculumUnit> _units = [];
  final List<CurriculumLesson> _lessons = [];
  final List<CurriculumWord> _words = [];
  final List<CurriculumExercise> _exercises = [];
  final List<CurriculumReadingPassage> _passages = [];
  final List<CurriculumLearnCard> _learnCards = [];

  final Map<int, CurriculumLesson> _lessonsById = {};
  final Map<String, List<CurriculumUnit>> _unitsByLevel = {};
  final Map<int, List<CurriculumLesson>> _lessonsByUnitId = {};
  final Map<String, List<CurriculumLesson>> _lessonsByLevel = {};
  final Map<int, List<CurriculumExercise>> _exercisesByLessonId = {};
  final Map<int, List<CurriculumLearnCard>> _learnCardsByLessonId = {};
  final Map<int, CurriculumWord> _wordsById = {};
  final Map<String, List<CurriculumWord>> _wordsByTopic = {};
  final Map<String, CurriculumWord> _wordsByCleanLemma = {};
  final Map<int, CurriculumReadingPassage> _passagesByUnitId = {};

  bool get isInitialized => _initialized;

  /// Loads curriculum data from configured modular asset bundles off the main isolate.
  Future<void> init() async {
    if (_initialized) return;

    _clearAll();
    for (final path in _assetPaths) {
      try {
        final jsonString = await rootBundle.loadString(path);
        final data = await compute(_decodeCurriculumJson, jsonString);
        mergeFromData(data, rebuild: false);
      } catch (e) {
        debugPrint('[ContentRepository] Skipping/error loading $path: $e');
      }
    }
    _rebuildIndexes();
    _initialized = true;
    debugPrint('[ContentRepository] Loaded ${_units.length} units, ${_lessons.length} lessons, ${_words.length} words, ${_exercises.length} exercises.');
  }

  void _clearAll() {
    _units.clear();
    _lessons.clear();
    _words.clear();
    _exercises.clear();
    _passages.clear();
    _learnCards.clear();
  }

  /// Replaces curriculum from raw data map and builds O(1) lookup indexes.
  void loadFromData(Map<String, dynamic> data) {
    _clearAll();
    mergeFromData(data, rebuild: true);
    _initialized = true;
    debugPrint('[ContentRepository] Loaded ${_units.length} units, ${_lessons.length} lessons, ${_words.length} words, ${_exercises.length} exercises.');
  }

  /// Appends curriculum entries from a modular level payload without clearing existing data.
  void mergeFromData(Map<String, dynamic> data, {bool rebuild = true}) {
    if (data['units'] is List) {
      for (final u in data['units'] as List) {
        _units.add(CurriculumUnit.fromJson(u as Map<String, dynamic>));
      }
    }

    if (data['lessons'] is List) {
      for (final l in data['lessons'] as List) {
        _lessons.add(CurriculumLesson.fromJson(l as Map<String, dynamic>));
      }
    }

    if (data['words'] is List) {
      for (final w in data['words'] as List) {
        _words.add(CurriculumWord.fromJson(w as Map<String, dynamic>));
      }
    }

    if (data['exercises'] is List) {
      for (final e in data['exercises'] as List) {
        _exercises.add(CurriculumExercise.fromJson(e as Map<String, dynamic>));
      }
    }

    if (data['reading_passages'] is List) {
      for (final p in data['reading_passages'] as List) {
        _passages.add(CurriculumReadingPassage.fromJson(p as Map<String, dynamic>));
      }
    }

    if (data['learn_cards'] is List) {
      for (final c in data['learn_cards'] as List) {
        _learnCards.add(CurriculumLearnCard.fromJson(c as Map<String, dynamic>));
      }
    }

    if (rebuild) {
      _rebuildIndexes();
    }
  }

  void _rebuildIndexes() {
    _lessonsById.clear();
    _unitsByLevel.clear();
    _lessonsByUnitId.clear();
    _lessonsByLevel.clear();
    _exercisesByLessonId.clear();
    _learnCardsByLessonId.clear();
    _wordsById.clear();
    _wordsByTopic.clear();
    _wordsByCleanLemma.clear();
    _passagesByUnitId.clear();

    final unitNumberToId = <int, int>{};
    for (final u in _units) {
      unitNumberToId[u.unitNumber] = u.id;
      (_unitsByLevel[u.level.toUpperCase()] ??= []).add(u);
    }
    for (final list in _unitsByLevel.values) {
      list.sort((a, b) => a.unitNumber.compareTo(b.unitNumber));
    }

    for (final l in _lessons) {
      _lessonsById[l.id] = l;
      (_lessonsByLevel[l.level.toUpperCase()] ??= []).add(l);
      final uid = l.unitId;
      if (uid != null) {
        (_lessonsByUnitId[uid] ??= []).add(l);
      }
    }
    for (final list in _lessonsByLevel.values) {
      list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    }
    for (final list in _lessonsByUnitId.values) {
      list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    }
    // Alias unitNumber -> unitId lessons when unitNumber differs from unit.id.
    for (final entry in unitNumberToId.entries) {
      final numKey = entry.key;
      final idKey = entry.value;
      if (numKey != idKey && !_lessonsByUnitId.containsKey(numKey)) {
        final byId = _lessonsByUnitId[idKey];
        if (byId != null) {
          _lessonsByUnitId[numKey] = byId;
        }
      }
    }

    for (final e in _exercises) {
      (_exercisesByLessonId[e.lessonId] ??= []).add(e);
    }
    for (final list in _exercisesByLessonId.values) {
      list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    }

    for (final c in _learnCards) {
      (_learnCardsByLessonId[c.lessonId] ??= []).add(c);
    }
    for (final list in _learnCardsByLessonId.values) {
      list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    }

    final articlePrefix = RegExp(r'^(der|die|das)\s+', caseSensitive: false);
    for (final w in _words) {
      _wordsById[w.id] = w;
      (_wordsByTopic[w.topic.toLowerCase()] ??= []).add(w);
      final exact = w.lemma.toLowerCase().trim();
      _wordsByCleanLemma.putIfAbsent(exact, () => w);
      final clean = w.lemma.replaceAll(articlePrefix, '').trim().toLowerCase();
      _wordsByCleanLemma.putIfAbsent(clean, () => w);
    }

    for (final p in _passages) {
      final uid = p.unitId;
      if (uid != null) {
        _passagesByUnitId.putIfAbsent(uid, () => p);
      }
    }

    ExerciseLocalizer.registerVocabulary(_words);
  }

  /// Get lesson by ID in O(1).
  CurriculumLesson? getLessonById(int id) => _lessonsById[id];

  /// Get all units for a given CEFR level (e.g. 'A1').
  List<CurriculumUnit> getUnitsForLevel(String level) =>
      List.unmodifiable(_unitsByLevel[level.toUpperCase()] ?? const []);

  /// Get all lessons for a specific unit (by unit id or unit number).
  List<CurriculumLesson> getLessonsForUnit(int unitId) =>
      List.unmodifiable(_lessonsByUnitId[unitId] ?? const []);

  /// Get all lessons for an entire level (including level tests).
  List<CurriculumLesson> getLessonsForLevel(String level) =>
      List.unmodifiable(_lessonsByLevel[level.toUpperCase()] ?? const []);

  /// Returns the canonical gate-test lesson for [level] — the
  /// `level_test` lesson with the highest sort order — or null when
  /// the level has no gate test authored yet.  Intermediate
  /// checkpoints typed as `level_test` are ignored: only the final
  /// one counts for level progression.
  CurriculumLesson? getGateTestForLevel(String level) {
    CurriculumLesson? gate;
    for (final lesson in getLessonsForLevel(level)) {
      if (lesson.type == LessonType.levelTest) gate = lesson;
    }
    return gate;
  }

  /// Get exercises for a specific lesson in O(1).
  List<CurriculumExercise> getExercisesForLesson(int lessonId) =>
      List.unmodifiable(_exercisesByLessonId[lessonId] ?? const []);

  /// Get words introduced in a specific topic in O(1).
  List<CurriculumWord> getWordsForTopic(String topic) =>
      List.unmodifiable(_wordsByTopic[topic.toLowerCase()] ?? const []);

  /// Get reading passage for a unit in O(1).
  CurriculumReadingPassage? getPassageForUnit(int unitId) =>
      _passagesByUnitId[unitId];

  /// Get presentation learn cards for a specific lesson in O(1).
  List<CurriculumLearnCard> getLearnCardsForLesson(int lessonId) =>
      List.unmodifiable(_learnCardsByLessonId[lessonId] ?? const []);

  /// Helper to resolve associated Word for a card in O(1).
  CurriculumWord? getWordById(int wordId) => _wordsById[wordId];

  /// Find a curriculum word by its lemma or inflected form in O(1).
  CurriculumWord? findWordByLemma(String lemma) =>
      _wordsByCleanLemma[lemma.toLowerCase().trim()];

  /// Fuzzy lemma match for inflected tokens (plurals, conjugated verbs,
  /// adjective endings). Compares the longest common prefix of the folded
  /// (umlaut/ß-normalized) token against each clean lemma; requires a
  /// prefix of at least 5 chars (4 when both sides are >= 5 chars).
  CurriculumWord? findWordByLemmaFuzzy(String token) {
    final t = _foldGerman(token.toLowerCase().trim());
    if (t.length < 4) return null;
    final articleRe =
        RegExp(r'^(der|die|das|den|dem|des|ein|eine|einen|einem|einer|sich)\s+');
    CurriculumWord? best;
    var bestScore = 0;
    for (final w in _words) {
      var lemma = w.lemma.toLowerCase().trim().replaceAll(articleRe, '').trim();
      if (lemma.length < 4) continue;
      final l = _foldGerman(lemma);
      final minLen = l.length < t.length ? l.length : t.length;
      var score = 0;
      while (score < minLen && l[score] == t[score]) {
        score++;
      }
      final strong = score >= 5 || (score >= 4 && t.length >= 5 && l.length >= 5);
      if (strong &&
          (score > bestScore ||
              (score == bestScore && lemma.length > (best?.lemma.length ?? 0)))) {
        best = w;
        bestScore = score;
      }
    }
    return best;
  }

  static String _foldGerman(String s) => s
      .replaceAll('ä', 'a')
      .replaceAll('ö', 'o')
      .replaceAll('ü', 'u')
      .replaceAll('ß', 'ss');

  /// All learn cards
  List<CurriculumLearnCard> get allLearnCards => List.unmodifiable(_learnCards);
}

/// Content repository singleton provider
final contentRepositoryProvider = Provider<ContentRepository>((ref) {
  return ContentRepository();
});

/// FutureProvider that ensures the repository is initialized
final contentInitProvider = FutureProvider<void>((ref) async {
  final repo = ref.watch(contentRepositoryProvider);
  await repo.init();
});

/// Watch units for a specific CEFR level
final unitsByLevelProvider = Provider.family<List<CurriculumUnit>, String>((ref, level) {
  final repo = ref.watch(contentRepositoryProvider);
  return repo.getUnitsForLevel(level);
});

/// Watch lessons for a specific unit
final lessonsByUnitProvider = Provider.family<List<CurriculumLesson>, int>((ref, unitId) {
  final repo = ref.watch(contentRepositoryProvider);
  return repo.getLessonsForUnit(unitId);
});

