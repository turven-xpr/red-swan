import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/tts_service.dart';
import '../../../core/i18n/strings.dart';
import '../../../core/i18n/translations.dart';
import '../../../core/providers.dart';
import 'widgets/page_curl_view.dart';

/// Immutable model representing a readable book in [BookReaderScreen].
class ReaderBook {
  const ReaderBook({
    required this.id,
    required this.level,
    required this.title,
    required this.author,
    required this.pages,
    required this.coverColor,
  });

  final String id;
  final String level;
  final String title;
  final String author;
  final List<String> pages;
  final Color coverColor;
}

enum _PaperTheme { light, sepia, dark }

/// Google Books-style full-screen reader with framed paper pages,
/// serif typography, pinch-to-zoom, swipeable pages, theme switcher,
/// font-size controls, reading progress, and TTS read-aloud.
class BookReaderScreen extends ConsumerStatefulWidget {
  const BookReaderScreen({
    super.key,
    required this.book,
  });

  final ReaderBook book;

  @override
  ConsumerState<BookReaderScreen> createState() => _BookReaderScreenState();
}

class _BookReaderScreenState extends ConsumerState<BookReaderScreen> {
  int _currentPage = 0;
  double _fontSize = 17.0;
  bool _showChrome = true;
  bool _isSpeaking = false;
  _PaperTheme _paperTheme = _PaperTheme.light;
  StreamSubscription<TtsState>? _ttsSub;

  @override
  void dispose() {
    _ttsSub?.cancel();
    if (_isSpeaking) {
      ref.read(ttsServiceProvider).stop();
    }
    super.dispose();
  }

  Future<void> _toggleSpeakCurrentPage() async {
    final tts = ref.read(ttsServiceProvider);
    if (_isSpeaking) {
      await tts.stop();
      if (mounted) setState(() => _isSpeaking = false);
      return;
    }
    final text = widget.book.pages[_currentPage];
    await _ttsSub?.cancel();
    _ttsSub = tts.state.listen((state) {
      if (mounted) {
        setState(() => _isSpeaking = state == TtsState.playing);
      }
    });
    await tts.speak(text);
  }

  void _cyclePaperTheme() {
    setState(() {
      switch (_paperTheme) {
        case _PaperTheme.light:
          _paperTheme = _PaperTheme.sepia;
          break;
        case _PaperTheme.sepia:
          _paperTheme = _PaperTheme.dark;
          break;
        case _PaperTheme.dark:
          _paperTheme = _PaperTheme.light;
          break;
      }
    });
  }

  Color get _backdropColor {
    switch (_paperTheme) {
      case _PaperTheme.light:
        return const Color(0xFFEDF2FC);
      case _PaperTheme.sepia:
        return const Color(0xFFEDE3D1);
      case _PaperTheme.dark:
        return const Color(0xFF0E1015);
    }
  }

  Color get _paperColor {
    switch (_paperTheme) {
      case _PaperTheme.light:
        return Colors.white;
      case _PaperTheme.sepia:
        return const Color(0xFFFBF5E8);
      case _PaperTheme.dark:
        return const Color(0xFF1A1D24);
    }
  }

  Color get _inkColor {
    switch (_paperTheme) {
      case _PaperTheme.light:
        return const Color(0xFF1F242D);
      case _PaperTheme.sepia:
        return const Color(0xFF3B2F1E);
      case _PaperTheme.dark:
        return const Color(0xFFE7E9EE);
    }
  }

  Color get _mutedInkColor {
    switch (_paperTheme) {
      case _PaperTheme.light:
        return const Color(0xFF6B7280);
      case _PaperTheme.sepia:
        return const Color(0xFF7B6952);
      case _PaperTheme.dark:
        return const Color(0xFF9AA1AF);
    }
  }

