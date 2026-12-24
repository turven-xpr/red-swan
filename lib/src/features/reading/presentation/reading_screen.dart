import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/tts_service.dart';
import '../../../core/i18n/strings.dart';
import '../../../core/i18n/translations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../data/reading_repository.dart';
import 'book_reader_screen.dart';
import 'widgets/bookshelf.dart';

class _ShelfEntry {
  const _ShelfEntry({
    required this.id,
    required this.level,
    required this.title,
    required this.author,
    required this.color,
    required this.thickness,
    this.r2Summary,
    this.fallbackPages,
  });

  final String id;
  final String level;
  final String title;
  final String author;
  final Color color;
  final double thickness;
  final R2BookSummary? r2Summary;
  final List<String>? fallbackPages;

  bool get isRemote => r2Summary != null;
}

/// Reading screen — interactive 3D bookshelf combining Cloudflare R2 books
/// (with translations + MP3 + SRT sync) and built-in sample books as fallback.
///
/// Single tap pulls a book out on the shelf to preview it.
/// Double tap (or "Open book") opens the full Google Books-style reader.
class ReadingScreen extends ConsumerStatefulWidget {
  const ReadingScreen({super.key});

  @override
  ConsumerState<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends ConsumerState<ReadingScreen> {
  static const List<Color> _palette = [
    Color(0xFFB45309),
    Color(0xFF1D4E4F),
    Color(0xFF4A2545),
    Color(0xFF2B4C7E),
    Color(0xFF7C2D12),
    Color(0xFF365314),
  ];

  static const List<_ShelfEntry> _fallbackEntries = [
    _ShelfEntry(
      id: 'im-cafe',
      level: 'A1',
      title: 'Im Café',
      author: 'Deutschy A1',
      color: Color(0xFFB45309),
      thickness: 44,
      fallbackPages: [
        'Anna geht am Samstagmorgen ins Café. Das Café ist klein, aber sehr '
            'gemütlich. Durch das große Fenster scheint die warme Sonne auf '
            'die Holztische.\n\n'
            'Sie bestellt einen Kaffee mit Milch und ein frisches Croissant. '
            'Der Kaffee kostet drei Euro und riecht wunderbar.',
        'Anna trinkt langsam ihren Kaffee und öffnet ein kleines deutsches '
            'Buch. Neben ihr sitzen zwei Studenten und sprechen über Berlin.\n\n'
            'Nach einer Stunde bezahlt Anna und geht lächelnd zurück nach Hause.',
      ],
    ),
    _ShelfEntry(
      id: 'am-wochenende',
      level: 'A2',
      title: 'Am Wochenende',
      author: 'Deutschy A2',
      color: Color(0xFF1D4E4F),
      thickness: 50,
      fallbackPages: [
        'Am Samstag gehe ich mit meinen Freunden in den Park. Das Wetter ist '
            'sonnig und angenehm warm. Wir bringen eine große Decke, Obst und '
            'Wasser mit und machen ein schönes Picknick.',
        'Am Abend fahre ich nach Hause und koche Spaghetti mit Tomatensoße '
            'für meine Familie. Sonntags schlafe ich lange und plane die neue Woche.',
      ],
    ),
    _ShelfEntry(
      id: 'bewerbungsgespraech',
      level: 'B1',
      title: 'Bewerbungsgespräch',
      author: 'Deutschy B1',
      color: Color(0xFF4A2545),
      thickness: 54,
      fallbackPages: [
        'Vor dem Bewerbungsgespräch habe ich mich gründlich vorbereitet. '
            'Ich habe meinen Lebenslauf noch einmal sorgfältig gelesen und '
            'typische Fragen auf Deutsch geübt.',
        'Im Gespräch konnte ich meine bisherigen Erfahrungen und meine '
            'Stärken überzeugend darstellen.',
      ],
    ),
  ];

  String? _openBookId;
  bool _openingRemote = false;
  bool _isSpeaking = false;
  StreamSubscription<TtsState>? _ttsSub;

  @override
  void dispose() {
    _ttsSub?.cancel();
    super.dispose();
  }

  List<_ShelfEntry> _buildEntries(List<R2BookSummary> r2Books) {
    final entries = <_ShelfEntry>[];
    for (var i = 0; i < r2Books.length; i++) {
      final b = r2Books[i];
      entries.add(
        _ShelfEntry(
          id: b.id,
          level: b.level,
          title: b.title,
          author: 'Deutschy ${b.level}',
          color: _palette[i % _palette.length],
          thickness: 48.0 + (i % 3) * 4.0,
          r2Summary: b,
        ),
      );
    }
    return entries.isNotEmpty ? entries : _fallbackEntries;
  }

  _ShelfEntry? _findEntry(List<_ShelfEntry> entries, String? id) {
    if (id == null) return null;
    for (final e in entries) {
      if (e.id == id) return e;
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

  Future<void> _openFullReader(_ShelfEntry entry) async {
    if (_openingRemote) return;
    if (_isSpeaking) {
      await ref.read(ttsServiceProvider).stop();
      if (mounted) setState(() => _isSpeaking = false);
    }

    ReaderBook readerBook;
    if (entry.isRemote) {
      setState(() => _openingRemote = true);
      try {
        final content =
            await ref.read(r2BookContentProvider(entry.r2Summary!).future);
        readerBook = ReaderBook.fromR2(content, color: entry.color);
      } catch (e) {
        if (!mounted) return;
        setState(() => _openingRemote = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load book: $e')),
        );
        return;
      }
      if (!mounted) return;
      setState(() => _openingRemote = false);
    } else {
      readerBook = ReaderBook(
        id: entry.id,
        level: entry.level,
        title: entry.title,
        author: entry.author,
        pages: entry.fallbackPages ?? const [],
        coverColor: entry.color,
      );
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
            child: BookReaderScreen(book: readerBook),
          ),
        ),
      ),
    );
  }

