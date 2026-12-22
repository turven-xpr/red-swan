import 'dart:convert';

/// Represents a thematic curriculum unit (e.g. Unit 3: Familie & Leute)
class CurriculumUnit {
  const CurriculumUnit({
    required this.id,
    required this.level,
    required this.unitNumber,
    required this.titleDe,
    required this.titleEn,
    this.titleAr,
    this.titleEs,
    required this.topicKey,
  });

  final int id;
  final String level;
  final int unitNumber;
  final String titleDe;
  final String titleEn;
  final String? titleAr;
  final String? titleEs;
  final String topicKey;

  String localizedTitle(String languageCode) {
    if (languageCode == 'ar' && titleAr != null && titleAr!.isNotEmpty) {
      return titleAr!;
    }
    if (languageCode == 'es' && titleEs != null && titleEs!.isNotEmpty) {
      return titleEs!;
    }
    return titleEn;
  }

  factory CurriculumUnit.fromJson(Map<String, dynamic> json) {
    return CurriculumUnit(
      id: json['id'] as int,
      level: json['level'] as String,
      unitNumber: json['unit_number'] as int,
      titleDe: json['title_de'] as String,
      titleEn: json['title_en'] as String,
      titleAr: json['title_ar'] as String?,
      titleEs: json['title_es'] as String?,
      topicKey: json['topic_key'] as String,
    );
  }
}

/// Type of lesson in the curriculum
enum LessonType {
  vocabulary,
  grammar,
  review,
  unitTest,
  levelTest,
  text,
  story,
  writing;

  static LessonType fromString(String val) {
    switch (val) {
      case 'grammar':
        return LessonType.grammar;
      case 'review':
        return LessonType.review;
      case 'unit_test':
        return LessonType.unitTest;
      case 'level_test':
        return LessonType.levelTest;
      case 'text':
        return LessonType.text;
      case 'story':
        return LessonType.story;
      case 'writing':
        return LessonType.writing;
      case 'vocabulary':
      default:
        return LessonType.vocabulary;
    }
  }
}

/// Represents a single lesson or quiz within a unit
class CurriculumLesson {
  const CurriculumLesson({
    required this.id,
    this.unitId,
    required this.level,
    required this.titleDe,
    required this.titleEn,
    required this.sortOrder,
    required this.type,
    this.passThreshold = 0.70,
    this.grammarContent,
    this.contentJson,
  });

  final int id;
  final int? unitId;
  final String level;
  final String titleDe;
  final String titleEn;
  final int sortOrder;
  final LessonType type;
  final double passThreshold;
  final String? grammarContent;
  final String? contentJson;

  String? get titleAr => localizedTitle('ar');

  String localizedTitle(String languageCode) {
    if (languageCode == 'ar') {
      switch (type) {
        case LessonType.vocabulary:
          return 'مفردات $sortOrder';
        case LessonType.grammar:
          return 'قواعد: \u2066$titleDe\u2069';
        case LessonType.review:
          return 'مراجعة تثبيت';
        case LessonType.unitTest:
          return 'اختبار الوحدة';
        case LessonType.levelTest:
          return 'اختبار اجتياز المستوى $level';
        case LessonType.text:
          return 'نص: \u2066$titleDe\u2069';
        case LessonType.story:
          return 'قصة: \u2066$titleDe\u2069';
        case LessonType.writing:
          return 'مهمة: \u2066$titleDe\u2069';
      }
    }
    if (languageCode == 'es') {
      switch (type) {
        case LessonType.vocabulary:
          return 'Vocabulario $sortOrder';
        case LessonType.grammar:
          return 'Gramática: $titleDe';
        case LessonType.review:
          return 'Repaso de consolidación';
        case LessonType.unitTest:
          return 'Examen de unidad';
        case LessonType.levelTest:
          return 'Examen de nivel $level';
        case LessonType.text:
          return 'Texto: $titleDe';
        case LessonType.story:
          return 'Historia: $titleDe';
        case LessonType.writing:
          return 'Expresión: $titleDe';
      }
    }
    return titleEn;
  }

