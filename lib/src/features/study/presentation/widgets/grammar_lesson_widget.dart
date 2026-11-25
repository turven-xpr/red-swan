import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/i18n/strings.dart';
import '../../../../core/i18n/translations.dart';
import '../../../../core/providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/curriculum_models.dart';
import 'word_translation_modal.dart';

/// Interactive presentation widget for German grammar lessons.
///
/// Features:
/// - Visual Conjugation Tables with audio on each pronoun & form
/// - Visual German Sentence Bracket (Satzklammer) diagram
/// - Golden Rule / Pro Tip alert cards
/// - Highlighted grammatical structures
/// - Full interactive word-by-word tap with pronunciation & definition modals
/// - Trilingual isolation (German + English, Arabic with BiDi, Spanish)
class GrammarLessonWidget extends ConsumerWidget {
  const GrammarLessonWidget({
    super.key,
    required this.data,
    required this.languageCode,
    required this.isDark,
    this.onSpeak,
  });

  final GrammarLessonData data;
  final String languageCode;
  final bool isDark;
  final void Function(String text)? onSpeak;

  void _speak(WidgetRef ref, String text) {
    if (onSpeak != null) {
      onSpeak!(text);
    } else {
      ref.read(audioPlaybackServiceProvider).speak(text);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = languageCode == 'ar';
    final localizedTitle = data.localizedTitle(languageCode);
    final localizedExplanation = data.localizedExplanation(languageCode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Topic Hero Header
        _buildHeroHeader(context, ref, localizedTitle, isArabic),
        const SizedBox(height: 16),

        // 2. Rule Overview / Summary Card
        if (localizedExplanation != null && localizedExplanation.isNotEmpty) ...[
          _buildOverviewCard(context, localizedExplanation, isArabic),
          const SizedBox(height: 16),
        ],

        // 3. Conjugation Table (if available)
        if (data.conjugationTable != null) ...[
          _ConjugationTableCard(
            table: data.conjugationTable!,
            languageCode: languageCode,
            isDark: isDark,
            isArabic: isArabic,
            onSpeak: (t) => _speak(ref, t),
          ),
          const SizedBox(height: 16),
        ],

        // 4. Golden Rule & Tips
        if (data.tips.isNotEmpty) ...[
          for (final tip in data.tips) ...[
            _GrammarTipBox(
              tip: tip,
              languageCode: languageCode,
              isDark: isDark,
              isArabic: isArabic,
            ),
            const SizedBox(height: 16),
          ],
        ],

        // 5. Satzklammer / Sentence Bracket Visualizer
        if (data.bracketDiagram != null) ...[
          _SentenceBracketCard(
            diagram: data.bracketDiagram!,
            languageCode: languageCode,
            isDark: isDark,
            isArabic: isArabic,
            ref: ref,
            onSpeak: (t) => _speak(ref, t),
          ),
          const SizedBox(height: 16),
        ],

        // 6. Sub-rules & Specific Sections
        if (data.sections.isNotEmpty) ...[
          for (final section in data.sections) ...[
            _GrammarSectionCard(
              section: section,
              languageCode: languageCode,
              isDark: isDark,
              isArabic: isArabic,
              ref: ref,
              onSpeak: (t) => _speak(ref, t),
            ),
            const SizedBox(height: 16),
          ],
        ],

        // 7. General Example Sentences
        if (data.examples.isNotEmpty) ...[
          _ExampleSentencesCard(
            examples: data.examples,
            languageCode: languageCode,
            isDark: isDark,
            isArabic: isArabic,
            ref: ref,
            onSpeak: (t) => _speak(ref, t),
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  Widget _buildHeroHeader(
    BuildContext context,
    WidgetRef ref,
    String localizedTitle,
    bool isArabic,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF261D3B) : const Color(0xFFF3E8FF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.purple.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.purple,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.auto_stories_rounded, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.purple.withValues(alpha: isDark ? 0.3 : 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        t(context, Str.grammarTitle),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Colors.purple,
                        ),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.volume_up_rounded, color: Colors.purple, size: 22),
                      tooltip: 'Audio',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _speak(ref, data.titleDe),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    data.titleDe,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : const Color(0xFF4A148C),
                    ),
                  ),
                ),
                if (localizedTitle != data.titleDe) ...[
                  const SizedBox(height: 2),
                  Text(
                    localizedTitle,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white70 : const Color(0xFF7B1FA2),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard(BuildContext context, String explanation, bool isArabic) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E22) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.black.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                t(context, Str.grammarOverview),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            explanation,
            style: TextStyle(
              fontSize: 14.5,
              height: 1.55,
              color: isDark ? Colors.white70 : const Color(0xFF334155),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────
// 1. CONJUGATION TABLE CARD
// ─────────────────────────────────────────────────────────────────────

class _ConjugationTableCard extends StatelessWidget {
  const _ConjugationTableCard({
    required this.table,
    required this.languageCode,
    required this.isDark,
    required this.isArabic,
    required this.onSpeak,
  });

  final GrammarConjugationTable table;
  final String languageCode;
  final bool isDark;
  final bool isArabic;
  final void Function(String text) onSpeak;

  @override
  Widget build(BuildContext context) {
    final title = table.localizedTitle(languageCode);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E22) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.black.withValues(alpha: 0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: AppColors.primary.withValues(alpha: isDark ? 0.15 : 0.08),
            child: Row(
              children: [
                const Icon(Icons.table_chart_rounded, color: AppColors.primary, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: InkWell(
                    onTap: () => onSpeak(table.verb),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.volume_up_rounded, size: 16, color: AppColors.primary),
                          const SizedBox(width: 4),
                          Text(
                            table.verb,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Table Header Row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            color: isDark ? Colors.white.withValues(alpha: 0.03) : const Color(0xFFF8FAFC),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      t(context, Str.pronounLabel),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white38 : Colors.black45,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Text(
                      t(context, Str.verbFormLabel),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white38 : Colors.black45,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Directionality(
                      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                      child: Text(
                        t(context, Str.translationLabel),
                        textAlign: isArabic ? TextAlign.right : TextAlign.left,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white38 : Colors.black45,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),

          // Table Rows
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: table.rows.length,
            separatorBuilder: (_, _) => Divider(
              height: 1,
              color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.04),
            ),
            itemBuilder: (context, idx) {
              final row = table.rows[idx];
              final isMatching = row.highlight;

              return Container(
                color: isMatching
                    ? AppColors.primary.withValues(alpha: isDark ? 0.08 : 0.04)
                    : (idx.isEven
                        ? (isDark ? Colors.white.withValues(alpha: 0.015) : Colors.transparent)
                        : Colors.transparent),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    children: [
                      // Pronoun
                      Expanded(
                        flex: 3,
                        child: Text(
                          row.pronoun,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                      ),

                      // Conjugated Verb form with Audio button
                      Expanded(
                        flex: 4,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                row.form,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w900,
                                  color: isMatching ? AppColors.primary : (isDark ? Colors.white : Colors.black87),
                                ),
                              ),
                            ),
                            if (isMatching) ...[
                              const SizedBox(width: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  '★',
                                  style: TextStyle(fontSize: 9, color: AppColors.primary, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                            const SizedBox(width: 4),
                            IconButton(
                              icon: const Icon(Icons.volume_up_rounded, size: 18, color: AppColors.primary),
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                              tooltip: '${row.pronoun} ${row.form}',
                              onPressed: () => onSpeak('${row.pronoun} ${row.form}'),
                            ),
                          ],
                        ),
                      ),

                      // Localized Translation
                      Expanded(
                        flex: 4,
                        child: Directionality(
                          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                          child: Text(
                            row.localizedTranslation(languageCode),
                            textAlign: isArabic ? TextAlign.right : TextAlign.left,
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark ? Colors.white60 : const Color(0xFF475569),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────
// 2. GOLDEN RULE / PRO TIP BOX
// ─────────────────────────────────────────────────────────────────────

class _GrammarTipBox extends StatelessWidget {
  const _GrammarTipBox({
    required this.tip,
    required this.languageCode,
    required this.isDark,
    required this.isArabic,
  });

  final GrammarTip tip;
  final String languageCode;
  final bool isDark;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final title = tip.localizedTitle(languageCode);
    final body = tip.localizedBody(languageCode);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2C2415) : const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.amber.shade700.withValues(alpha: 0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.amber.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.amber.shade600,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.lightbulb_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.amber.shade200 : const Color(0xFF92400E),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.5,
                    color: isDark ? Colors.white.withValues(alpha: 0.87) : const Color(0xFF78350F),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────
// 3. SENTENCE BRACKET (SATZKLAMMER) DIAGRAM
// ─────────────────────────────────────────────────────────────────────

class _SentenceBracketCard extends StatelessWidget {
  const _SentenceBracketCard({
    required this.diagram,
    required this.languageCode,
    required this.isDark,
    required this.isArabic,
    required this.ref,
    required this.onSpeak,
  });

  final SentenceBracketDiagram diagram;
  final String languageCode;
  final bool isDark;
  final bool isArabic;
  final WidgetRef ref;
  final void Function(String text) onSpeak;

  @override
  Widget build(BuildContext context) {
    final title = diagram.localizedTitle(languageCode);
    final explanation = diagram.localizedExplanation(languageCode);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161F30) : const Color(0xFFF0F7FF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF3B82F6).withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3B82F6).withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: const Color(0xFF3B82F6).withValues(alpha: isDark ? 0.25 : 0.12),
            child: Row(
              children: [
                const Icon(Icons.account_tree_rounded, color: Color(0xFF2563EB), size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1D4ED8),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Explanation paragraph
                if (explanation != null && explanation.isNotEmpty) ...[
                  Text(
                    explanation,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.5,
                      color: isDark ? Colors.white70 : const Color(0xFF334155),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // Formula pill
                if (diagram.formula != null && diagram.formula!.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.black26 : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF3B82F6).withValues(alpha: 0.2),
                      ),
                    ),
                    child: Center(
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          diagram.formula!,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF2563EB),
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Bracket Examples
                ...List.generate(diagram.examples.length, (idx) {
                  final ex = diagram.examples[idx];
                  return Padding(
                    padding: EdgeInsets.only(bottom: idx < diagram.examples.length - 1 ? 14 : 0),
                    child: _BracketExampleTile(
                      example: ex,
                      languageCode: languageCode,
                      isDark: isDark,
                      isArabic: isArabic,
                      ref: ref,
                      onSpeak: onSpeak,
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BracketExampleTile extends StatelessWidget {
  const _BracketExampleTile({
    required this.example,
    required this.languageCode,
    required this.isDark,
    required this.isArabic,
    required this.ref,
    required this.onSpeak,
  });

  final BracketExample example;
  final String languageCode;
  final bool isDark;
  final bool isArabic;
  final WidgetRef ref;
  final void Function(String text) onSpeak;

  @override
  Widget build(BuildContext context) {
    final translation = example.localizedTranslation(languageCode);
    final audioText = example.audio ?? example.fullSentence;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.black.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Visual Sentence Bracket Slot Layout
          Directionality(
            textDirection: TextDirection.ltr,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                // Pos 1: Subject
                _buildSlot(
                  label: 'Pos 1',
                  word: example.position1,
                  color: Colors.blueGrey,
                  isDark: isDark,
                ),

                // Pos 2: Modal / Auxiliary Verb (BRACKET LEFT)
                _buildSlot(
                  label: 'Pos 2 · Verb 1 ⎣',
                  word: example.position2,
                  color: AppColors.primary,
                  isDark: isDark,
                  isBracketAnchor: true,
                ),

                // Mittelfeld
                _buildSlot(
                  label: 'Mittelfeld',
                  word: example.mittelfeld,
                  color: Colors.blueGrey,
                  isDark: isDark,
                ),

                // Satzende: Infinitive (BRACKET RIGHT)
                _buildSlot(
                  label: 'Satzende · Verb 2 ⎦',
                  word: example.satzende,
                  color: const Color(0xFF10B981),
                  isDark: isDark,
                  isBracketAnchor: true,
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 8),

          // Sentence audio & translation row
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.volume_up_rounded, color: AppColors.primary, size: 22),
                tooltip: 'Satz anhören',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                onPressed: () => onSpeak(audioText),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  translation,
                  textAlign: isArabic ? TextAlign.right : TextAlign.left,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white70 : const Color(0xFF475569),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSlot({
    required String label,
    required String word,
    required Color color,
    required bool isDark,
    bool isBracketAnchor = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.18 : 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: color.withValues(alpha: isBracketAnchor ? 0.6 : 0.25),
          width: isBracketAnchor ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            word,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: isBracketAnchor ? FontWeight.w900 : FontWeight.w700,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────
// 4. SUB-RULE SECTION CARD
// ─────────────────────────────────────────────────────────────────────

class _GrammarSectionCard extends StatelessWidget {
  const _GrammarSectionCard({
    required this.section,
    required this.languageCode,
    required this.isDark,
    required this.isArabic,
    required this.ref,
    required this.onSpeak,
  });

  final GrammarSection section;
  final String languageCode;
  final bool isDark;
  final bool isArabic;
  final WidgetRef ref;
  final void Function(String text) onSpeak;

  @override
  Widget build(BuildContext context) {
    final title = section.localizedTitle(languageCode);
    final content = section.localizedContent(languageCode);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E22) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.black.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.bookmark_border_rounded, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          if (content != null && content.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              content,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.5,
                color: isDark ? Colors.white70 : const Color(0xFF475569),
              ),
            ),
          ],
          if (section.examples.isNotEmpty) ...[
            const SizedBox(height: 14),
            ...section.examples.map((ex) => _InteractiveExampleRow(
                  example: ex,
                  languageCode: languageCode,
                  isDark: isDark,
                  isArabic: isArabic,
                  ref: ref,
                  onSpeak: onSpeak,
                )),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────
// 5. EXAMPLE SENTENCES CARD
// ─────────────────────────────────────────────────────────────────────

class _ExampleSentencesCard extends StatelessWidget {
  const _ExampleSentencesCard({
    required this.examples,
    required this.languageCode,
    required this.isDark,
    required this.isArabic,
    required this.ref,
    required this.onSpeak,
  });

  final List<GrammarExampleSentence> examples;
  final String languageCode;
  final bool isDark;
  final bool isArabic;
  final WidgetRef ref;
  final void Function(String text) onSpeak;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E22) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.black.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.chat_bubble_outline_rounded, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                t(context, Str.examplesTitle),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...examples.map((ex) => _InteractiveExampleRow(
                example: ex,
                languageCode: languageCode,
                isDark: isDark,
                isArabic: isArabic,
                ref: ref,
                onSpeak: onSpeak,
              )),
        ],
      ),
    );
  }
}

class _InteractiveExampleRow extends StatefulWidget {
  const _InteractiveExampleRow({
    required this.example,
    required this.languageCode,
    required this.isDark,
    required this.isArabic,
    required this.ref,
    required this.onSpeak,
  });

  final GrammarExampleSentence example;
  final String languageCode;
  final bool isDark;
  final bool isArabic;
  final WidgetRef ref;
  final void Function(String text) onSpeak;

  @override
  State<_InteractiveExampleRow> createState() => _InteractiveExampleRowState();
}

class _InteractiveExampleRowState extends State<_InteractiveExampleRow> {
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
    super.dispose();
  }

  void _clearRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  @override
  Widget build(BuildContext context) {
    _clearRecognizers();

    final translation = widget.example.localizedTranslation(widget.languageCode);
    final highlightToken = widget.example.highlightToken?.toLowerCase() ?? '';

    final normalStyle = TextStyle(
      fontSize: 14.5,
      fontWeight: FontWeight.w600,
      fontStyle: FontStyle.italic,
      color: widget.isDark ? Colors.white : Colors.black87,
    );
    final highlightStyle = TextStyle(
      fontSize: 14.5,
      fontWeight: FontWeight.w900,
      fontStyle: FontStyle.italic,
      color: AppColors.primary,
      backgroundColor: AppColors.primary.withValues(alpha: widget.isDark ? 0.20 : 0.10),
      decoration: TextDecoration.underline,
      decorationColor: AppColors.primary.withValues(alpha: 0.6),
      decorationThickness: 2,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: widget.isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: widget.isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text.rich(
                    TextSpan(
                      children: _buildSpans(
                        widget.example.german,
                        highlightToken,
                        normalStyle,
                        highlightStyle,
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.volume_up_rounded, color: AppColors.primary, size: 20),
                tooltip: 'Aussprache',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                onPressed: () => widget.onSpeak(widget.example.german),
              ),
            ],
          ),
          if (translation.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              translation,
              textAlign: widget.isArabic ? TextAlign.right : TextAlign.left,
              style: TextStyle(
                fontSize: 13,
                color: widget.isDark ? Colors.white60 : const Color(0xFF64748B),
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<InlineSpan> _buildSpans(
    String text,
    String highlight,
    TextStyle normal,
    TextStyle hlStyle,
  ) {
    final spans = <InlineSpan>[];
    final tokenRegex = RegExp(r"([A-Za-zÄÖÜäöüß0-9'-]+)|([^A-Za-zÄÖÜäöüß0-9'-]+)");
    final matches = tokenRegex.allMatches(text);

    if (matches.isEmpty) {
      return [TextSpan(text: text, style: normal)];
    }

    for (final m in matches) {
      final word = m.group(1);
      final sep = m.group(2);

      if (sep != null) {
        spans.add(TextSpan(text: sep, style: normal));
      } else if (word != null) {
        final isHl = highlight.isNotEmpty &&
            (word.toLowerCase() == highlight ||
             highlight.contains(word.toLowerCase()));

        final recognizer = TapGestureRecognizer()
          ..onTap = () {
            showWordTranslationModal(
              context,
              rawToken: word,
              ref: widget.ref,
              languageCode: widget.languageCode,
              isDark: widget.isDark,
            );
          };
        _recognizers.add(recognizer);

        spans.add(
          TextSpan(
            text: word,
            style: isHl ? hlStyle : normal,
            recognizer: recognizer,
          ),
        );
      }
    }

    return spans;
  }
}

