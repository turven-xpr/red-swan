import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/config/app_config.dart';

const _kTracksCacheKey = 'listening_tracks_cache_v1';
const _kCaptionRawPrefix = 'listening_caption_raw_v1_';

/// A 1-minute listening track discovered from the Cloudflare R2 Worker.
class ListeningTrack {
  const ListeningTrack({
    required this.id,
    required this.title,
    required this.audioUrl,
    this.captionsUrl,
    this.level,
    this.durationSec,
    this.sizeBytes,
  });

  final String id;
  final String title;
  final String audioUrl;
  final String? captionsUrl;
  final String? level;
  final int? durationSec;
  final int? sizeBytes;

  factory ListeningTrack.fromJson(Map<String, dynamic> json) {
    return ListeningTrack(
      id: (json['id'] ?? json['audioKey'] ?? '').toString(),
      title: (json['title'] ?? 'Listening Track').toString(),
      audioUrl: (json['audioUrl'] ?? '').toString(),
      captionsUrl: json['captionsUrl']?.toString(),
      level: json['level']?.toString(),
      durationSec: (json['durationSec'] as num?)?.toInt(),
      sizeBytes: (json['size'] as num?)?.toInt(),
    );
  }
}

/// A single timestamped caption segment with German text and translations.
class ListeningCaption {
  const ListeningCaption({
    required this.startMs,
    required this.endMs,
    required this.de,
    this.speaker = '',
    this.translations = const {},
  });

  final int startMs;
  final int endMs;
  final String speaker;
  final String de;
  final Map<String, String> translations;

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

  factory ListeningCaption.fromJson(Map<String, dynamic> json) {
    final rawTranslations = <String, String>{};
    if (json['translations'] is Map) {
      for (final entry in (json['translations'] as Map).entries) {
        final v = entry.value?.toString() ?? '';
        if (v.isNotEmpty) {
          rawTranslations[entry.key.toString()] = v;
        }
      }
    }
    // Also support flat keys (`en`, `ar`, `fr`, `es`) for convenience.
    for (final code in const ['en', 'ar', 'fr', 'es']) {
      final flat = json[code]?.toString();
      if (flat != null && flat.isNotEmpty && !rawTranslations.containsKey(code)) {
        rawTranslations[code] = flat;
      }
    }

    final startMs = (json['startMs'] as num?)?.toInt() ??
        (((json['start'] as num?)?.toDouble() ?? 0) * 1000).round();
    final endMs = (json['endMs'] as num?)?.toInt() ??
        (((json['end'] as num?)?.toDouble() ?? 0) * 1000).round();

    return ListeningCaption(
      startMs: startMs,
      endMs: endMs,
      speaker: (json['speaker'] ?? '').toString(),
      de: (json['de'] ?? json['text'] ?? '').toString(),
      translations: rawTranslations,
    );
  }
}

/// Metadata + parsed captions loaded from a track's caption file.
class ListeningCaptionsPayload {
  const ListeningCaptionsPayload({
    required this.captions,
    this.title,
    this.level,
    this.durationSec,
  });

  final List<ListeningCaption> captions;
  final String? title;
  final String? level;
  final int? durationSec;
}