  GrammarLessonData? get parsedGrammarData {
    if (contentJson != null && contentJson!.isNotEmpty) {
      try {
        final parsed = jsonDecode(contentJson!) as Map<String, dynamic>;
        return GrammarLessonData.fromJson(parsed);
      } catch (_) {}
    }
    if (grammarContent != null && grammarContent!.isNotEmpty) {
      return GrammarLessonData.fromMarkdown(
        grammarContent!,
        titleDe: titleDe,
        titleEn: titleEn,
      );
    }
    return null;
  }

  factory CurriculumLesson.fromJson(Map<String, dynamic> json) {
    return CurriculumLesson(
      id: json['id'] as int,
      unitId: json['unit_id'] as int?,
      level: json['level'] as String,
      titleDe: json['title_de'] as String,
      titleEn: json['title_en'] as String,
      sortOrder: json['sort_order'] as int,
      type: LessonType.fromString(json['lesson_type'] as String? ?? 'vocabulary'),
      passThreshold: (json['pass_threshold'] as num?)?.toDouble() ?? 0.70,
      grammarContent: json['grammar_content'] as String?,
      contentJson: json['content_json'] as String?,
    );
  }
}

/// A vocabulary word entry
class CurriculumWord {
  const CurriculumWord({
    required this.id,
    required this.lemma,
    required this.level,
    required this.topic,
    required this.pos,
    this.gender,
    this.plural,
    this.conjugation,
    required this.translationEn,
    required this.translationAr,
    this.translationEs,
    this.frequencyRank,
  });

  final int id;
  final String lemma;
  final String level;
  final String topic;
  final String pos;
  final String? gender;
  final String? plural;
  final String? conjugation;
  final String translationEn;
  final String translationAr;
  final String? translationEs;
  final int? frequencyRank;

  String localizedTranslation(String languageCode) {
    if (languageCode == 'ar') return translationAr;
    if (languageCode == 'es' && translationEs != null && translationEs!.isNotEmpty) {
      return translationEs!;
    }
    return translationEn;
  }

  factory CurriculumWord.fromJson(Map<String, dynamic> json) {
    return CurriculumWord(
      id: json['id'] as int,
      lemma: json['lemma'] as String,
      level: json['level'] as String,
      topic: json['topic'] as String,
      pos: json['pos'] as String,
      gender: json['gender'] as String?,
      plural: json['plural'] as String?,
      conjugation: json['conjugation'] as String?,
      translationEn: json['translation_en'] as String,
      translationAr: json['translation_ar'] as String,
      translationEs: json['translation_es'] as String?,
      frequencyRank: json['frequency_rank'] as int?,
    );
  }
}

/// An interactive exercise
class CurriculumExercise {
  const CurriculumExercise({
    required this.id,
    required this.lessonId,
    this.passageId,
    required this.skill,
    required this.exerciseType,
    required this.prompt,
    this.audioText,
    required this.correctAnswer,
    this.options,
    this.isGraded = true,
    this.isTestPool = false,
    required this.sortOrder,
  });

  final int id;
  final int lessonId;
  final int? passageId;
  final String skill; // listening, reading, writing, speaking
  final String exerciseType; // listen_choose, type_fill_blank, match_pairs, repeat_prompt
  final String prompt;
  final String? audioText;
  final String correctAnswer;
  final List<String>? options;
  final bool isGraded;
  final bool isTestPool;
  final int sortOrder;

  Map<String, dynamic> get promptJson {
    try {
      return jsonDecode(prompt) as Map<String, dynamic>;
    } catch (_) {
      return {'text': prompt};
    }
  }

  factory CurriculumExercise.fromJson(Map<String, dynamic> json) {
    List<String>? parsedOptions;
    if (json['options'] != null) {
      try {
        final raw = jsonDecode(json['options'] as String);
        if (raw is List) {
          parsedOptions = raw.map((e) => e.toString()).toList()..shuffle();
        }
      } catch (_) {}
    }

    return CurriculumExercise(
      id: json['id'] as int,
      lessonId: json['lesson_id'] as int,
      passageId: json['passage_id'] as int?,
      skill: json['skill'] as String,
      exerciseType: json['exercise_type'] as String,
      prompt: json['prompt'] as String,
      audioText: json['audio_text'] as String?,
      correctAnswer: json['correct_answer'] as String,
      options: parsedOptions,
      isGraded: (json['is_graded'] as int? ?? 1) == 1,
      isTestPool: (json['is_test_pool'] as int? ?? 0) == 1,
      sortOrder: json['sort_order'] as int,
    );
  }
}

