import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/tts_service.dart';
import '../../../core/config/app_locale.dart';
import '../../../core/i18n/strings.dart';
import '../../../core/i18n/translations.dart';
import '../../../core/providers.dart';
import '../../streak/data/streak_provider.dart';
import '../data/reading_repository.dart';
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
    this.sentencePages,
    this.audioUrl,
    this.srtCues = const [],
  });

  final String id;
  final String level;
  final String title;
  final String author;
  final List<String> pages;
  final Color coverColor;
  final List<List<BookSentence>>? sentencePages;
  final String? audioUrl;
  final List<SrtCue> srtCues;

  bool get hasTranslations =>
      sentencePages != null &&
      sentencePages!.any(
        (page) => page.any((s) => s.translations.isNotEmpty),
      );

  bool get hasAudio => audioUrl != null && audioUrl!.isNotEmpty;

  int get pageCount => sentencePages?.length ?? pages.length;

  String plainTextForPage(int index) {
    if (sentencePages != null && index < sentencePages!.length) {
      return sentencePages![index].map((s) => s.de).join(' ');
    }
    if (index < pages.length) return pages[index];
    return '';
  }

  /// Creates a [ReaderBook] from loaded Cloudflare R2 content.
  factory ReaderBook.fromR2(R2BookContent content, {required Color color}) {
    final structuredPages = content.pageNumbers
        .map((pageNum) => content.pages[pageNum] ?? const <BookSentence>[])
        .where((list) => list.isNotEmpty)
        .toList();

    return ReaderBook(
      id: content.summary.id,
      level: content.summary.level,
      title: content.displayTitle,
      author: 'Deutschy ${content.summary.level}',
      pages: structuredPages
          .map((list) => list.map((s) => s.de).join('\n\n'))
          .toList(),
      sentencePages: structuredPages,
      audioUrl: content.summary.audioUrl,
      srtCues: content.srtCues,
      coverColor: color,
    );
  }
}

enum _PaperTheme { light, sepia, dark }