  Future<void> _toggleSpeak(String text) async {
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
    await tts.speak(text);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final repo = ref.watch(readingRepositoryProvider);
    final r2BooksAsync = repo.isConfigured ? ref.watch(r2BooksProvider) : null;
    final r2Books = r2BooksAsync?.value ?? const <R2BookSummary>[];
    final entries = _buildEntries(r2Books);

    final selectedId = _openBookId ?? (entries.isNotEmpty ? entries.first.id : null);
    final selected = _findEntry(entries, selectedId);

    // If the selected book is from R2, pre-load its content to show the real title!
    final selectedContentAsync = (selected != null && selected.isRemote)
        ? ref.watch(r2BookContentProvider(selected.r2Summary!))
        : null;

    final books = entries.map((e) {
      String title = e.title;
      if (e.isRemote && selected?.id == e.id) {
        final loaded = selectedContentAsync?.value;
        if (loaded != null) title = loaded.displayTitle;
      }
      return BookshelfBook(
        id: e.id,
        title: title,
        author: e.author,
        badge: e.level,
        coverImageUrl: e.r2Summary?.coverUrl,
        color: e.color,
        thickness: e.thickness,
      );
    }).toList();

    return Scaffold(
      backgroundColor: isDark ? AppColors.surfaceDark : const Color(0xFFF8F9FD),
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 12, 4),
                  child: Row(
                    children: [
                      Expanded(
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
                      if (repo.isConfigured)
                        IconButton(
                          tooltip: 'Refresh books',
                          icon: const Icon(Icons.refresh_rounded),
                          onPressed: () {
                            ref.invalidate(r2BookContentProvider);
                            ref.invalidate(r2BooksProvider);
                          },
                        ),
                    ],
                  ),
                ),
                if (r2BooksAsync?.isLoading ?? false)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  ),
                Bookshelf(
                  books: books,
                  value: selectedId,
                  onValueChange: _onBookChanged,
                  onBookDoubleTap: (id) {
                    final target = _findEntry(entries, id);
                    if (target != null) _openFullReader(target);
                  },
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
                      : _OpenBookPreviewCard(
                          key: ValueKey(selected.id),
                          entry: selected,
                          loadedContent: selectedContentAsync?.value,
                          isLoadingContent:
                              selectedContentAsync?.isLoading ?? false,
                          isSpeaking: _isSpeaking,
                          onToggleSpeak: () {
                            final loaded = selectedContentAsync?.value;
                            final text = loaded != null
                                ? loaded.allSentences
                                    .take(4)
                                    .map((s) => s.de)
                                    .join(' ')
                                : (selected.fallbackPages?.first ?? '');
                            _toggleSpeak(text);
                          },
                          onOpenBook: () => _openFullReader(selected),
                          onClose: () => _onBookChanged(null),
                        ),
                ),
              ],
            ),
            if (_openingRemote)
              Container(
                color: Colors.black26,
                child: const Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }
}

class _OpenBookPreviewCard extends StatelessWidget {
  const _OpenBookPreviewCard({
    super.key,
    required this.entry,
    required this.loadedContent,
    required this.isLoadingContent,
    required this.isSpeaking,
    required this.onToggleSpeak,
    required this.onOpenBook,
    required this.onClose,
  });

  final _ShelfEntry entry;
  final R2BookContent? loadedContent;
  final bool isLoadingContent;
  final bool isSpeaking;
  final VoidCallback onToggleSpeak;
  final VoidCallback onOpenBook;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final title = loadedContent?.displayTitle ?? entry.title;
    final previewText = loadedContent != null
        ? loadedContent!.allSentences.take(4).map((s) => s.de).join(' ')
        : (entry.fallbackPages?.first ?? '');

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E24) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: entry.color.withValues(alpha: isDark ? 0.55 : 0.28),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: entry.color.withValues(alpha: 0.12),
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
                  color: entry.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  entry.level,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : entry.color,
                  ),
                ),
              ),
              if (entry.r2Summary?.audioUrl != null) ...[
                const SizedBox(width: 6),
                Icon(Icons.headphones_rounded, size: 16, color: entry.color),
              ],
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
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
          if (isLoadingContent && previewText.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                previewText,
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
                  foregroundColor: isDark ? Colors.white : entry.color,
                  side: BorderSide(
                    color: entry.color.withValues(alpha: 0.45),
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
                  backgroundColor: entry.color,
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
