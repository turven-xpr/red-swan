import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/tts_service.dart';
import '../../../core/i18n/strings.dart';
import '../../../core/i18n/translations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import 'book_reader_screen.dart';
import 'widgets/bookshelf.dart';

class _ReadingPassage {
  const _ReadingPassage({
    required this.id,
    required this.level,
    required this.title,
    required this.author,
    required this.pages,
    required this.color,
    this.thickness = 46,
  });

  final String id;
  final String level;
  final String title;
  final String author;
  final List<String> pages;
  final Color color;
  final double thickness;

  String get previewText => pages.first;

  ReaderBook toReaderBook() => ReaderBook(
        id: id,
        level: level,
        title: title,
        author: author,
        pages: pages,
        coverColor: color,
      );
}

/// Reading screen — interactive 3D bookshelf of level-tagged German books.
///
/// Single tap pulls a book out on the shelf to preview it.
/// Double tap (or "Open book") opens the full Google Books-style reader.
class ReadingScreen extends ConsumerStatefulWidget {
  const ReadingScreen({super.key});

  @override
  ConsumerState<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends ConsumerState<ReadingScreen> {
  static const List<_ReadingPassage> _passages = [
    _ReadingPassage(
      id: 'im-cafe',
      level: 'A1',
      title: 'Im Café',
      author: 'Deutschy A1',
      color: Color(0xFFB45309),
      thickness: 44,
      pages: [
        'Anna geht am Samstagmorgen ins Café. Das Café ist klein, aber sehr '
            'gemütlich. Durch das große Fenster scheint die warme Sonne auf '
            'die Holztische.\n\n'
            'Sie bestellt einen Kaffee mit Milch und ein frisches Croissant. '
            'Der Kaffee kostet drei Euro und riecht wunderbar.',
        'Anna trinkt langsam ihren Kaffee und öffnet ein kleines deutsches '
            'Buch. Neben ihr sitzen zwei Studenten und sprechen über Berlin.\n\n'
            'Nach einer Stunde bezahlt Anna und geht lächelnd zurück nach Hause. '
            'Das war ein sehr schöner Morgen.',
      ],
    ),
    _ReadingPassage(
      id: 'am-wochenende',
      level: 'A2',
      title: 'Am Wochenende',
      author: 'Deutschy A2',
      color: Color(0xFF1D4E4F),
      thickness: 50,
      pages: [
        'Am Samstag gehe ich mit meinen Freunden in den Park. Das Wetter ist '
            'sonnig und angenehm warm. Wir bringen eine große Decke, Obst und '
            'Wasser mit und machen ein schönes Picknick.\n\n'
            'Danach spielen wir zusammen Fußball auf der grünen Wiese.',
        'Am Abend fahre ich nach Hause und koche Spaghetti mit Tomatensoße '
            'für meine Familie. Alle essen zusammen und erzählen von ihrer '
            'Woche.\n\n'
            'Sonntags schlafe ich lange und plane die neue Woche.',
      ],
    ),
    _ReadingPassage(
      id: 'bewerbungsgespraech',
      level: 'B1',
      title: 'Bewerbungsgespräch',
      author: 'Deutschy B1',
      color: Color(0xFF4A2545),
      thickness: 54,
      pages: [
        'Vor dem Bewerbungsgespräch habe ich mich gründlich vorbereitet. '
            'Ich habe meinen Lebenslauf noch einmal sorgfältig gelesen und '
            'typische Fragen auf Deutsch geübt.\n\n'
            'Besonders wichtig war es mir, ruhig und klar zu sprechen.',
        'Im Gespräch konnte ich meine bisherigen Erfahrungen und meine '
            'Stärken überzeugend darstellen. Die Interviewer waren freundlich '
            'und stellten interessante Fragen zur Teamarbeit.\n\n'
            'Am Ende verließ ich das Gebäude mit einem sehr guten Gefühl.',
      ],
    ),
    _ReadingPassage(
      id: 'mein-tag',
      level: 'A1',
      title: 'Mein Tag',
      author: 'Deutschy A1',
      color: Color(0xFF2B4C7E),
      thickness: 42,
      pages: [
        'Hallo! Ich heiße Anna und ich wohne in Berlin. Am Morgen stehe ich '
            'um sieben Uhr auf. Ich trinke eine Tasse Kaffee und esse Brot '
            'mit Käse.\n\n'
            'Dann gehe ich zur Arbeit in einem kleinen Büro.',
        'Meine Kollegen sind sehr nett. Am Mittag essen wir zusammen einen '
            'Salat. Um fünf Uhr gehe ich nach Hause und kaufe Obst und Milch '
            'im Supermarkt.\n\n'
            'Am Abend koche ich Nudeln, höre Musik und lese ein Buch.',
      ],
    ),
    _ReadingPassage(
      id: 'reisen-mit-dem-zug',
      level: 'A2',
      title: 'Mit dem Zug',
      author: 'Deutschy A2',
      color: Color(0xFF7C2D12),
      thickness: 48,
      pages: [
        'Ich fahre sehr gern mit dem Zug nach München. Am Bahnhof kaufe ich '
            'mir eine Fahrkarte und einen warmen Tee für die Fahrt.\n\n'
            'Der Zug ist pünktlich und mein Platz ist direkt am Fenster.',
        'Während der Reise sehe ich grüne Felder, Wälder und kleine Dörfer. '
            'Ich höre leise Musik und mache Notizen für mein Reisetagebuch.\n\n'
            'Nach vier Stunden komme ich entspannt in München an.',
      ],
    ),
  ];

  String? _openBookId = _passages.first.id;
  bool _isSpeaking = false;
  StreamSubscription<TtsState>? _ttsSub;

  @override
  void dispose() {
    _ttsSub?.cancel();
    super.dispose();
  }

  _ReadingPassage? get _selectedPassage {
    if (_openBookId == null) return null;
    for (final p in _passages) {
      if (p.id == _openBookId) return p;
    }
    return null;
  }

  _ReadingPassage? _findById(String id) {
    for (final p in _passages) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<void> _onBookChanged(String? id) async {
    if (_isSpeaking) {
      await ref.read(ttsServiceProvider).stop();
    }
    if (!mounted) return;
    setState(() {
      _openBookId = id;
      _isSpeaking = false;
    });
  }

  Future<void> _openFullReader(String id) async {
    final passage = _findById(id);
    if (passage == null) return;
    if (_isSpeaking) {
      await ref.read(ttsServiceProvider).stop();
      if (mounted) setState(() => _isSpeaking = false);
    }
    if (!mounted) return;
    await Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, animation, _) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
            child: BookReaderScreen(book: passage.toReaderBook()),
          ),
        ),
      ),
    );
  }

  Future<void> _toggleSpeak(String body) async {
    final tts = ref.read(ttsServiceProvider);
    if (_isSpeaking) {
      await tts.stop();
      if (mounted) setState(() => _isSpeaking = false);
      return;
    }
    await _ttsSub?.cancel();
    _ttsSub = tts.state.listen((state) {
      if (mounted) {
        setState(() => _isSpeaking = state == TtsState.playing);
      }
    });
    await tts.speak(body);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selected = _selectedPassage;
    final books = _passages
        .map(
          (p) => BookshelfBook(
            id: p.id,
            title: p.title,
            author: p.author,
            badge: p.level,
            color: p.color,
            thickness: p.thickness,
          ),
        )
        .toList();

    return Scaffold(
      backgroundColor: isDark ? AppColors.surfaceDark : const Color(0xFFF8F9FD),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
              child: Text(
                t(context, Str.readingTitle),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : AppColors.secondary,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            Bookshelf(
              books: books,
              value: _openBookId,
              onValueChange: _onBookChanged,
              onBookDoubleTap: _openFullReader,
              height: 225,
              semanticLabel: t(context, Str.readingTitle),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
              child: Text(
                t(context, Str.readingShelfHint),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  color: isDark ? Colors.white54 : Colors.black54,
                ),
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: selected == null
                  ? const SizedBox.shrink(key: ValueKey('empty'))
                  : _OpenBookReaderCard(
                      key: ValueKey(selected.id),
                      passage: selected,
                      isSpeaking: _isSpeaking,
                      onToggleSpeak: () => _toggleSpeak(selected.previewText),
                      onOpenBook: () => _openFullReader(selected.id),
                      onClose: () => _onBookChanged(null),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OpenBookReaderCard extends StatelessWidget {
  const _OpenBookReaderCard({
    super.key,
    required this.passage,
    required this.isSpeaking,
    required this.onToggleSpeak,
    required this.onOpenBook,
    required this.onClose,
  });

  final _ReadingPassage passage;
  final bool isSpeaking;
  final VoidCallback onToggleSpeak;
  final VoidCallback onOpenBook;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E24) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: passage.color.withValues(alpha: isDark ? 0.55 : 0.28),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: passage.color.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: passage.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  passage.level,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : passage.color,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  passage.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ),
              IconButton(
                tooltip: t(context, Str.readingCloseBook),
                icon: Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: isDark ? Colors.white54 : Colors.black45,
                ),
                onPressed: onClose,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              passage.previewText,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15.5,
                height: 1.6,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.9)
                    : Colors.black87,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: isDark ? Colors.white : passage.color,
                  side: BorderSide(
                    color: passage.color.withValues(alpha: 0.45),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onToggleSpeak,
                icon: Icon(
                  isSpeaking ? Icons.stop_rounded : Icons.volume_up_rounded,
                  size: 18,
                ),
                label: Text(
                  isSpeaking
                      ? t(context, Str.readingStopAudio)
                      : t(context, Str.readingReadAloud),
                ),
              ),
              const Spacer(),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: passage.color,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onOpenBook,
                icon: const Icon(Icons.menu_book_rounded, size: 18),
                label: Text(t(context, Str.readingOpenBook)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