/// Google Books-style full-screen reader with physical page-curl turning,
/// serif typography, bilingual translations, theme switcher, font-size
/// controls, reading progress, and synced MP3 + SRT audiobook playback.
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
  bool _showTranslations = true;
  _PaperTheme _paperTheme = _PaperTheme.light;

  // TTS fallback state (for books without an MP3).
  bool _isSpeaking = false;
  StreamSubscription<TtsState>? _ttsSub;

  // R2 MP3 audiobook state.
  AudioPlayer? _audioPlayer;
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration>? _durSub;
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<void>? _completeSub;
  Duration _position = Duration.zero;
  Duration _lastReportedPosition = Duration.zero;
  DateTime _lastReportTime = DateTime.now();
  Timer? _syncTimer;
  Duration _duration = Duration.zero;
  bool _audioLoaded = false;
  bool _isAudioPlaying = false;
  static const double _playbackSpeed = 1.0;

  // Auto-scroll state so the active spoken sentence stays visible.
  final Map<String, GlobalKey> _sentenceKeys = {};
  String? _lastScrolledSentenceKey;

  GlobalKey _keyForSentence(int pageIndex, int sentenceId) {
    final k = '${pageIndex}_$sentenceId';
    return _sentenceKeys.putIfAbsent(k, GlobalKey.new);
  }

  @override
  void initState() {
    super.initState();
    if (widget.book.hasAudio) {
      final player = AudioPlayer();
      _audioPlayer = player;
      _posSub = player.onPositionChanged.listen((pos) {
        if (!mounted) return;
        _lastReportedPosition = pos;
        _lastReportTime = DateTime.now();
        _applyPosition(pos);
      });
      _durSub = player.onDurationChanged.listen((dur) {
        if (!mounted || dur.inMilliseconds <= 0) return;
        setState(() => _duration = dur);
      });
      _stateSub = player.onPlayerStateChanged.listen((state) {
        if (!mounted) return;
        final playing = state == PlayerState.playing;
        if (playing) {
          _lastReportTime = DateTime.now();
          _startSyncTimer();
        } else {
          _stopSyncTimer();
        }
        setState(() => _isAudioPlaying = playing);
      });
      _completeSub = player.onPlayerComplete.listen((_) {
        if (!mounted) return;
        _stopSyncTimer();
        setState(() {
          _isAudioPlaying = false;
          _position = Duration.zero;
          _lastReportedPosition = Duration.zero;
        });
      });
    }
  }

  void _startSyncTimer() {
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (!mounted || !_isAudioPlaying) return;
      final elapsedMs =
          DateTime.now().difference(_lastReportTime).inMilliseconds;
      final interpolated = _lastReportedPosition +
          Duration(milliseconds: (elapsedMs * _playbackSpeed).round());
      final clamped = (_duration.inMilliseconds > 0 && interpolated > _duration)
          ? _duration
          : interpolated;
      _applyPosition(clamped);
    });
  }

  void _stopSyncTimer() {
    _syncTimer?.cancel();
    _syncTimer = null;
  }

  void _applyPosition(Duration pos) {
    final nextPage = _findPageIndexForPositionMs(pos.inMilliseconds);
    final pageChanged =
        _isAudioPlaying && nextPage != null && nextPage != _currentPage;
    setState(() {
      _position = pos;
      if (pageChanged) {
        _currentPage = nextPage;
        _lastScrolledSentenceKey = null;
      }
    });

    if (_isAudioPlaying && !pageChanged) {
      _maybeScrollToActiveSentence(pos.inMilliseconds);
    }
  }

  void _maybeScrollToActiveSentence(int posMs) {
    final pages = widget.book.sentencePages;
    if (pages == null || _currentPage >= pages.length) return;
    final currentSentences = pages[_currentPage];
    for (final sentence in currentSentences) {
      final timing = _timingForSentence(sentence);
      if (timing != null && posMs >= timing.startMs && posMs < timing.endMs) {
        final keyId = '${_currentPage}_${sentence.id}';
        if (keyId == _lastScrolledSentenceKey) return;
        _lastScrolledSentenceKey = keyId;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          final ctx = _sentenceKeys[keyId]?.currentContext;
          if (ctx != null) {
            Scrollable.ensureVisible(
              ctx,
              alignment: 0.4,
              duration: const Duration(milliseconds: 380),
              curve: Curves.easeOutCubic,
            );
          }
        });
        return;
      }
    }
  }

  @override
  void dispose() {
    _stopSyncTimer();
    _ttsSub?.cancel();
    if (_isSpeaking) {
      ref.read(ttsServiceProvider).stop();
    }
    _posSub?.cancel();
    _durSub?.cancel();
    _stateSub?.cancel();
    _completeSub?.cancel();
    _audioPlayer?.dispose();
    super.dispose();
  }

  Future<void> _toggleAudioPlayback() async {
    final player = _audioPlayer;
    final url = widget.book.audioUrl;
    if (player == null || url == null || url.isEmpty) {
      await _toggleSpeakCurrentPage();
      return;
    }

    if (_isAudioPlaying) {
      await player.pause();
      return;
    }

    try {
      if (!_audioLoaded) {
        await player.play(UrlSource(url));
        _audioLoaded = true;
        if (_playbackSpeed != 1.0) {
          await player.setPlaybackRate(_playbackSpeed);
        }
      } else {
        await player.resume();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Audio error: $e')),
      );
    }
  }

  Future<void> _seekAudioToMs(int ms) async {
    final player = _audioPlayer;
    final url = widget.book.audioUrl;
    if (player == null || url == null || url.isEmpty) return;

    final maxMs = _duration.inMilliseconds > 0 ? _duration.inMilliseconds : ms;
    final target = Duration(milliseconds: ms.clamp(0, maxMs));
    await player.setPlaybackRate(_playbackSpeed);
    if (!_audioLoaded) {
      await player.play(UrlSource(url), position: target);
      _audioLoaded = true;
    } else {
      await player.seek(target);
      if (!_isAudioPlaying) {
        await player.resume();
      }
    }
  }

  Future<void> _toggleSpeakCurrentPage() async {
    final tts = ref.read(ttsServiceProvider);
    if (_isSpeaking) {
      await tts.stop();
      if (mounted) setState(() => _isSpeaking = false);
      return;
    }
    final text = widget.book.plainTextForPage(_currentPage);
    if (text.trim().isEmpty) return;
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

  String _normalizeForMatch(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Returns `(startMs, endMs)` for [sentence], preferring JSON timestamps
  /// over `.srt` cues for maximum accuracy.
  ({int startMs, int endMs})? _timingForSentence(BookSentence sentence) {
    if (sentence.hasTiming) {
      return (startMs: sentence.startMs!, endMs: sentence.endMs!);
    }
    final cues = widget.book.srtCues;
    if (cues.isEmpty) return null;
    final target = _normalizeForMatch(sentence.de);
    if (target.isEmpty) return null;
    for (final cue in cues) {
      final candidate = _normalizeForMatch(cue.text);
      if (candidate == target ||
          candidate.contains(target) ||
          target.contains(candidate)) {
        return (startMs: cue.startMs, endMs: cue.endMs);
      }
    }
    return null;
  }

  int? _findPageIndexForPositionMs(int posMs) {
    final pages = widget.book.sentencePages;
    if (pages == null) return null;
    for (var pIdx = 0; pIdx < pages.length; pIdx++) {
      for (final sentence in pages[pIdx]) {
        final timing = _timingForSentence(sentence);
        if (timing != null && posMs >= timing.startMs && posMs < timing.endMs) {
          return pIdx;
        }
      }
    }
    return null;
  }

  bool _isSentenceActive(BookSentence sentence) {
    if (!_isAudioPlaying && _position == Duration.zero) return false;
    final timing = _timingForSentence(sentence);
    if (timing == null) return false;
    final ms = _position.inMilliseconds;
    return ms >= timing.startMs && ms < timing.endMs;
  }

  int _activeWordIndexForSentence(BookSentence sentence) {
    final ms = _position.inMilliseconds;

    // 1. Exact per-word timestamps from JSON if available.
    if (sentence.words.isNotEmpty) {
      for (var i = 0; i < sentence.words.length; i++) {
        final w = sentence.words[i];
        if (ms >= w.startMs && ms < w.endMs) return i;
      }
      if (ms >= sentence.words.last.endMs) return sentence.words.length - 1;
      return 0;
    }

    // 2. Proportional character-weighted estimate within sentence window.
    final timing = _timingForSentence(sentence);
    if (timing == null || timing.endMs <= timing.startMs) return -1;
    final words = sentence.de
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return -1;

    final progress =
        ((ms - timing.startMs) / (timing.endMs - timing.startMs)).clamp(0.0, 1.0);
    final weights = words.map((w) => w.length + 2).toList();
    final totalWeight = weights.fold<int>(0, (sum, w) => sum + w);
    final target = progress * totalWeight;
    var accum = 0;
    for (var i = 0; i < words.length; i++) {
      accum += weights[i];
      if (target <= accum) return i;
    }
    return words.length - 1;
  }

  Widget _buildHighlightedGermanText(
    BookSentence sentence, {
    required bool isActive,
    required TextStyle baseStyle,
    TextAlign textAlign = TextAlign.start,
  }) {
    if (!isActive) {
      return Directionality(
        textDirection: TextDirection.ltr,
        child: Text(sentence.de, textAlign: textAlign, style: baseStyle),
      );
    }

    final words = sentence.de
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final activeWordIdx = _activeWordIndexForSentence(sentence);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text.rich(
        TextSpan(
          children: [
            for (var i = 0; i < words.length; i++) ...[
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 90),
                  padding: EdgeInsets.symmetric(
                    horizontal: i == activeWordIdx ? 4 : 0,
                    vertical: i == activeWordIdx ? 1 : 0,
                  ),
                  decoration: BoxDecoration(
                    color: i == activeWordIdx
                        ? const Color(0xFFF97316)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    words[i],
                    style: i == activeWordIdx
                        ? baseStyle.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          )
                        : baseStyle,
                  ),
                ),
              ),
              if (i < words.length - 1) TextSpan(text: ' ', style: baseStyle),
            ],
          ],
        ),
        textAlign: textAlign,
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    final totalPages = widget.book.pageCount;
    final progress = totalPages > 0 ? ((_currentPage + 1) / totalPages) : 0.0;
    final percent = (progress * 100).round();
    final locale = ref.watch(appLocaleProvider);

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
                    if (widget.book.hasTranslations)
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints(
                            minWidth: 36, minHeight: 36),
                        padding: EdgeInsets.zero,
                        tooltip: t(context, Str.toggleTranslations),
                        icon: Icon(
                          _showTranslations
                              ? Icons.translate_rounded
                              : Icons.subtitles_off_outlined,
                          size: 20,
                          color: _showTranslations
                              ? widget.book.coverColor
                              : _mutedInkColor,
                        ),
                        onPressed: () => setState(
                            () => _showTranslations = !_showTranslations),
                      ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      constraints:
                          const BoxConstraints(minWidth: 36, minHeight: 36),
                      padding: EdgeInsets.zero,
                      tooltip: 'A-',
                      icon: Icon(Icons.text_decrease_rounded,
                          size: 20, color: _inkColor),
                      onPressed: _fontSize <= 14
                          ? null
                          : () => setState(() => _fontSize -= 1.5),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      constraints:
                          const BoxConstraints(minWidth: 36, minHeight: 36),
                      padding: EdgeInsets.zero,
                      tooltip: 'A+',
                      icon: Icon(Icons.text_increase_rounded,
                          size: 20, color: _inkColor),
                      onPressed: _fontSize >= 26
                          ? null
                          : () => setState(() => _fontSize += 1.5),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      constraints:
                          const BoxConstraints(minWidth: 36, minHeight: 36),
                      padding: EdgeInsets.zero,
                      tooltip: 'Paper theme',
                      icon: Icon(Icons.palette_outlined,
                          size: 20, color: _inkColor),
                      onPressed: _cyclePaperTheme,
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      constraints:
                          const BoxConstraints(minWidth: 36, minHeight: 36),
                      padding: EdgeInsets.zero,
                      tooltip: (widget.book.hasAudio
                              ? _isAudioPlaying
                              : _isSpeaking)
                          ? t(context, Str.readingStopAudio)
                          : t(context, Str.readingReadAloud),
                      icon: Icon(
                        widget.book.hasAudio
                            ? (_isAudioPlaying
                                ? Icons.pause_circle_filled_rounded
                                : Icons.play_circle_filled_rounded)
                            : (_isSpeaking
                                ? Icons.stop_circle_rounded
                                : Icons.volume_up_rounded),
                        size: widget.book.hasAudio ? 24 : 21,
                        color: (widget.book.hasAudio
                                ? _isAudioPlaying
                                : _isSpeaking)
                            ? widget.book.coverColor
                            : _inkColor,
                      ),
                      onPressed: widget.book.hasAudio
                          ? _toggleAudioPlayback
                          : _toggleSpeakCurrentPage,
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
                            ref
                                .read(streakProvider.notifier)
                                .recordBrick(BrickSource.reading);
                            if (_isSpeaking) {
                              ref.read(ttsServiceProvider).stop();
                            }
                            setState(() {
                              _currentPage = idx;
                              _isSpeaking = false;
                            });
                          },
                          itemBuilder: (context, index) {
                            return _buildPageContent(
                              index: index,
                              languageCode: locale.languageCode,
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

  Widget _buildPageContent({
    required int index,
    required String languageCode,
  }) {
    final structured = widget.book.sentencePages != null &&
            index < widget.book.sentencePages!.length
        ? widget.book.sentencePages![index]
        : null;

    if (structured == null) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 36, 28, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (index == 0) _buildTitleHeader(),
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
    }

    // Cover/title page looks centered like a printed book.
    if (index == 0 && structured.length <= 4) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 40, 28, 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                widget.book.level.toUpperCase(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.4,
                  color: _mutedInkColor,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                width: 48,
                height: 2,
                color: widget.book.coverColor.withValues(alpha: 0.7),
              ),
              const SizedBox(height: 24),
              for (var i = 0; i < structured.length; i++) ...[
                Builder(builder: (context) {
                  final sentence = structured[i];
                  final isActive = _isSentenceActive(sentence);
                  final timing = _timingForSentence(sentence);
                  final baseStyle = TextStyle(
                    fontFamily: 'serif',
                    fontSize: i == 0 ? _fontSize + 10 : _fontSize - 1,
                    fontWeight: i == 0 ? FontWeight.w800 : FontWeight.w400,
                    color: i == 0 ? _inkColor : _mutedInkColor,
                    height: 1.35,
                  );

                  return GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: (widget.book.hasAudio && timing != null)
                        ? () => _seekAudioToMs(timing.startMs)
                        : null,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isActive ? 8 : 0,
                        vertical: isActive ? 4 : 0,
                      ),
                      decoration: BoxDecoration(
                        color: isActive
                            ? const Color(0xFFF97316).withValues(
                                alpha: _paperTheme == _PaperTheme.dark
                                    ? 0.22
                                    : 0.14,
                              )
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: _buildHighlightedGermanText(
                        sentence,
                        isActive: isActive,
                        baseStyle: baseStyle,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }),
                if (_showTranslations &&
                    languageCode != 'de' &&
                    structured[i].localized(languageCode).isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    structured[i].localized(languageCode),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: _fontSize - 3.5,
                      color: widget.book.coverColor.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                SizedBox(height: i == 0 ? 18 : 12),
              ],
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final sentence in structured) ...[
            Builder(builder: (context) {
              final isActive = _isSentenceActive(sentence);
              final translation = languageCode == 'de'
                  ? ''
                  : sentence.localized(languageCode);
              final timing = _timingForSentence(sentence);
              final baseStyle = TextStyle(
                fontFamily: 'serif',
                fontSize: _fontSize,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                height: 1.6,
                color: _inkColor,
              );

              return GestureDetector(
                key: index == _currentPage
                    ? _keyForSentence(index, sentence.id)
                    : null,
                behavior: HitTestBehavior.translucent,
                onTap: (widget.book.hasAudio && timing != null)
                    ? () {
                        _lastScrolledSentenceKey = null;
                        _seekAudioToMs(timing.startMs);
                      }
                    : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: EdgeInsets.symmetric(
                    horizontal: isActive ? 10 : 2,
                    vertical: isActive ? 6 : 2,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? const Color(0xFFF97316).withValues(
                            alpha: _paperTheme == _PaperTheme.dark ? 0.22 : 0.14)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHighlightedGermanText(
                        sentence,
                        isActive: isActive,
                        baseStyle: baseStyle,
                      ),
                      if (_showTranslations && translation.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Directionality(
                          textDirection: languageCode == 'ar'
                              ? TextDirection.rtl
                              : TextDirection.ltr,
                          child: Text(
                            translation,
                            style: TextStyle(
                              fontSize: (_fontSize - 3.5).clamp(11.5, 20.0),
                              height: 1.4,
                              color: _mutedInkColor,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildTitleHeader() {
    return Column(
      children: [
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
            color: widget.book.coverColor.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 28),
      ],
    );
  }
}
