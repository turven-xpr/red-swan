import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/i18n/translations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_top_header.dart';
import '../../../shared/widgets/offline_state_view.dart';
import '../data/reading_offline_store.dart';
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
  int _activeShelfIndex = 0;
  final List<GlobalKey> _shelfKeys = [];
  final ScrollController _scrollController = ScrollController();
  bool _openingRemote = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_shelfKeys.isEmpty) return;

    // Pick the shelf closest to the upper reading zone of the viewport so the
    // airplane glides smoothly as the user scrolls through the shelves.
    final renderViewport = _scrollController.hasClients;
    if (!renderViewport) return;

    const anchorY = 180.0;
    int bestIndex = _activeShelfIndex;
    double bestDist = double.infinity;

    for (var i = 0; i < _shelfKeys.length; i++) {
      final ctx = _shelfKeys[i].currentContext;
      if (ctx == null) continue;
      final box = ctx.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) continue;
      final topY = box.localToGlobal(Offset.zero).dy;
      final dist = (topY - anchorY).abs();
      if (dist < bestDist) {
        bestDist = dist;
        bestIndex = i;
      }
    }

    // If scrolled all the way to the bottom, land on the last shelf.
    final pos = _scrollController.position;
    if (pos.maxScrollExtent > 0 && pos.pixels >= pos.maxScrollExtent - 24) {
      bestIndex = _shelfKeys.length - 1;
    }

    if (bestIndex != _activeShelfIndex && mounted) {
      setState(() => _activeShelfIndex = bestIndex);
    }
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

  void _onBookChanged(String? id) {
    if (!mounted) return;
    setState(() {
      _openBookId = id;
    });
  }

  Future<void> _openFullReader(_ShelfEntry entry) async {
    if (_openingRemote) return;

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
          const SnackBar(
            content: Text(
              'You are offline. Download this book when online to read it offline.',
            ),
          ),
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

  String _shelfDescription(BuildContext context, String level) {
    switch (level) {
      case 'A1':
        return t(context, Str.readingShelfDescA1);
      case 'A2':
        return t(context, Str.readingShelfDescA2);
      case 'B1':
        return t(context, Str.readingShelfDescB1);
      case 'B2':
        return t(context, Str.readingShelfDescB2);
      default:
        return t(context, Str.readingShelfDescDefault);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final repo = ref.watch(readingRepositoryProvider);
    final offline = ref.watch(readingOfflineProvider);
    final r2BooksAsync = repo.isConfigured ? ref.watch(r2BooksProvider) : null;
    final r2Books = r2BooksAsync?.value ?? const <R2BookSummary>[];
    final entries = _buildEntries(r2Books);

    final selectedId = _openBookId ?? (entries.isNotEmpty ? entries.first.id : null);

    // Load each R2 book's JSON content (cached by Riverpod) so every spine
    // shows the real title from inside the JSON (e.g. "Die falsche Tasche")
    // instead of the raw filename.
    final books = entries.map((e) {
      String title = e.title;
      if (e.isRemote) {
        final loaded = ref.watch(r2BookContentProvider(e.r2Summary!)).value;
        if (loaded != null && loaded.displayTitle.trim().isNotEmpty) {
          title = loaded.displayTitle.trim();
        }
      }
      return BookshelfBook(
        id: e.id,
        title: title,
        author: e.author,
        badge: e.level,
        coverImageUrl: e.r2Summary?.coverUrl,
        color: e.color,
        thickness: e.thickness,
        isDownloaded: e.isRemote && offline.downloadedIds.contains(e.id),
        isDownloading: e.isRemote && offline.downloadingIds.contains(e.id),
        onDownloadTap: e.isRemote
            ? () {
                ref
                    .read(readingOfflineProvider.notifier)
                    .downloadBook(e.r2Summary!);
              }
            : null,
      );
    }).toList();

    // Build dynamic shelf titles & short descriptions (4 books per shelf)
    const perShelf = 4;
    final shelfCount = (books.length / perShelf).ceil();
    while (_shelfKeys.length < shelfCount) {
      _shelfKeys.add(GlobalKey());
    }
    final shelfTitles = <String>[];
    final shelfSubtitles = <String>[];
    for (var s = 0; s < shelfCount; s++) {
      final start = s * perShelf;
      final end = (start + perShelf).clamp(0, books.length);
      final slice = books.sublist(start, end);
      final levels = slice
          .map((b) => b.badge)
          .whereType<String>()
          .toSet()
          .toList();
      final levelLabel = levels.isNotEmpty ? levels.join(' · ') : '';
      final primaryLevel = levels.isNotEmpty ? levels.first.toUpperCase() : '';
      shelfTitles.add(
        levelLabel.isNotEmpty
            ? '$levelLabel — Shelf ${s + 1}'
            : 'Shelf ${s + 1}',
      );
      shelfSubtitles.add(_shelfDescription(context, primaryLevel));
    }

    return Scaffold(
      backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              controller: _scrollController,
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                AppTopHeader(
                  backgroundColor:
                      isDark ? AppColors.surfaceDark : Colors.white,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 12, 4),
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
                if (r2BooksAsync?.hasError ?? false)
                  OfflineStateView(
                    compact: true,
                    retryLabel: t(context, Str.retryButton),
                    onRetry: () {
                      ref.invalidate(r2BookContentProvider);
                      ref.invalidate(r2BooksProvider);
                    },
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
                  shelfTitles: shelfTitles,
                  shelfSubtitles: shelfSubtitles,
                  activeShelfIndex: _activeShelfIndex.clamp(
                    0,
                    shelfCount > 0 ? shelfCount - 1 : 0,
                  ),
                  onShelfTap: (idx) {
                    setState(() => _activeShelfIndex = idx);
                  },
                  shelfKeys: _shelfKeys,
                  onValueChange: (id) {
                    if (id != null) {
                      final idx = books.indexWhere((b) => b.id == id);
                      if (idx >= 0) {
                        final shelfIdx = idx ~/ perShelf;
                        if (shelfIdx != _activeShelfIndex) {
                          setState(() => _activeShelfIndex = shelfIdx);
                        }
                      }
                    }
                    _onBookChanged(id);
                  },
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