/// Reading comprehension passage
class CurriculumReadingPassage {
  const CurriculumReadingPassage({
    required this.id,
    required this.level,
    this.unitId,
    required this.titleDe,
    required this.textDe,
    this.textAr,
  });

  final int id;
  final String level;
  final int? unitId;
  final String titleDe;
  final String textDe;
  final String? textAr;

  factory CurriculumReadingPassage.fromJson(Map<String, dynamic> json) {
    return CurriculumReadingPassage(
      id: json['id'] as int,
      level: json['level'] as String,
      unitId: json['unit_id'] as int?,
      titleDe: json['title_de'] as String,
      textDe: json['text_de'] as String,
      textAr: json['text_ar'] as String?,
    );
  }
}

/// Supported presentation card variants in the Universal LearnCard engine
enum LearnCardType {
  phonetic,
  concept,
  nounArticle,
  phraseChunk;

  static LearnCardType fromString(String val) {
    switch (val) {
      case 'phonetic':
        return LearnCardType.phonetic;
      case 'concept':
        return LearnCardType.concept;
      case 'noun_article':
        return LearnCardType.nounArticle;
      case 'phrase_chunk':
      default:
        return LearnCardType.phraseChunk;
    }
  }

  String toDbString() {
    switch (this) {
      case LearnCardType.phonetic:
        return 'phonetic';
      case LearnCardType.concept:
        return 'concept';
      case LearnCardType.nounArticle:
        return 'noun_article';
      case LearnCardType.phraseChunk:
        return 'phrase_chunk';
    }
  }
}

/// Represents a presentation card shown before quizzes (PPP: Presentation phase)
class CurriculumLearnCard {
  const CurriculumLearnCard({
    required this.id,
    required this.lessonId,
    required this.type,
    required this.sortOrder,
    this.wordId,
    this.sentenceId,
    this.customPromptDe,
    required this.dataJson,
  });

  final String id;
  final int lessonId;
  final LearnCardType type;
  final int sortOrder;
  final int? wordId;
  final int? sentenceId;
  final String? customPromptDe;
  final Map<String, dynamic> dataJson;

  // Typed getters for polymorphic payloads
  String? get mouthTipDe => dataJson['mouth_tip_de'] as String?;
  String? get mouthTipEn => dataJson['mouth_tip_en'] as String?;
  String? get mouthTipAr => dataJson['mouth_tip_ar'] as String?;
  String? get mouthTipEs => dataJson['mouth_tip_es'] as String?;
  String? get swatchHex => dataJson['swatch_hex'] as String?;
  String? get chunkDe => dataJson['chunk_de'] as String?;
  String? get translationEn => (dataJson['translation_en'] ?? dataJson['concept_en']) as String?;
  String? get translationAr => (dataJson['translation_ar'] ?? dataJson['concept_ar']) as String?;
  String? get translationEs => (dataJson['translation_es'] ?? dataJson['concept_es']) as String?;
  String? get exampleSentenceDe => dataJson['example_sentence_de'] as String?;
  String? get exampleSentenceEn => (dataJson['example_sentence_en'] ?? dataJson['sentence_en']) as String?;
  String? get exampleSentenceAr => (dataJson['example_sentence_ar'] ?? dataJson['sentence_ar']) as String?;
  String? get exampleSentenceEs => (dataJson['example_sentence_es'] ?? dataJson['sentence_es']) as String?;
  String? get sentenceEn => dataJson['sentence_en'] as String?;
  String? get sentenceAr => dataJson['sentence_ar'] as String?;
  String? get sentenceEs => dataJson['sentence_es'] as String?;
  String? get highlightToken => dataJson['highlight_token'] as String?;
  String? get grammaticalNoteDe => dataJson['grammatical_note_de'] as String?;
  String? get grammaticalNoteEn => dataJson['grammatical_note_en'] as String?;
  String? get grammaticalNoteAr => dataJson['grammatical_note_ar'] as String?;
  String? get anchorWordDe => dataJson['anchor_word_de'] as String?;
  String? get anchorWordEn => dataJson['anchor_word_en'] as String?;
  String? get anchorWordAr => dataJson['anchor_word_ar'] as String?;
  String? get anchorWordEs => dataJson['anchor_word_es'] as String?;
  String? get phoneticNote => dataJson['phonetic_note'] as String?;

