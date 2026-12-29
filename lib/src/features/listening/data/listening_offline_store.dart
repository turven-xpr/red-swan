import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'listening_offline_stub.dart'
    if (dart.library.io) 'listening_offline_io.dart' as io;
import 'listening_repository.dart';

const _kListenedKey = 'listening_listened_ids_v1';
const _kDownloadedKey = 'listening_downloaded_ids_v1';
const _kAudioPathsKey = 'listening_audio_paths_v1';
const _kCaptionPathsKey = 'listening_caption_paths_v1';
const _kCaptionCachePrefix = 'listening_caption_raw_v1_';

class ListeningOfflineState {
  const ListeningOfflineState({
    this.listenedIds = const {},
    this.downloadedIds = const {},
    this.downloadingIds = const {},
  });

  final Set<String> listenedIds;
  final Set<String> downloadedIds;
  final Set<String> downloadingIds;

  ListeningOfflineState copyWith({
    Set<String>? listenedIds,
    Set<String>? downloadedIds,
    Set<String>? downloadingIds,
  }) {
    return ListeningOfflineState(
      listenedIds: listenedIds ?? this.listenedIds,
      downloadedIds: downloadedIds ?? this.downloadedIds,
      downloadingIds: downloadingIds ?? this.downloadingIds,
    );
  }
}

class ListeningOfflineNotifier extends Notifier<ListeningOfflineState> {
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 60),
    ),
  );

  Map<String, String> _audioPaths = {};
  Map<String, String> _captionPaths = {};

  @override
  ListeningOfflineState build() {
    _hydrate();
    return const ListeningOfflineState();
  }

  Future<void> _hydrate() async {
    final prefs = await SharedPreferences.getInstance();
    final listened = (prefs.getStringList(_kListenedKey) ?? const []).toSet();
    final downloaded =
        (prefs.getStringList(_kDownloadedKey) ?? const []).toSet();

    try {
      final rawAudio = prefs.getString(_kAudioPathsKey);
      if (rawAudio != null && rawAudio.isNotEmpty) {
        _audioPaths = Map<String, String>.from(jsonDecode(rawAudio) as Map);
      }
      final rawCaps = prefs.getString(_kCaptionPathsKey);
      if (rawCaps != null && rawCaps.isNotEmpty) {
        _captionPaths = Map<String, String>.from(jsonDecode(rawCaps) as Map);
      }
    } catch (_) {
      // Ignore malformed legacy cache.
    }

    state = state.copyWith(
      listenedIds: listened,
      downloadedIds: downloaded,
    );
  }

  String _safeKey(String trackId) {
    return sha1.convert(utf8.encode(trackId)).toString();
  }

  Future<void> markListened(String trackId) async {
    if (trackId.isEmpty || state.listenedIds.contains(trackId)) return;
    final next = {...state.listenedIds, trackId};
    state = state.copyWith(listenedIds: next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kListenedKey, next.toList());
  }

  Future<String?> getLocalAudioPath(String trackId) async {
    if (kIsWeb) return null;
    final path = _audioPaths[trackId];
    if (path == null || path.isEmpty) return null;
    return io.existingFilePath(path);
  }

  Future<String?> getLocalCaptionsRaw(String trackId) async {
    final path = _captionPaths[trackId];
    if (!kIsWeb && path != null && path.isNotEmpty) {
      final content = await io.readTextFile(path);
      if (content != null && content.isNotEmpty) return content;
    }
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('$_kCaptionCachePrefix${_safeKey(trackId)}');
  }

  Future<void> downloadTrack(ListeningTrack track) async {
    final id = track.id;
    if (id.isEmpty ||
        state.downloadingIds.contains(id) ||
        state.downloadedIds.contains(id)) {
      return;
    }

    state = state.copyWith(
      downloadingIds: {...state.downloadingIds, id},
    );

    try {
      final safe = _safeKey(id);
      final prefs = await SharedPreferences.getInstance();

      // 1. Download MP3 bytes (saved to app docs dir on mobile/desktop;
      //    warmed in HTTP cache on web).
      final audioResp = await _dio.get<List<int>>(
        track.audioUrl,
        options: Options(responseType: ResponseType.bytes),
      );
      final audioBytes = audioResp.data;
      if (audioBytes != null && audioBytes.isNotEmpty && !kIsWeb) {
        final savedPath = await io.saveAudioFile(safe, audioBytes);
        if (savedPath != null) {
          _audioPaths[id] = savedPath;
          await prefs.setString(_kAudioPathsKey, jsonEncode(_audioPaths));
        }
      }

      // 2. Download caption JSON if available.
      final captionsUrl = track.captionsUrl;
      if (captionsUrl != null && captionsUrl.isNotEmpty) {
        final capResp = await _dio.get<dynamic>(
          captionsUrl,
          options: Options(responseType: ResponseType.plain),
        );
        final rawText = capResp.data?.toString() ?? '';
        if (rawText.trim().isNotEmpty) {
          if (!kIsWeb) {
            final savedCap = await io.saveTextFile(safe, rawText);
            if (savedCap != null) {
              _captionPaths[id] = savedCap;
              await prefs.setString(
                _kCaptionPathsKey,
                jsonEncode(_captionPaths),
              );
            }
          } else {
            await prefs.setString('$_kCaptionCachePrefix$safe', rawText);
          }
        }
      }

      final nextDownloaded = {...state.downloadedIds, id};
      final nextDownloading = {...state.downloadingIds}..remove(id);
      await prefs.setStringList(_kDownloadedKey, nextDownloaded.toList());
      state = state.copyWith(
        downloadedIds: nextDownloaded,
        downloadingIds: nextDownloading,
      );
    } catch (e) {
      debugPrint('Failed to download track $id: $e');
      final nextDownloading = {...state.downloadingIds}..remove(id);
      state = state.copyWith(downloadingIds: nextDownloading);
    }
  }
}

final listeningOfflineProvider =
    NotifierProvider<ListeningOfflineNotifier, ListeningOfflineState>(
  ListeningOfflineNotifier.new,
);
