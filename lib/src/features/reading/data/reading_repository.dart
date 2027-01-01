import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/config/app_config.dart';

const _kBooksCacheKey = 'reading_books_cache_v1';
const _kBookRawPrefix = 'reading_book_raw_v1_';
const _kBookSrtPrefix = 'reading_book_srt_v1_';

/// Metadata for a book discovered inside the Cloudflare R2 `books/` prefix.
class R2BookSummary {
  const R2BookSummary({
    required this.id,
    required this.title,
    required this.level,
    required this.jsonUrl,
    this.audioUrl,
    this.srtUrl,
    this.coverUrl,
    this.sizeBytes,
  });

  final String id;
  final String title;
  final String level;
  final String jsonUrl;
  final String? audioUrl;
  final String? srtUrl;
  final String? coverUrl;
  final int? sizeBytes;

  factory R2BookSummary.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? json['jsonKey'] ?? '').toString();
    return R2BookSummary(
      id: id,
      title: (json['title'] ?? 'Book').toString(),
      level: (json['level'] ?? _inferLevel(id)).toString(),
      jsonUrl: (json['jsonUrl'] ?? '').toString(),
      audioUrl: json['audioUrl']?.toString(),
      srtUrl: json['srtUrl']?.toString(),
      coverUrl: json['coverUrl']?.toString(),
      sizeBytes: (json['size'] as num?)?.toInt(),
    );
  }

  static String _inferLevel(String id) {
    final match = RegExp(r'\b(A0|A1|A2|B1|B2|C1|C2)\b', caseSensitive: false)
        .firstMatch(id);
    if (match != null) return match.group(1)!.toUpperCase();
    return 'A1';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is R2BookSummary &&
            other.id == id &&
            other.jsonUrl == jsonUrl &&
            other.audioUrl == audioUrl &&
            other.srtUrl == srtUrl &&
            other.coverUrl == coverUrl);
  }

  @override
  int get hashCode => Object.hash(id, jsonUrl, audioUrl, srtUrl, coverUrl);
}

/// Optional word-level timing inside a [BookSentence] (from JSON timestamps).
class BookWord {
  const BookWord({
    required this.text,
    required this.startMs,
    required this.endMs,
  });

  final String text;
  final int startMs;
  final int endMs;

  factory BookWord.fromJson(Map<String, dynamic> json) {
    final startMs = (json['startMs'] as num?)?.toInt() ??
        (((json['start'] as num?)?.toDouble() ?? 0) * 1000).round();
    final endMs = (json['endMs'] as num?)?.toInt() ??
        (((json['end'] as num?)?.toDouble() ?? 0) * 1000).round();
    return BookWord(
      text: (json['word'] ?? json['text'] ?? '').toString(),
      startMs: startMs,
      endMs: endMs,
    );
  }
}

/// A single sentence line in an R2 book JSON with German text, translations,
/// and optional sentence/word timestamps.
class BookSentence {
  const BookSentence({
    required this.id,
    required this.page,
    required this.de,
    this.translations = const {},
    this.startMs,
    this.endMs,
    this.words = const [],
  });

  final int id;
  final int page;
  final String de;
  final Map<String, String> translations;
  final int? startMs;
  final int? endMs;
  final List<BookWord> words;

  bool get hasTiming => startMs != null && endMs != null && endMs! > startMs!;

  String localized(String languageCode) {
    if (languageCode == 'de') return de;
    final direct = translations[languageCode];
    if (direct != null && direct.trim().isNotEmpty) return direct;
    final english = translations['en'];
    if (english != null && english.trim().isNotEmpty) return english;
    return translations.values.firstWhere(
      (v) => v.trim().isNotEmpty,
      orElse: () => '',
    );
  }

  factory BookSentence.fromJson(Map<String, dynamic> json, int fallbackId) {
    final translations = <String, String>{};
    if (json['translations'] is Map) {
      for (final entry in (json['translations'] as Map).entries) {
        final v = entry.value?.toString() ?? '';
        if (v.trim().isNotEmpty) {
          translations[entry.key.toString()] = v;
        }
      }
    }
    for (final code in const ['en', 'ar', 'fr', 'es']) {
      final flat = json[code]?.toString();
      if (flat != null &&
          flat.trim().isNotEmpty &&
          !translations.containsKey(code)) {
        translations[code] = flat;
      }
    }

    int? startMs;
    if (json['startMs'] is num) {
      startMs = (json['startMs'] as num).toInt();
    } else if (json['start'] is num) {
      startMs = ((json['start'] as num).toDouble() * 1000).round();
    }

    int? endMs;
    if (json['endMs'] is num) {
      endMs = (json['endMs'] as num).toInt();
    } else if (json['end'] is num) {
      endMs = ((json['end'] as num).toDouble() * 1000).round();
    }

    final words = <BookWord>[];
    if (json['words'] is List) {
      for (final w in (json['words'] as List).whereType<Map>()) {
        final parsed = BookWord.fromJson(Map<String, dynamic>.from(w));
        if (parsed.text.isNotEmpty) words.add(parsed);
      }
    }

    return BookSentence(
      id: (json['id'] as num?)?.toInt() ?? fallbackId,
      page: (json['page'] as num?)?.toInt() ?? 1,
      de: (json['de'] ?? json['text'] ?? '').toString(),
      translations: translations,
      startMs: startMs,
      endMs: endMs,
      words: words,
    );
  }
}