  String? localizedExampleSentence(String languageCode) {
    switch (languageCode) {
      case 'ar':
        return exampleSentenceAr ?? sentenceAr ?? sentenceEn;
      case 'es':
        return exampleSentenceEs ?? sentenceEs ?? sentenceEn;
      default:
        return exampleSentenceEn ?? sentenceEn;
    }
  }

  String? localizedTranslation(String languageCode) {
    switch (languageCode) {
      case 'ar':
        return translationAr ?? anchorWordAr ?? sentenceAr;
      case 'es':
        return translationEs ?? anchorWordEs ?? sentenceEs;
      default:
        return translationEn ?? anchorWordEn ?? sentenceEn;
    }
  }

  List<String> get tileTokens =>
      (dataJson['tile_tokens'] as List?)?.map((e) => e.toString()).toList() ?? const [];

  List<Map<String, dynamic>> get contrastPairs =>
      (dataJson['contrast_pairs'] as List?)
          ?.map((e) => Map<String, dynamic>.from(e as Map))
          .toList() ??
      const [];

  List<String> get sampleWords =>
      (dataJson['sample_words'] as List?)?.map((e) => e.toString()).toList() ?? const [];

  factory CurriculumLearnCard.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> parsedData = {};
    if (json['data_json'] is String) {
      try {
        parsedData = jsonDecode(json['data_json'] as String) as Map<String, dynamic>;
      } catch (_) {}
    } else if (json['data_json'] is Map) {
      parsedData = Map<String, dynamic>.from(json['data_json'] as Map);
    }

    return CurriculumLearnCard(
      id: json['id'].toString(),
      lessonId: json['lesson_id'] as int,
      type: LearnCardType.fromString((json['card_type'] ?? 'phrase_chunk') as String),
      sortOrder: json['sort_order'] as int? ?? 1,
      wordId: json['word_id'] as int?,
      sentenceId: json['sentence_id'] as int?,
      customPromptDe: json['custom_prompt_de'] as String?,
      dataJson: parsedData,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'lesson_id': lessonId,
        'card_type': type.toDbString(),
        'sort_order': sortOrder,
        'word_id': wordId,
        'sentence_id': sentenceId,
        'custom_prompt_de': customPromptDe,
        'data_json': jsonEncode(dataJson),
      };
}

/// Structured data for interactive grammar lessons
class GrammarLessonData {
  const GrammarLessonData({
    required this.titleDe,
    this.titleEn,
    this.titleAr,
    this.titleEs,
    this.explanationDe,
    this.explanationEn,
    this.explanationAr,
    this.explanationEs,
    this.conjugationTable,
    this.tips = const [],
    this.bracketDiagram,
    this.sections = const [],
    this.examples = const [],
  });

  final String titleDe;
  final String? titleEn;
  final String? titleAr;
  final String? titleEs;

  final String? explanationDe;
  final String? explanationEn;
  final String? explanationAr;
  final String? explanationEs;

  final GrammarConjugationTable? conjugationTable;
  final List<GrammarTip> tips;
  final SentenceBracketDiagram? bracketDiagram;
  final List<GrammarSection> sections;
  final List<GrammarExampleSentence> examples;

  String localizedTitle(String lang) {
    if (lang == 'ar' && titleAr != null && titleAr!.isNotEmpty) return titleAr!;
    if (lang == 'es' && titleEs != null && titleEs!.isNotEmpty) return titleEs!;
    return titleEn ?? titleDe;
  }

  String? localizedExplanation(String lang) {
    if (lang == 'ar' && explanationAr != null && explanationAr!.isNotEmpty) return explanationAr;
    if (lang == 'es' && explanationEs != null && explanationEs!.isNotEmpty) return explanationEs;
    return explanationEn ?? explanationDe;
  }

