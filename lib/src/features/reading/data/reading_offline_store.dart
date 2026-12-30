import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../listening/data/listening_offline_stub.dart'
    if (dart.library.io) '../../listening/data/listening_offline_io.dart' as io;
import 'reading_repository.dart';

const _kDownloadedBooksKey = 'reading_downloaded_ids_v1';
const _kBookAudioPathsKey = 'reading_audio_paths_v1';
const _kBookJsonPathsKey = 'reading_json_paths_v1';
const _kBookSrtPathsKey = 'reading_srt_paths_v1';
const _kBookJsonCachePrefix = 'reading_json_raw_v1_';
const _kBookSrtCachePrefix = 'reading_srt_raw_v1_';

class ReadingOfflineState {
  const ReadingOfflineState({
    this.downloadedIds = const {},
    this.downloadingIds = const {},
  });

  final Set<String> downloadedIds;
  final Set<String> downloadingIds;

  ReadingOfflineState copyWith({
    Set<String>? downloadedIds,
    Set<String>? downloadingIds,
  }) {
    return ReadingOfflineState(
      downloadedIds: downloadedIds ?? this.downloadedIds,
      downloadingIds: downloadingIds ?? this.downloadingIds,
    );
  }
}

class ReadingOfflineNotifier extends Notifier<ReadingOfflineState> {
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 60),
    ),
  );

  Map<String, String> _audioPaths = {};
  Map<String, String> _jsonPaths = {};
  Map<String, String> _srtPaths = {};

  @override
  ReadingOfflineState build() {
    _hydrate();
    return const ReadingOfflineState();
  }

  Future<void> _hydrate() async {
    final prefs = await SharedPreferences.getInstance();
    final downloaded =
        (prefs.getStringList(_kDownloadedBooksKey) ?? const []).toSet();
    try {
      final rawAudio = prefs.getString(_kBookAudioPathsKey);
      if (rawAudio != null && rawAudio.isNotEmpty) {
        _audioPaths = Map<String, String>.from(jsonDecode(rawAudio) as Map);
      }
      final rawJson = prefs.getString(_kBookJsonPathsKey);
      if (rawJson != null && rawJson.isNotEmpty) {
        _jsonPaths = Map<String, String>.from(jsonDecode(rawJson) as Map);
      }
      final rawSrt = prefs.getString(_kBookSrtPathsKey);
      if (rawSrt != null && rawSrt.isNotEmpty) {
        _srtPaths = Map<String, String>.from(jsonDecode(rawSrt) as Map);
      }
    } catch (_) {
      // Ignore malformed legacy cache.
    }
    state = state.copyWith(downloadedIds: downloaded);
  }

  String _safeKey(String id) => 'book_${sha1.convert(utf8.encode(id))}';

  Future<String?> getLocalAudioPath(String id) async {
    if (kIsWeb) return null;
    final path = _audioPaths[id];
    if (path == null || path.isEmpty) return null;
    return io.existingFilePath(path);
  }

  Future<String?> getCachedJsonRaw(String id) async {
    final path = _jsonPaths[id];
    if (!kIsWeb && path != null && path.isNotEmpty) {
      final content = await io.readTextFile(path);
      if (content != null && content.isNotEmpty) return content;
    }
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('$_kBookJsonCachePrefix${_safeKey(id)}');
  }

  Future<String?> getCachedSrtRaw(String id) async {
    final path = _srtPaths[id];
    if (!kIsWeb && path != null && path.isNotEmpty) {
      final content = await io.readTextFile(path);
      if (content != null && content.isNotEmpty) return content;
    }
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('$_kBookSrtCachePrefix${_safeKey(id)}');
  }

  Future<bool> downloadBook(R2BookSummary book) async {
    final id = book.id;
    if (id.isEmpty ||
        state.downloadingIds.contains(id) ||
        state.downloadedIds.contains(id)) {
      return state.downloadedIds.contains(id);
    }

    state = state.copyWith(
      downloadingIds: {...state.downloadingIds, id},
    );

    try {
      final safe = _safeKey(id);
      final prefs = await SharedPreferences.getInstance();

      // 1. Download book JSON
      final jsonResp = await _dio.get<dynamic>(
        book.jsonUrl,
        options: Options(responseType: ResponseType.plain),
      );
      final rawJson = jsonResp.data?.toString() ?? '';
      if (rawJson.trim().isNotEmpty) {
        if (!kIsWeb) {
          final saved = await io.saveTextFile(safe, rawJson);
          if (saved != null) {
            _jsonPaths[id] = saved;
            await prefs.setString(_kBookJsonPathsKey, jsonEncode(_jsonPaths));
          }
        } else {
          await prefs.setString('$_kBookJsonCachePrefix$safe', rawJson);
        }
      }

      // 2. Download optional SRT captions
      final srtUrl = book.srtUrl;
      if (srtUrl != null && srtUrl.trim().isNotEmpty) {
        try {
          final srtResp = await _dio.get<dynamic>(
            srtUrl,
            options: Options(responseType: ResponseType.plain),
          );
          final rawSrt = srtResp.data?.toString() ?? '';
          if (rawSrt.trim().isNotEmpty) {
            if (!kIsWeb) {
              final saved = await io.saveTextFile('${safe}_srt', rawSrt);
              if (saved != null) {
                _srtPaths[id] = saved;
                await prefs.setString(_kBookSrtPathsKey, jsonEncode(_srtPaths));
              }
            } else {
              await prefs.setString('$_kBookSrtCachePrefix$safe', rawSrt);
            }
          }
        } catch (_) {
          // SRT is optional.
        }
      }

      // 3. Download optional audio MP3
      final audioUrl = book.audioUrl;
      if (audioUrl != null && audioUrl.trim().isNotEmpty) {
        try {
          final audioResp = await _dio.get<List<int>>(
            audioUrl,
            options: Options(responseType: ResponseType.bytes),
          );
          final bytes = audioResp.data;
          if (bytes != null && bytes.isNotEmpty && !kIsWeb) {
            final saved = await io.saveAudioFile(safe, bytes);
            if (saved != null) {
              _audioPaths[id] = saved;
              await prefs.setString(
                _kBookAudioPathsKey,
                jsonEncode(_audioPaths),
              );
            }
          }
        } catch (_) {
          // Audio may be unavailable; JSON/SRT are still cached.
        }
      }

      final nextDownloaded = {...state.downloadedIds, id};
      final nextDownloading = {...state.downloadingIds}..remove(id);
      await prefs.setStringList(_kDownloadedBooksKey, nextDownloaded.toList());
      state = state.copyWith(
        downloadedIds: nextDownloaded,
        downloadingIds: nextDownloading,
      );
      return true;
    } catch (e) {
      debugPrint('Failed to download book $id: $e');
      final nextDownloading = {...state.downloadingIds}..remove(id);
      state = state.copyWith(downloadingIds: nextDownloading);
      return false;
    }
  }
}

final readingOfflineProvider =
    NotifierProvider<ReadingOfflineNotifier, ReadingOfflineState>(
  ReadingOfflineNotifier.new,
);