/// A single subtitle cue parsed from an `.srt` or `.vtt` file.
class SrtCue {
  const SrtCue({
    required this.startMs,
    required this.endMs,
    required this.text,
  });

  final int startMs;
  final int endMs;
  final String text;
}

/// Full loaded content of an R2 book (grouped by page number + optional SRT).
class R2BookContent {
  const R2BookContent({
    required this.summary,
    required this.pages,
    required this.pageNumbers,
    this.srtCues = const [],
  });

  final R2BookSummary summary;
  final Map<int, List<BookSentence>> pages;
  final List<int> pageNumbers;
  final List<SrtCue> srtCues;

  String get displayTitle {
    final firstPage = pageNumbers.isNotEmpty ? pages[pageNumbers.first] : null;
    if (firstPage != null && firstPage.isNotEmpty) {
      final title = firstPage.first.de.trim();
      if (title.isNotEmpty && title.length <= 60) return title;
    }
    return summary.title;
  }

  String get displaySubtitle {
    final firstPage = pageNumbers.isNotEmpty ? pages[pageNumbers.first] : null;
    if (firstPage != null && firstPage.length > 1) {
      return firstPage[1].de.trim();
    }
    return summary.level;
  }

  List<BookSentence> get allSentences {
    final out = <BookSentence>[];
    for (final p in pageNumbers) {
      out.addAll(pages[p] ?? const []);
    }
    return out;
  }
}