  factory GrammarLessonData.fromJson(Map<String, dynamic> json) {
    GrammarConjugationTable? parsedTable;
    if (json['conjugation_table'] != null) {
      try {
        parsedTable = GrammarConjugationTable.fromJson(json['conjugation_table'] as Map<String, dynamic>);
      } catch (_) {}
    }

    final parsedTips = <GrammarTip>[];
    if (json['tips'] is List) {
      for (final t in json['tips'] as List) {
        if (t is Map) parsedTips.add(GrammarTip.fromJson(Map<String, dynamic>.from(t)));
      }
    }

    SentenceBracketDiagram? parsedBracket;
    if (json['bracket_diagram'] != null) {
      try {
        parsedBracket = SentenceBracketDiagram.fromJson(json['bracket_diagram'] as Map<String, dynamic>);
      } catch (_) {}
    }

    final parsedSections = <GrammarSection>[];
    if (json['sections'] is List) {
      for (final s in json['sections'] as List) {
        if (s is Map) parsedSections.add(GrammarSection.fromJson(Map<String, dynamic>.from(s)));
      }
    }

    final parsedExamples = <GrammarExampleSentence>[];
    if (json['examples'] is List) {
      for (final e in json['examples'] as List) {
        if (e is Map) parsedExamples.add(GrammarExampleSentence.fromJson(Map<String, dynamic>.from(e)));
      }
    }

    return GrammarLessonData(
      titleDe: json['title_de'] as String? ?? '',
      titleEn: json['title_en'] as String?,
      titleAr: json['title_ar'] as String?,
      titleEs: json['title_es'] as String?,
      explanationDe: json['explanation_de'] as String?,
      explanationEn: json['explanation_en'] as String?,
      explanationAr: json['explanation_ar'] as String?,
      explanationEs: json['explanation_es'] as String?,
      conjugationTable: parsedTable,
      tips: parsedTips,
      bracketDiagram: parsedBracket,
      sections: parsedSections,
      examples: parsedExamples,
    );
  }

  /// Parses legacy markdown strings into structured grammar entities
  factory GrammarLessonData.fromMarkdown(
    String md, {
    required String titleDe,
    required String titleEn,
  }) {
    final lines = md.split('\n');
    final tips = <GrammarTip>[];
    final sections = <GrammarSection>[];
    final examples = <GrammarExampleSentence>[];
    GrammarConjugationTable? conjTable;
    SentenceBracketDiagram? bracketDiagram;

    final tableRows = <List<String>>[];
    final currentTipLines = <String>[];
    final explanationLinesAr = <String>[];
    final explanationLinesEn = <String>[];

    bool inTable = false;
    bool inTip = false;

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();

      // Markdown table line
      if (line.startsWith('|') && line.endsWith('|')) {
        if (line.contains('---')) continue;
        final rawCells = line.split('|');
        final cells = rawCells.sublist(1, rawCells.length - 1).map((c) => c.trim().replaceAll('**', '')).toList();
        tableRows.add(cells);
        inTable = true;
        continue;
      } else if (inTable) {
        if (tableRows.isNotEmpty) {
          // Check if table is a conjugation table (contains pronouns in first column)
          final isConj = tableRows.any((r) => r.isNotEmpty && _isPronoun(r[0]));
          if (isConj && conjTable == null) {
            final rows = <ConjugationRow>[];
            for (final r in tableRows.skip(1)) {
              if (r.isEmpty) continue;
              final pronoun = r[0];
              final form = r.length > 1 ? r[1] : '';
              final trans = r.length > 2 ? r[2] : null;
              final isMatching = pronoun.contains('ich') || pronoun.contains('er');
              rows.add(ConjugationRow(
                pronoun: pronoun,
                form: form,
                translationEn: trans,
                translationAr: trans,
                translationEs: trans,
                highlight: isMatching,
              ));
            }
            conjTable = GrammarConjugationTable(
              verb: titleDe.split(':').last.trim(),
              titleEn: 'Conjugation / تصريف الفعل',
              titleAr: '\u2066تصريف الفعل\u2069',
              titleEs: 'Conjugación',
              rows: rows,
            );
          }
          tableRows.clear();
        }
        inTable = false;
      }

      // Blockquote tips (> 💡 ...)
      if (line.startsWith('>')) {
        currentTipLines.add(line.replaceFirst(RegExp(r'^>\s*'), '').replaceAll('**', ''));
        inTip = true;
        continue;
      } else if (inTip) {
        if (currentTipLines.isNotEmpty) {
          final tipBody = currentTipLines.join(' ');
          tips.add(GrammarTip(
            titleEn: 'Golden Rule',
            titleAr: '\u2066قاعدة ذهبية\u2069',
            titleEs: 'Regla de oro',
            bodyEn: tipBody,
            bodyAr: tipBody,
            bodyEs: tipBody,
          ));
          currentTipLines.clear();
        }
        inTip = false;
      }

      // Formula or Bracket pattern ($$ Position 2 ... $$)
      if (line.contains(r'Position 2') || line.contains(r'Satzklammer')) {
        bracketDiagram = SentenceBracketDiagram(
          titleEn: 'Sentence Bracket (Satzklammer)',
          titleAr: '\u2066قاعدة القوس الجملي (Satzklammer)\u2069',
          titleEs: 'Estructura de corchete (Satzklammer)',
          formula: 'Position 2 [Verb] ... Ende [Infinitiv/Präfix]',
          examples: const [],
        );
      }

      // Bullet example sentences (- *Ich möchte...*)
      if (line.startsWith('- *') || line.startsWith('* *') || (line.startsWith('- ') && line.contains('*'))) {
        final clean = line.replaceFirst(RegExp(r'^[-*]\s*'), '').trim();
        final match = RegExp(r'\*(.+?)\*').firstMatch(clean);
        if (match != null) {
          final de = match.group(1) ?? clean;
          // Lookahead for next line if translation is in parentheses
          String? tr;
          if (i + 1 < lines.length && lines[i + 1].trim().startsWith('(')) {
            tr = lines[i + 1].trim().replaceAll(RegExp(r'^[()]|[()]$'), '');
          }
          examples.add(GrammarExampleSentence(
            german: de,
            translationEn: tr,
            translationAr: tr,
            translationEs: tr,
          ));
        }
      }

      // Text explanation lines
      if (!line.startsWith('#') && !line.startsWith('|') && !line.startsWith('>') && !line.startsWith('-') && !line.startsWith(r'$$') && line.isNotEmpty) {
        if (_containsArabic(line)) {
          explanationLinesAr.add(line.replaceAll('**', ''));
        } else {
          explanationLinesEn.add(line.replaceAll('**', ''));
        }
      }
    }

