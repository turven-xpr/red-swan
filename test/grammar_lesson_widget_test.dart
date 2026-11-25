import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:deutschy/src/core/audio/audio_playback_service.dart';
import 'package:deutschy/src/core/providers.dart';
import 'package:deutschy/src/features/study/data/content_repository.dart';
import 'package:deutschy/src/features/study/domain/curriculum_models.dart';
import 'package:deutschy/src/features/study/presentation/widgets/grammar_lesson_widget.dart';

class _FakeAudioService extends Fake implements AudioPlaybackService {
  String? lastSpoken;

  @override
  Future<void> speak(String text, {String? voice}) async {
    lastSpoken = text;
  }

  @override
  Future<void> stop() async {}

  @override
  Stream<TtsState> get state => const Stream.empty();
}

void main() {
  late ContentRepository repo;
  late _FakeAudioService fakeAudio;

  setUp(() {
    repo = ContentRepository();
    fakeAudio = _FakeAudioService();
  });

  Widget buildTestableWidget(Widget child, {Locale locale = const Locale('en')}) {
    return ProviderScope(
      overrides: [
        contentRepositoryProvider.overrideWithValue(repo),
        audioPlaybackServiceProvider.overrideWithValue(fakeAudio),
      ],
      child: MaterialApp(
        locale: locale,
        home: Scaffold(
          body: SingleChildScrollView(child: child),
        ),
      ),
    );
  }

  group('GrammarLessonWidget & Grammar Models Tests', () {
    test('GrammarLessonData.fromJson parses full structured grammar payload', () {
      final jsonMap = {
        'title_de': 'Der Wunsch: möchten & Satzklammer',
        'title_en': 'Polite Requests: möchten & Sentence Bracket',
        'title_ar': '\u2066الطلب بأدب: möchten وقوس الجملة (Satzklammer)\u2069',
        'title_es': 'Peticiones corteses: möchten y la estructura Satzklammer',
        'explanation_en': 'We use möchten to express polite wishes.',
        'explanation_ar': '\u2066نستخدم الفعل möchten للتعبير عن الرغبة بأدب.\u2069',
        'conjugation_table': {
          'verb': 'möchten',
          'title_en': 'Conjugation of möchten',
          'title_ar': '\u2066تصريف الفعل möchten\u2069',
          'rows': [
            {
              'pronoun': 'ich',
              'form': 'möchte',
              'translation_en': 'I would like',
              'translation_ar': '\u2066أود\u2069',
              'highlight': true,
            },
            {
              'pronoun': 'du',
              'form': 'möchtest',
              'translation_en': 'you would like',
              'translation_ar': '\u2066تود\u2069',
            },
          ],
        },
        'tips': [
          {
            'title_en': 'Golden Rule',
            'title_ar': '\u2066قاعدة ذهبية\u2069',
            'title_es': 'Regla de oro',
            'body_en': 'Notice that ich equals er/sie/es: möchte!',
            'body_ar': '\u2066لاحظ أن تصريف ich يساوي er/sie: möchte!\u2069',
            'body_es': '¡Observa que ich es igual a er/sie!',
          }
        ],
        'bracket_diagram': {
          'title_en': 'The Sentence Bracket',
          'formula': 'Position 2 [möchte] ... Satzende [Infinitiv]',
          'examples': [
            {
              'position_1': 'Ich',
              'position_2': 'möchte',
              'mittelfeld': 'Deutsch',
              'satzende': 'lernen',
              'translation_en': 'I would like to learn German.',
              'translation_ar': '\u2066أود أن أتعلم الألمانية.\u2069',
            }
          ],
        },
      };

      final data = GrammarLessonData.fromJson(jsonMap);
      expect(data.titleDe, equals('Der Wunsch: möchten & Satzklammer'));
      expect(data.localizedTitle('ar'), contains('قوس الجملة'));
      expect(data.localizedExplanation('en'), contains('polite wishes'));
      expect(data.conjugationTable, isNotNull);
      expect(data.conjugationTable!.rows.length, equals(2));
      expect(data.conjugationTable!.rows[0].highlight, isTrue);
      expect(data.tips.length, equals(1));
      expect(data.bracketDiagram, isNotNull);
      expect(data.bracketDiagram!.examples.length, equals(1));
      expect(data.bracketDiagram!.examples[0].fullSentence, equals('Ich möchte Deutsch lernen'));
    });

    test('GrammarLessonData.fromMarkdown parses legacy markdown into structured data', () {
      const markdown = r'''
# Der Wunsch & Die Höflichkeit
## 🇩🇪 Deutsch | 🇬🇧 English | 🇸🇦 عربي

نستخدم الفعل **möchten** للتعبير عن الرغبة والطلب بأدب شديد.
We use **möchten** to express polite requests and wishes.

### تصريف الفعل / Conjugation
| ضمير / Pronoun | möchten | Translation |
|---|---|---|
| **ich** | **möchte** | I would like |
| **du** | **möchtest** | you would like |
| **er / sie / es** | **möchte** | he/she/it would like |

> 💡 **قاعدة ذهبية / Golden Rule:**
> لاحظ أن تصريف ich يساوي دائماً تصريف er / sie!

$$\\text{Position 2 [möchte]} \\dots \\text{Ende [Infinitiv]}$$

- *Ich **möchte** Deutsch **lernen**.*
  (أود أن أتعلم الألمانية)
''';

      final data = GrammarLessonData.fromMarkdown(
        markdown,
        titleDe: 'Der Wunsch: möchten & Satzklammer',
        titleEn: 'Polite Requests: möchten & Sentence Bracket',
      );

      expect(data.titleDe, equals('Der Wunsch: möchten & Satzklammer'));
      expect(data.conjugationTable, isNotNull);
      expect(data.conjugationTable!.rows.length, equals(3));
      expect(data.conjugationTable!.rows[0].pronoun, equals('ich'));
      expect(data.conjugationTable!.rows[0].form, equals('möchte'));
      expect(data.tips.length, equals(1));
      expect(data.tips[0].bodyEn, contains('لاحظ أن تصريف'));
      expect(data.bracketDiagram, isNotNull);
      expect(data.examples.length, greaterThanOrEqualTo(1));
    });

    testWidgets('renders GrammarLessonWidget with conjugation table, bracket, and tip', (tester) async {
      final data = GrammarLessonData(
        titleDe: 'Der Wunsch: möchten & Satzklammer',
        titleEn: 'Polite Requests: möchten & Sentence Bracket',
        titleAr: '\u2066الطلب بأدب: möchten وقوس الجملة\u2069',
        explanationEn: 'We use möchten to express polite wishes.',
        explanationAr: '\u2066نستخدم الفعل möchten للتعبير عن الرغبة بأدب.\u2069',
        conjugationTable: const GrammarConjugationTable(
          verb: 'möchten',
          titleEn: 'Conjugation of möchten',
          rows: [
            ConjugationRow(
              pronoun: 'ich',
              form: 'möchte',
              translationEn: 'I would like',
              translationAr: '\u2066أود\u2069',
              highlight: true,
            ),
            ConjugationRow(
              pronoun: 'du',
              form: 'möchtest',
              translationEn: 'you would like',
              translationAr: '\u2066تود\u2069',
            ),
          ],
        ),
        tips: const [
          GrammarTip(
            titleEn: 'Golden Rule',
            titleAr: '\u2066قاعدة ذهبية\u2069',
            titleEs: 'Regla de oro',
            bodyEn: 'Notice that ich equals er/sie: möchte!',
            bodyAr: '\u2066لاحظ أن تصريف ich يساوي er/sie!\u2069',
            bodyEs: '¡Observa que ich es igual a er/sie!',
          )
        ],
        bracketDiagram: const SentenceBracketDiagram(
          titleEn: 'The Sentence Bracket',
          formula: 'Position 2 [möchte] ... Satzende [Infinitiv]',
          examples: [
            BracketExample(
              position1: 'Ich',
              position2: 'möchte',
              mittelfeld: 'Deutsch',
              satzende: 'lernen',
              translationEn: 'I would like to learn German.',
              translationAr: '\u2066أود أن أتعلم الألمانية.\u2069',
            ),
          ],
        ),
      );

      await tester.pumpWidget(buildTestableWidget(GrammarLessonWidget(
        data: data,
        languageCode: 'en',
        isDark: false,
      )));
      await tester.pump();

      // Verify title & explanation
      expect(find.text('Der Wunsch: möchten & Satzklammer'), findsOneWidget);
      expect(find.text('We use möchten to express polite wishes.'), findsOneWidget);

      // Verify Conjugation Table
      expect(find.text('Conjugation of möchten'), findsOneWidget);
      expect(find.text('ich'), findsOneWidget);
      expect(find.text('möchte'), findsWidgets); // appears in table & bracket
      expect(find.text('du'), findsOneWidget);
      expect(find.text('möchtest'), findsOneWidget);
      expect(find.text('I would like'), findsOneWidget);

      // Verify Golden Rule Tip Box
      expect(find.text('Golden Rule'), findsOneWidget);
      expect(find.text('Notice that ich equals er/sie: möchte!'), findsOneWidget);

      // Verify Sentence Bracket diagram
      expect(find.text('The Sentence Bracket'), findsOneWidget);
      expect(find.text('Position 2 [möchte] ... Satzende [Infinitiv]'), findsOneWidget);
      expect(find.text('Pos 1'), findsOneWidget);
      expect(find.text('Pos 2 · Verb 1 ⎣'), findsOneWidget);
      expect(find.text('Mittelfeld'), findsOneWidget);
      expect(find.text('Satzende · Verb 2 ⎦'), findsOneWidget);
      expect(find.text('I would like to learn German.'), findsOneWidget);

      // Audio tap test on pronoun/form row
      await tester.tap(find.byTooltip('ich möchte'));
      await tester.pump();
      expect(fakeAudio.lastSpoken, equals('ich möchte'));
    });

    testWidgets('renders GrammarLessonWidget in Arabic with correct BiDi titles and translations', (tester) async {
      final data = GrammarLessonData(
        titleDe: 'Der Wunsch: möchten & Satzklammer',
        titleEn: 'Polite Requests: möchten & Sentence Bracket',
        titleAr: '\u2066الطلب بأدب: möchten وقوس الجملة\u2069',
        explanationAr: '\u2066نستخدم الفعل möchten للتعبير عن الرغبة بأدب.\u2069',
        tips: const [
          GrammarTip(
            titleEn: 'Golden Rule',
            titleAr: '\u2066قاعدة ذهبية\u2069',
            titleEs: 'Regla de oro',
            bodyEn: 'Notice that ich equals er/sie: möchte!',
            bodyAr: '\u2066لاحظ أن تصريف ich يساوي er/sie: möchte!\u2069',
            bodyEs: '¡Observa que ich es igual a er/sie!',
          )
        ],
      );

      await tester.pumpWidget(buildTestableWidget(
        GrammarLessonWidget(
          data: data,
          languageCode: 'ar',
          isDark: false,
        ),
        locale: const Locale('ar'),
      ));
      await tester.pump();

      expect(find.text('\u2066الطلب بأدب: möchten وقوس الجملة\u2069'), findsOneWidget);
      expect(find.text('\u2066نستخدم الفعل möchten للتعبير عن الرغبة بأدب.\u2069'), findsOneWidget);
      expect(find.text('\u2066قاعدة ذهبية\u2069'), findsOneWidget);
      expect(find.text('\u2066لاحظ أن تصريف ich يساوي er/sie: möchte!\u2069'), findsOneWidget);
    });
  });
}