/// Fetches books, their JSON pages/translations, and optional SRT cues
/// from the Cloudflare R2 Worker.
class ReadingRepository {
  ReadingRepository({
    Dio? dio,
    String baseUrl = kListeningApiUrl,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 20),
              ),
            ),
        _baseUrl = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');

  final Dio _dio;
  final String _baseUrl;

  bool get isConfigured => _baseUrl.isNotEmpty;

  Future<List<R2BookSummary>> fetchBooks() async {
    if (_baseUrl.isEmpty) return const [];

    try {
      final response = await _dio.get<dynamic>('$_baseUrl/books');
      final data = response.data is String
          ? jsonDecode(response.data as String)
          : response.data;
      final rawList = data is Map ? data['books'] : data;
      if (rawList is List) {
        final books = rawList
            .whereType<Map>()
            .map((e) => R2BookSummary.fromJson(Map<String, dynamic>.from(e)))
            .where((b) => b.jsonUrl.isNotEmpty)
            .toList();
        if (books.isNotEmpty) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_kBooksCacheKey, jsonEncode(rawList));
        }
        return books;
      }
    } on DioException catch (e) {
      // Fallback when the deployed Worker doesn't have `/books` yet:
      // discover `books/*` items from `/tracks`.
      if (e.response?.statusCode == 404) {
        return _fetchBooksViaTracksFallback();
      }
      final cached = await _readCachedBooks();
      if (cached.isNotEmpty) return cached;
      rethrow;
    } catch (_) {
      final cached = await _readCachedBooks();
      if (cached.isNotEmpty) return cached;
      rethrow;
    }

    return const [];
  }

  Future<List<R2BookSummary>> _readCachedBooks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kBooksCacheKey);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => R2BookSummary.fromJson(Map<String, dynamic>.from(e)))
          .where((b) => b.jsonUrl.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<List<R2BookSummary>> _fetchBooksViaTracksFallback() async {
    final response = await _dio.get<dynamic>('$_baseUrl/tracks');
    final data = response.data is String
        ? jsonDecode(response.data as String)
        : response.data;
    final rawList = data is Map ? data['tracks'] : data;
    if (rawList is! List) return const [];

    final books = <R2BookSummary>[];
    for (final item in rawList.whereType<Map>()) {
      final map = Map<String, dynamic>.from(item);
      final id = (map['id'] ?? '').toString();
      if (!id.toLowerCase().startsWith('books/')) continue;

      final captionsUrl = map['captionsUrl']?.toString();
      if (captionsUrl == null || !captionsUrl.toLowerCase().endsWith('.json')) {
        continue;
      }

      final audioUrl = map['audioUrl']?.toString();
      final srtUrl = captionsUrl.replaceAll(
          RegExp(r'\.json$', caseSensitive: false), '.srt');
      final coverUrl = captionsUrl.replaceAll(
          RegExp(r'\.json$', caseSensitive: false), '.jpg');

      books.add(
        R2BookSummary(
          id: id,
          title: (map['title'] ?? 'Book').toString(),
          level: R2BookSummary._inferLevel(id),
          jsonUrl: captionsUrl,
          audioUrl: audioUrl,
          srtUrl: srtUrl,
          coverUrl: coverUrl,
          sizeBytes: (map['size'] as num?)?.toInt(),
        ),
      );
    }
    return books;
  }

  Future<R2BookContent> fetchBookContent(R2BookSummary summary) async {
    final hash = sha1.convert(utf8.encode(summary.id)).toString();
    final jsonCacheKey = '$_kBookRawPrefix$hash';
    final srtCacheKey = '$_kBookSrtPrefix$hash';
    final prefs = await SharedPreferences.getInstance();

    String rawJson;
    String rawSrt = '';
    try {
      final jsonFuture = _dio.get<String>(
        summary.jsonUrl,
        options: Options(responseType: ResponseType.plain),
      );
      final srtFuture = summary.srtUrl != null
          ? _dio
              .get<String>(
                summary.srtUrl!,
                options: Options(responseType: ResponseType.plain),
              )
              .catchError((_) => Response<String>(
                    requestOptions: RequestOptions(path: summary.srtUrl!),
                    data: '',
                  ))
          : null;

      final jsonRes = await jsonFuture;
      rawJson = jsonRes.data ?? '[]';
      if (rawJson.trim().isNotEmpty) {
        await prefs.setString(jsonCacheKey, rawJson);
      }
      if (srtFuture != null) {
        final srtRes = await srtFuture;
        rawSrt = srtRes.data ?? '';
        if (rawSrt.trim().isNotEmpty) {
          await prefs.setString(srtCacheKey, rawSrt);
        }
      }
    } catch (_) {
      final cachedJson = prefs.getString(jsonCacheKey);
      if (cachedJson == null || cachedJson.trim().isEmpty) {
        rethrow;
      }
      rawJson = cachedJson;
      rawSrt = prefs.getString(srtCacheKey) ?? '';
    }

    final decoded = jsonDecode(rawJson);

    final rawList = decoded is List
        ? decoded
        : (decoded is Map ? (decoded['sentences'] ?? decoded['pages'] ?? const []) : const []);

    final grouped = <int, List<BookSentence>>{};
    if (rawList is List) {
      for (var i = 0; i < rawList.length; i++) {
        final item = rawList[i];
        if (item is! Map) continue;
        final sentence =
            BookSentence.fromJson(Map<String, dynamic>.from(item), i + 1);
        if (sentence.de.trim().isEmpty) continue;
        grouped.putIfAbsent(sentence.page, () => []).add(sentence);
      }
    }

    final pageNumbers = grouped.keys.toList()..sort();

    List<SrtCue> srtCues = const [];
    if (rawSrt.trim().isNotEmpty) {
      srtCues = _parseSrtOrVtt(rawSrt);
    }

    return R2BookContent(
      summary: summary,
      pages: grouped,
      pageNumbers: pageNumbers,
      srtCues: srtCues,
    );
  }

  List<SrtCue> _parseSrtOrVtt(String raw) {
    final blocks = raw
        .replaceAll('\r\n', '\n')
        .split(RegExp(r'\n\s*\n'))
        .map((b) => b.trim())
        .where((b) => b.isNotEmpty && !b.startsWith('WEBVTT'));

    final cues = <SrtCue>[];
    final timePattern = RegExp(
      r'(\d{1,2}:)?\d{2}:\d{2}[.,]\d{3}\s*-->\s*(\d{1,2}:)?\d{2}:\d{2}[.,]\d{3}',
    );

    for (final block in blocks) {
      final lines = block.split('\n').map((l) => l.trim()).toList();
      final timeLineIdx = lines.indexWhere((l) => timePattern.hasMatch(l));
      if (timeLineIdx == -1) continue;

      final parts = lines[timeLineIdx].split('-->');
      if (parts.length != 2) continue;

      final startMs = _parseTimestampMs(parts[0].trim());
      final endMs = _parseTimestampMs(parts[1].trim().split(' ').first);
      final textLines = lines.sublist(timeLineIdx + 1);
      if (textLines.isEmpty) continue;

      cues.add(
        SrtCue(
          startMs: startMs,
          endMs: endMs,
          text: textLines.join(' '),
        ),
      );
    }
    return cues;
  }

  int _parseTimestampMs(String ts) {
    final clean = ts.replaceAll(',', '.');
    final mainAndMs = clean.split('.');
    final ms = mainAndMs.length > 1
        ? int.tryParse(mainAndMs[1].padRight(3, '0').substring(0, 3)) ?? 0
        : 0;
    final hms =
        mainAndMs[0].split(':').map((e) => int.tryParse(e) ?? 0).toList();
    if (hms.length == 3) {
      return ((hms[0] * 3600 + hms[1] * 60 + hms[2]) * 1000) + ms;
    }
    if (hms.length == 2) {
      return ((hms[0] * 60 + hms[1]) * 1000) + ms;
    }
    return ms;
  }
}

final readingRepositoryProvider = Provider<ReadingRepository>((ref) {
  return ReadingRepository();
});

final r2BooksProvider = FutureProvider<List<R2BookSummary>>((ref) async {
  final repo = ref.watch(readingRepositoryProvider);
  return repo.fetchBooks();
});

final r2BookContentProvider =
    FutureProvider.family<R2BookContent, R2BookSummary>((ref, summary) async {
  final repo = ref.watch(readingRepositoryProvider);
  return repo.fetchBookContent(summary);
});