    return GrammarLessonData(
      titleDe: titleDe,
      titleEn: titleEn,
      explanationEn: explanationLinesEn.isNotEmpty ? explanationLinesEn.join('\n\n') : null,
      explanationAr: explanationLinesAr.isNotEmpty ? explanationLinesAr.join('\n\n') : null,
      explanationEs: explanationLinesEn.isNotEmpty ? explanationLinesEn.join('\n\n') : null,
      conjugationTable: conjTable,
      tips: tips,
      bracketDiagram: bracketDiagram,
      sections: sections,
      examples: examples,
    );
  }

  static bool _isPronoun(String str) {
    final lower = str.toLowerCase();
    return lower.contains('ich') || lower.contains('du') || lower.contains('er') || lower.contains('wir') || lower.contains('ihr') || lower.contains('sie');
  }

  static bool _containsArabic(String str) {
    return RegExp(r'[\u0600-\u06FF]').hasMatch(str);
  }
}

/// Conjugation table model
class GrammarConjugationTable {
  const GrammarConjugationTable({
    required this.verb,
    this.titleEn,
    this.titleAr,
    this.titleEs,
    required this.rows,
  });

  final String verb;
  final String? titleEn;
  final String? titleAr;
  final String? titleEs;
  final List<ConjugationRow> rows;

  String localizedTitle(String lang) {
    if (lang == 'ar' && titleAr != null && titleAr!.isNotEmpty) return titleAr!;
    if (lang == 'es' && titleEs != null && titleEs!.isNotEmpty) return titleEs!;
    return titleEn ?? 'Conjugation of $verb';
  }

  factory GrammarConjugationTable.fromJson(Map<String, dynamic> json) {
    final parsedRows = <ConjugationRow>[];
    if (json['rows'] is List) {
      for (final r in json['rows'] as List) {
        if (r is Map) parsedRows.add(ConjugationRow.fromJson(Map<String, dynamic>.from(r)));
      }
    }
    return GrammarConjugationTable(
      verb: json['verb'] as String? ?? '',
      titleEn: json['title_en'] as String?,
      titleAr: json['title_ar'] as String?,
      titleEs: json['title_es'] as String?,
      rows: parsedRows,
    );
  }
}