  Color get _flapColor {
    switch (_paperTheme) {
      case _PaperTheme.light:
        return const Color(0xFFF3EFE6);
      case _PaperTheme.sepia:
        return const Color(0xFFEDE3CD);
      case _PaperTheme.dark:
        return const Color(0xFF252933);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalPages = widget.book.pages.length;
    final progress =
        totalPages > 0 ? ((_currentPage + 1) / totalPages) : 0.0;
    final percent = (progress * 100).round();

    return Scaffold(
      backgroundColor: _backdropColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top reader toolbar (toggled by tapping the page)
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              height: _showChrome ? 54 : 0,
              curve: Curves.easeOutCubic,
              clipBehavior: Clip.hardEdge,
              decoration: const BoxDecoration(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back_rounded, color: _inkColor),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.book.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: _inkColor,
                            ),
                          ),
                          Text(
                            '${widget.book.level} · ${widget.book.author}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: _mutedInkColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'A-',
                      icon: Icon(Icons.text_decrease_rounded,
                          size: 20, color: _inkColor),
                      onPressed: _fontSize <= 14
                          ? null
                          : () => setState(() => _fontSize -= 1.5),
                    ),
                    IconButton(
                      tooltip: 'A+',
                      icon: Icon(Icons.text_increase_rounded,
                          size: 20, color: _inkColor),
                      onPressed: _fontSize >= 26
                          ? null
                          : () => setState(() => _fontSize += 1.5),
                    ),
                    IconButton(
                      tooltip: 'Paper theme',
                      icon: Icon(Icons.palette_outlined,
                          size: 20, color: _inkColor),
                      onPressed: _cyclePaperTheme,
                    ),
                    IconButton(
                      tooltip: _isSpeaking
                          ? t(context, Str.readingStopAudio)
                          : t(context, Str.readingReadAloud),
                      icon: Icon(
                        _isSpeaking
                            ? Icons.stop_circle_rounded
                            : Icons.volume_up_rounded,
                        color: _isSpeaking
                            ? widget.book.coverColor
                            : _inkColor,
                      ),
                      onPressed: _toggleSpeakCurrentPage,
                    ),
                  ],
                ),
              ),
            ),

            // Framed Google Books paper stage with physical page-curl effect
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
                child: Container(
                  decoration: BoxDecoration(
                    color: _paperColor,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: _paperTheme == _PaperTheme.dark ? 0.5 : 0.08,
                        ),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      Expanded(
                        child: PageCurlView(
                          itemCount: totalPages,
                          currentPage: _currentPage,
                          paperColor: _paperColor,
                          flapColor: _flapColor,
                          onTap: () =>
                              setState(() => _showChrome = !_showChrome),
                          onPageChanged: (idx) {
                            if (_isSpeaking) {
                              ref.read(ttsServiceProvider).stop();
                            }
                            setState(() {
                              _currentPage = idx;
                              _isSpeaking = false;
                            });
                          },
                          itemBuilder: (context, index) {
                            return SingleChildScrollView(
                              padding:
                                  const EdgeInsets.fromLTRB(28, 36, 28, 24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (index == 0) ...[
                                    Text(
                                      widget.book.level.toUpperCase(),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 2.2,
                                        color: _mutedInkColor,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      widget.book.title,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: 'serif',
                                        fontSize: _fontSize + 8,
                                        fontWeight: FontWeight.w700,
                                        color: _inkColor,
                                        height: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Center(
                                      child: Container(
                                        width: 44,
                                        height: 2,
                                        color: widget.book.coverColor
                                            .withValues(alpha: 0.6),
                                      ),
                                    ),
                                    const SizedBox(height: 28),
                                  ],
                                  Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text(
                                      widget.book.pages[index],
                                      style: TextStyle(
                                        fontFamily: 'serif',
                                        fontSize: _fontSize,
                                        height: 1.75,
                                        color: _inkColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      // Bottom page footer matching the Google Books style
                      Padding(
                        padding: const EdgeInsets.fromLTRB(22, 6, 22, 16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  t(
                                    context,
                                    Str.readingPageOf,
                                    args: ['${_currentPage + 1}', '$totalPages'],
                                  ),
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                    color: _mutedInkColor,
                                  ),
                                ),
                                Text(
                                  '$percent%',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: _mutedInkColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(2),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 2.5,
                                backgroundColor:
                                    _mutedInkColor.withValues(alpha: 0.18),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  widget.book.coverColor,
                                ),
                              ),
                            ),
                          ],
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
    );
  }
}