/// Fetches the track catalog and caption files from the Cloudflare R2 Worker.
class ListeningRepository {
  ListeningRepository({
    Dio? dio,
    String baseUrl = kListeningApiUrl,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 15),
              ),
            ),
        _baseUrl = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');

  final Dio _dio;
  final String _baseUrl;

  bool get isConfigured => _baseUrl.isNotEmpty;

  Future<List<ListeningTrack>> fetchTracks() async {
    if (_baseUrl.isEmpty) return const [];

    try {
      final response = await _dio.get<dynamic>('$_baseUrl/tracks');
      final data = _decodeBody(response.data);

      final rawList = data is Map ? data['tracks'] : data;
      if (rawList is! List) return const [];

      final tracks = rawList
          .whereType<Map>()
          .map((e) => ListeningTrack.fromJson(Map<String, dynamic>.from(e)))
          .where((t) =>
              t.audioUrl.isNotEmpty &&
              !t.id.toLowerCase().startsWith('books/'))
          .toList();

      if (tracks.isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_kTracksCacheKey, jsonEncode(rawList));
      }
      return tracks;
    } catch (_) {
      final cached = await _readCachedTracks();
      if (cached.isNotEmpty) return cached;
      rethrow;
    }
  }

  Future<List<ListeningTrack>> _readCachedTracks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kTracksCacheKey);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => ListeningTrack.fromJson(Map<String, dynamic>.from(e)))
          .where((t) =>
              t.audioUrl.isNotEmpty &&
              !t.id.toLowerCase().startsWith('books/'))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  String _captionCacheKey(String captionsUrl) {
    final hash = sha1.convert(utf8.encode(captionsUrl)).toString();
    return '$_kCaptionRawPrefix$hash';
  }

  Future<ListeningCaptionsPayload> fetchCaptions(String captionsUrl) async {
    final cacheKey = _captionCacheKey(captionsUrl);
    try {
      final response = await _dio.get<dynamic>(
        captionsUrl,
        options: Options(responseType: ResponseType.plain),
      );
      final rawText = response.data?.toString() ?? '';
      if (rawText.trim().isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(cacheKey, rawText);
      }
      return parseCaptionsRaw(rawText);
    } catch (_) {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(cacheKey);
      if (cached != null && cached.trim().isNotEmpty) {
        return parseCaptionsRaw(cached);
      }
      rethrow;
    }
  }

  /// Parses raw JSON, VTT/SRT, or plain-text captions (used for both network
  /// responses and offline-cached caption files).
  ListeningCaptionsPayload parseCaptionsRaw(String rawText) {
    if (rawText.trim().isEmpty) {
      return const ListeningCaptionsPayload(captions: []);
    }

    final trimmed = rawText.trimLeft();
    if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
      return _parseJsonCaptions(trimmed);
    }
    final srtOrVtt = _parseSrtOrVtt(rawText);
    if (srtOrVtt.isNotEmpty) {
      return ListeningCaptionsPayload(captions: srtOrVtt);
    }
    return _parsePlainTextFallback(rawText);
  }

  dynamic _decodeBody(dynamic body) {
    if (body is String) {
      return jsonDecode(body);
    }
    return body;
  }

  String? _extractTopicTitle(List<ListeningCaption> captions) {
    if (captions.isEmpty) return null;
    final raw = captions.first.de.trim();
    if (raw.isEmpty || raw.length > 60) return null;
    return raw.replaceAll(RegExp(r'\.+$'), '').trim();
  }

  ListeningCaptionsPayload _parseJsonCaptions(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is List) {
      final captions = decoded
          .whereType<Map>()
          .map((e) => ListeningCaption.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      return ListeningCaptionsPayload(
        captions: captions,
        title: _extractTopicTitle(captions),
      );
    }
    if (decoded is Map) {
      final list = decoded['captions'] ?? decoded['segments'] ?? const [];
      final captions = list is List
          ? list
              .whereType<Map>()
              .map((e) =>
                  ListeningCaption.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : <ListeningCaption>[];
      final rawTitle =
          (decoded['title'] ?? decoded['topic'] ?? decoded['name'])?.toString().trim();
      final resolvedTitle = (rawTitle != null && rawTitle.isNotEmpty)
          ? rawTitle
          : _extractTopicTitle(captions);
      return ListeningCaptionsPayload(
        captions: captions,
        title: resolvedTitle,
        level: decoded['level']?.toString(),
        durationSec: (decoded['durationSec'] as num?)?.toInt(),
      );
    }
    return const ListeningCaptionsPayload(captions: []);
  }

  /// Minimal SRT / WebVTT fallback parser when a plain `.vtt` or `.srt` file
  /// is uploaded alongside an MP3.
  List<ListeningCaption> _parseSrtOrVtt(String raw) {
    final blocks = raw
        .replaceAll('\r\n', '\n')
        .split(RegExp(r'\n\s*\n'))
        .map((b) => b.trim())
        .where((b) => b.isNotEmpty && !b.startsWith('WEBVTT'));

    final result = <ListeningCaption>[];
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

      result.add(
        ListeningCaption(
          startMs: startMs,
          endMs: endMs,
          de: textLines.join(' '),
        ),
      );
    }
    return result;
  }

  int _parseTimestampMs(String ts) {
    final clean = ts.replaceAll(',', '.');
    final mainAndMs = clean.split('.');
    final ms = mainAndMs.length > 1
        ? int.tryParse(mainAndMs[1].padRight(3, '0').substring(0, 3)) ?? 0
        : 0;
    final hms = mainAndMs[0].split(':').map((e) => int.tryParse(e) ?? 0).toList();
    if (hms.length == 3) {
      return ((hms[0] * 3600 + hms[1] * 60 + hms[2]) * 1000) + ms;
    }
    if (hms.length == 2) {
      return ((hms[0] * 60 + hms[1]) * 1000) + ms;
    }
    return ms;
  }

  /// Fallback when a plain-text transcript is uploaded instead of JSON/VTT/SRT:
  /// distributes timestamps proportionally by character length across 60s.
  ListeningCaptionsPayload _parsePlainTextFallback(String raw) {
    final lines = raw
        .replaceAll('\r\n', '\n')
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (lines.isEmpty) {
      return const ListeningCaptionsPayload(captions: []);
    }

    const totalMs = 60000;
    final weights = lines.map((l) => l.length + 6).toList();
    final totalWeight = weights.fold<int>(0, (sum, w) => sum + w);

    final captions = <ListeningCaption>[];
    var cursorMs = 0;
    for (var i = 0; i < lines.length; i++) {
      final sliceMs = i == lines.length - 1
          ? (totalMs - cursorMs).clamp(500, totalMs)
          : ((weights[i] / totalWeight) * totalMs).round();
      captions.add(
        ListeningCaption(
          startMs: cursorMs,
          endMs: cursorMs + sliceMs,
          de: lines[i],
        ),
      );
      cursorMs += sliceMs;
    }
    return ListeningCaptionsPayload(
      captions: captions,
      title: lines.first.length <= 40 ? lines.first : null,
      durationSec: 60,
    );
  }
}

final listeningRepositoryProvider = Provider<ListeningRepository>((ref) {
  return ListeningRepository();
});

final listeningTracksProvider = FutureProvider<List<ListeningTrack>>((ref) async {
  final repo = ref.watch(listeningRepositoryProvider);
  return repo.fetchTracks();
});

/// Tracks whether the Listening audio player view is currently open so the
/// global [AppShell] header can hide to give captions more vertical space.
class ListeningPlayerOpenNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setOpen(bool value) => state = value;
}

final listeningPlayerOpenProvider =
    NotifierProvider<ListeningPlayerOpenNotifier, bool>(
  ListeningPlayerOpenNotifier.new,
);

/// Cached caption payload (including JSON topic `title`) for a single track URL.
final listeningTrackTitleProvider =
    FutureProvider.family<String?, String>((ref, captionsUrl) async {
  if (captionsUrl.trim().isEmpty) return null;
  final repo = ref.watch(listeningRepositoryProvider);
  try {
    final payload = await repo.fetchCaptions(captionsUrl);
    final t = payload.title?.trim();
    return (t != null && t.isNotEmpty) ? t : null;
  } catch (_) {
    return null;
  }
});