class ConjugationRow {
  const ConjugationRow({
    required this.pronoun,
    required this.form,
    this.stem,
    this.ending,
    this.translationEn,
    this.translationAr,
    this.translationEs,
    this.highlight = false,
  });

  final String pronoun;
  final String form;
  final String? stem;
  final String? ending;
  final String? translationEn;
  final String? translationAr;
  final String? translationEs;
  final bool highlight;

  String localizedTranslation(String lang) {
    if (lang == 'ar' && translationAr != null && translationAr!.isNotEmpty) return translationAr!;
    if (lang == 'es' && translationEs != null && translationEs!.isNotEmpty) return translationEs!;
    return translationEn ?? '';
  }

  factory ConjugationRow.fromJson(Map<String, dynamic> json) {
    return ConjugationRow(
      pronoun: json['pronoun'] as String? ?? '',
      form: json['form'] as String? ?? '',
      stem: json['stem'] as String?,
      ending: json['ending'] as String?,
      translationEn: json['translation_en'] as String?,
      translationAr: json['translation_ar'] as String?,
      translationEs: json['translation_es'] as String?,
      highlight: (json['highlight'] as bool?) ?? false,
    );
  }
}

/// Sentence bracket diagram model (Satzklammer)
class SentenceBracketDiagram {
  const SentenceBracketDiagram({
    this.titleEn,
    this.titleAr,
    this.titleEs,
    this.explanationEn,
    this.explanationAr,
    this.explanationEs,
    this.formula,
    required this.examples,
  });

  final String? titleEn;
  final String? titleAr;
  final String? titleEs;
  final String? explanationEn;
  final String? explanationAr;
  final String? explanationEs;
  final String? formula;
  final List<BracketExample> examples;

  String localizedTitle(String lang) {
    if (lang == 'ar' && titleAr != null && titleAr!.isNotEmpty) return titleAr!;
    if (lang == 'es' && titleEs != null && titleEs!.isNotEmpty) return titleEs!;
    return titleEn ?? 'Sentence Bracket (Satzklammer)';
  }

  String? localizedExplanation(String lang) {
    if (lang == 'ar' && explanationAr != null && explanationAr!.isNotEmpty) return explanationAr;
    if (lang == 'es' && explanationEs != null && explanationEs!.isNotEmpty) return explanationEs;
    return explanationEn;
  }

  factory SentenceBracketDiagram.fromJson(Map<String, dynamic> json) {
    final parsedExamples = <BracketExample>[];
    if (json['examples'] is List) {
      for (final e in json['examples'] as List) {
        if (e is Map) parsedExamples.add(BracketExample.fromJson(Map<String, dynamic>.from(e)));
      }
    }
    return SentenceBracketDiagram(
      titleEn: json['title_en'] as String?,
      titleAr: json['title_ar'] as String?,
      titleEs: json['title_es'] as String?,
      explanationEn: json['explanation_en'] as String?,
      explanationAr: json['explanation_ar'] as String?,
      explanationEs: json['explanation_es'] as String?,
      formula: json['formula'] as String?,
      examples: parsedExamples,
    );
  }
}

class BracketExample {
  const BracketExample({
    required this.position1,
    required this.position2,
    required this.mittelfeld,
    required this.satzende,
    this.audio,
    this.translationEn,
    this.translationAr,
    this.translationEs,
  });

  final String position1;
  final String position2;
  final String mittelfeld;
  final String satzende;
  final String? audio;
  final String? translationEn;
  final String? translationAr;
  final String? translationEs;

  String get fullSentence => '$position1 $position2 $mittelfeld $satzende'.trim();

  String localizedTranslation(String lang) {
    if (lang == 'ar' && translationAr != null && translationAr!.isNotEmpty) return translationAr!;
    if (lang == 'es' && translationEs != null && translationEs!.isNotEmpty) return translationEs!;
    return translationEn ?? '';
  }

  factory BracketExample.fromJson(Map<String, dynamic> json) {
    return BracketExample(
      position1: json['position_1'] as String? ?? '',
      position2: json['position_2'] as String? ?? '',
      mittelfeld: json['mittelfeld'] as String? ?? '',
      satzende: json['satzende'] as String? ?? '',
      audio: json['audio'] as String?,
      translationEn: json['translation_en'] as String?,
      translationAr: json['translation_ar'] as String?,
      translationEs: json['translation_es'] as String?,
    );
  }
}

/// Grammar Tip / Golden Rule
class GrammarTip {
  const GrammarTip({
    required this.titleEn,
    required this.titleAr,
    required this.titleEs,
    required this.bodyEn,
    required this.bodyAr,
    required this.bodyEs,
    this.iconName = 'lightbulb',
  });

  final String titleEn;
  final String titleAr;
  final String titleEs;
  final String bodyEn;
  final String bodyAr;
  final String bodyEs;
  final String iconName;

  String localizedTitle(String lang) => lang == 'ar' ? titleAr : (lang == 'es' ? titleEs : titleEn);
  String localizedBody(String lang) => lang == 'ar' ? bodyAr : (lang == 'es' ? bodyEs : bodyEn);

  factory GrammarTip.fromJson(Map<String, dynamic> json) {
    return GrammarTip(
      titleEn: json['title_en'] as String? ?? 'Golden Rule',
      titleAr: json['title_ar'] as String? ?? '\u2066قاعدة ذهبية\u2069',
      titleEs: json['title_es'] as String? ?? 'Regla de oro',
      bodyEn: json['body_en'] as String? ?? '',
      bodyAr: json['body_ar'] as String? ?? '',
      bodyEs: json['body_es'] as String? ?? '',
      iconName: json['icon_name'] as String? ?? 'lightbulb',
    );
  }
}

/// Additional Grammar Section
class GrammarSection {
  const GrammarSection({
    required this.titleDe,
    this.titleEn,
    this.titleAr,
    this.titleEs,
    this.contentEn,
    this.contentAr,
    this.contentEs,
    this.examples = const [],
  });

  final String titleDe;
  final String? titleEn;
  final String? titleAr;
  final String? titleEs;
  final String? contentEn;
  final String? contentAr;
  final String? contentEs;
  final List<GrammarExampleSentence> examples;

  String localizedTitle(String lang) {
    if (lang == 'ar' && titleAr != null && titleAr!.isNotEmpty) return titleAr!;
    if (lang == 'es' && titleEs != null && titleEs!.isNotEmpty) return titleEs!;
    return titleEn ?? titleDe;
  }

  String? localizedContent(String lang) {
    if (lang == 'ar' && contentAr != null && contentAr!.isNotEmpty) return contentAr;
    if (lang == 'es' && contentEs != null && contentEs!.isNotEmpty) return contentEs;
    return contentEn;
  }

  factory GrammarSection.fromJson(Map<String, dynamic> json) {
    final parsedExamples = <GrammarExampleSentence>[];
    if (json['examples'] is List) {
      for (final e in json['examples'] as List) {
        if (e is Map) parsedExamples.add(GrammarExampleSentence.fromJson(Map<String, dynamic>.from(e)));
      }
    }
    return GrammarSection(
      titleDe: json['title_de'] as String? ?? '',
      titleEn: json['title_en'] as String?,
      titleAr: json['title_ar'] as String?,
      titleEs: json['title_es'] as String?,
      contentEn: json['content_en'] as String?,
      contentAr: json['content_ar'] as String?,
      contentEs: json['content_es'] as String?,
      examples: parsedExamples,
    );
  }
}

/// Grammar Example Sentence
class GrammarExampleSentence {
  const GrammarExampleSentence({
    required this.german,
    this.highlightToken,
    this.translationEn,
    this.translationAr,
    this.translationEs,
  });

  final String german;
  final String? highlightToken;
  final String? translationEn;
  final String? translationAr;
  final String? translationEs;

  String localizedTranslation(String lang) {
    if (lang == 'ar' && translationAr != null && translationAr!.isNotEmpty) return translationAr!;
    if (lang == 'es' && translationEs != null && translationEs!.isNotEmpty) return translationEs!;
    return translationEn ?? '';
  }

  factory GrammarExampleSentence.fromJson(Map<String, dynamic> json) {
    return GrammarExampleSentence(
      german: json['german'] as String? ?? '',
      highlightToken: json['highlight_token'] as String?,
      translationEn: json['translation_en'] as String?,
      translationAr: json['translation_ar'] as String?,
      translationEs: json['translation_es'] as String?,
    );
  }
}

