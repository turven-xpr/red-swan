import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_locale.dart';
import '../../../core/i18n/strings.dart';
import '../../../core/i18n/translations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../data/listening_repository.dart';
import 'widgets/listening_level_stepper.dart';

/// Built-in fallback sentence item when `kListeningApiUrl` is not configured.
class ListeningSentence {
  const ListeningSentence({
    required this.speaker,
    required this.de,
    required this.ar,
    required this.es,
    required this.en,
    this.fr = '',
    this.topic = 'Alltag',
  });

  final String speaker;
  final String de;
  final String ar;
  final String es;
  final String en;
  final String fr;
  final String topic;

  String localized(String languageCode) {
    if (languageCode == 'ar') return ar;
    if (languageCode == 'es') return es;
    if (languageCode == 'fr' && fr.isNotEmpty) return fr;
    return en;
  }
}

class ListeningSessionsScreen extends ConsumerStatefulWidget {
  const ListeningSessionsScreen({super.key});

  @override
  ConsumerState<ListeningSessionsScreen> createState() =>
      _ListeningSessionsScreenState();
}

class _ListeningSessionsScreenState
    extends ConsumerState<ListeningSessionsScreen> {
  final AudioPlayer _mp3Player = AudioPlayer();
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration>? _durSub;
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<void>? _completeSub;

  // Fallback TTS playlist state (used when no R2 Worker URL is configured).
  int _targetMinutes = 15;
  int _currentTrackIndex = 0;
  bool _isPlaying = false;
  bool _showTranslation = true;
  double _playbackSpeed = 1.0;
  Timer? _playbackTimer;
  int _elapsedSeconds = 0;

  // R2 1-minute MP3 + synced captions state.
  static const List<({String id, String badge, String labelKey, String r2Hint, IconData icon})>
      _levelTabs = [
    (
      id: 'basics',
      badge: '0',
      labelKey: Str.listeningLevelBasics,
      r2Hint: 'German Basics/',
      icon: Icons.auto_awesome_rounded,
    ),
    (
      id: 'a1',
      badge: 'A1',
      labelKey: Str.listeningLevelA1,
      r2Hint: 'A1 level/',
      icon: Icons.headphones_rounded,
    ),
    (
      id: 'a2',
      badge: 'A2',
      labelKey: Str.listeningLevelA2,
      r2Hint: 'A2 level/',
      icon: Icons.record_voice_over_rounded,
    ),
    (
      id: 'b1',
      badge: 'B1',
      labelKey: Str.listeningLevelB1,
      r2Hint: 'B1 level/',
      icon: Icons.forum_rounded,
    ),
    (
      id: 'b2',
      badge: 'B2',
      labelKey: Str.listeningLevelB2,
      r2Hint: 'B2 level/',
      icon: Icons.workspace_premium_rounded,
    ),
  ];

  int _selectedLevelTab = 1; // Default to A1 Listening (current audios)
  ListeningTrack? _selectedR2Track;
  List<ListeningCaption> _r2Captions = const [];
  List<GlobalKey> _captionKeys = const [];
  int _lastAutoScrolledIdx = -1;
  String? _r2TitleOverride;
  bool _loadingCaptions = false;
  String? _r2Error;
  Duration _position = Duration.zero;
  Duration _duration = const Duration(minutes: 1);
  bool _mp3Loaded = false;

  final List<ListeningSentence> _playlist = const [
    ListeningSentence(
      speaker: 'Anna',
      de: 'Guten Morgen! Hast du heute gut geschlafen?',
      ar: 'صباح الخير! هل نمت جيداً اليوم؟',
      es: '¡Buenos días! ¿Dormiste bien hoy?',
      en: 'Good morning! Did you sleep well today?',
      fr: 'Bonjour ! As-tu bien dormi aujourd\'hui ?',
      topic: 'Begrüßung',
    ),
    ListeningSentence(
      speaker: 'Ben',
      de: 'Ja, danke! Ich habe wunderbar geschlafen. Und du?',
      ar: 'نعم شكراً لك! لقد نمت بشكل رائع. وأنت؟',
      es: '¡Sí, gracias! Dormí de maravilla. ¿Y tú?',
      en: 'Yes, thank you! I slept wonderfully. And you?',
      fr: 'Oui, merci ! J\'ai merveilleusement bien dormi. Et toi ?',
      topic: 'Begrüßung',
    ),
    ListeningSentence(
      speaker: 'Anna',
      de: 'Ich auch. Möchtest du eine Tasse frischen Kaffee oder lieber Tee?',
      ar: 'أنا أيضاً. هل ترغب في فنجان قهوة طازجة أم تفضل الشاي؟',
      es: 'Yo también. ¿Te gustaría una taza de café recién hecho o prefieres té?',
      en: 'Me too. Would you like a cup of fresh coffee or rather tea?',
      fr: 'Moi aussi. Veux-tu une tasse de café frais ou plutôt du thé ?',
      topic: 'Frühstück',
    ),
    ListeningSentence(
      speaker: 'Ben',
      de: 'Kaffee mit etwas Milch wäre perfekt, danke dir!',
      ar: 'قهوة مع قليل من الحليب ستكون مثالية، شكراً جزيلاً!',
      es: 'Un café con un poco de leche sería perfecto, ¡muchas gracias!',
      en: 'Coffee with some milk would be perfect, thank you!',
      fr: 'Un café avec un peu de lait serait parfait, merci !',
      topic: 'Frühstück',
    ),
    ListeningSentence(
      speaker: 'Anna',
      de: 'Bitte sehr! Was hast du heute Nachmittag vor?',
      ar: 'تفضل على الرحب! ما هي خططك بعد ظهر اليوم؟',
      es: '¡De nada! ¿Qué planes tienes para esta tarde?',
      en: 'Here you go! What are your plans for this afternoon?',
      fr: 'Je t\'en prie ! Qu\'as-tu prévu cet après-midi ?',
      topic: 'Pläne',
    ),
    ListeningSentence(
      speaker: 'Ben',
      de: 'Ich muss zuerst zum Supermarkt gehen und Gemüse und Brot kaufen.',
      ar: 'عليّ أولاً الذهاب إلى السوبرماركت وشراء الخضار والخبز.',
      es: 'Primero tengo que ir al supermercado y comprar verduras y pan.',
      en: 'First I need to go to the supermarket and buy vegetables and bread.',
      fr: 'Je dois d\'abord aller au supermarché acheter des légumes et du pain.',
      topic: 'Einkaufen',
    ),
    ListeningSentence(
      speaker: 'Anna',
      de: 'Vergiss bitte nicht, auch Butter und Mineralwasser mitzubringen.',
      ar: 'من فضلك لا تنسَ أن تجلب معك الزبدة والمياه المعدنية أيضاً.',
      es: 'Por favor, no olvides traer también mantequilla y agua mineral.',
      en: 'Please don\'t forget to also bring butter and mineral water.',
      fr: 'N\'oublie pas non plus d\'apporter du beurre et du eau minérale.',
      topic: 'Einkaufen',
    ),
    ListeningSentence(
      speaker: 'Ben',
      de: 'Alles klar, ich schreibe es direkt auf meine Einkaufsliste.',
      ar: 'حسناً تماماً، سأكتب ذلك فوراً في قائمة مشترياتي.',
      es: 'Entendido, lo anoto directamente en mi lista de compras.',
      en: 'All right, I will write it directly on my shopping list.',
      fr: 'D\'accord, je l\'écris tout de suite sur ma liste de courses.',
      topic: 'Einkaufen',
    ),
    ListeningSentence(
      speaker: 'Anna',
      de: 'Danach können wir einen gemütlichen Spaziergang im Park machen.',
      ar: 'بعد ذلك يمكننا القيام بنزهة مشي مريحة وممتعة في الحديقة العامة.',
      es: 'Después podemos dar un agradable paseo por el parque.',
      en: 'Afterwards we can take a relaxing walk in the park.',
      fr: 'Ensuite, nous pouvons faire une promenade tranquille dans le parc.',
      topic: 'Freizeit',
    ),
    ListeningSentence(
      speaker: 'Ben',
      de: 'Das ist eine tolle Idee! Das Wetter heute ist sonnig und angenehm mild.',
      ar: 'إنها فكرة رائعة! الطقس اليوم مشمس ومعتدل ولطيف.',
      es: '¡Es una gran idea! El clima hoy está soleado y agradablemente templado.',
      en: 'That is a great idea! The weather today is sunny and pleasantly mild.',
      fr: 'C\'est une excellente idée ! Le temps aujourd\'hui est ensoleillé et doux.',
      topic: 'Wetter',
    ),
    ListeningSentence(
      speaker: 'Anna',
      de: 'Perfekt! Treffen wir uns um 16 Uhr vor der Bibliothek?',
      ar: 'ممتاز! هل نلتقي في الساعة الرابعة عصراً أمام المكتبة؟',
      es: '¡Perfecto! ¿Nos vemos a las 16:00 frente a la biblioteca?',
      en: 'Perfect! Shall we meet at 4 PM in front of the library?',
      fr: 'Parfait ! On se retrouve à 16h devant la bibliothèque ?',
      topic: 'Verabredung',
    ),
    ListeningSentence(
      speaker: 'Ben',
      de: 'Abgemacht! Bis später, Anna.',
      ar: 'اتفقنا! إلى اللقاء لاحقاً يا آنا.',
      es: '¡Trato hecho! Hasta luego, Anna.',
      en: 'Deal! See you later, Anna.',
      fr: 'C\'est convenu ! À tout à l\'heure, Anna.',
      topic: 'Verabredung',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _posSub = _mp3Player.onPositionChanged.listen((pos) {
      if (!mounted) return;
      setState(() => _position = pos);
      _maybeAutoScrollCaption();
    });
    _durSub = _mp3Player.onDurationChanged.listen((dur) {
      if (!mounted || dur.inMilliseconds <= 0) return;
      setState(() => _duration = dur);
    });
    _stateSub = _mp3Player.onPlayerStateChanged.listen((state) {
      if (!mounted) return;
      setState(() => _isPlaying = state == PlayerState.playing);
    });
    _completeSub = _mp3Player.onPlayerComplete.listen((_) {
      if (!mounted) return;
      setState(() {
        _isPlaying = false;
        _position = Duration.zero;
        _lastAutoScrolledIdx = -1;
      });
    });
  }

  @override
  void dispose() {
    _playbackTimer?.cancel();
    _posSub?.cancel();
    _durSub?.cancel();
    _stateSub?.cancel();
    _completeSub?.cancel();
    _mp3Player.dispose();
    super.dispose();
  }

  void _maybeAutoScrollCaption() {
    if (!_isPlaying) return;
    final idx = _activeR2CaptionIndex();
    if (idx < 0 || idx == _lastAutoScrolledIdx || idx >= _captionKeys.length) {
      return;
    }
    _lastAutoScrolledIdx = idx;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || idx >= _captionKeys.length) return;
      final ctx = _captionKeys[idx].currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.45,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  Future<void> _openR2Track(ListeningTrack track) async {
    await _mp3Player.stop();
    setState(() {
      _selectedR2Track = track;
      _r2Captions = const [];
      _captionKeys = const [];
      _lastAutoScrolledIdx = -1;
      _r2TitleOverride = null;
      _r2Error = null;
      _position = Duration.zero;
      _duration = Duration(seconds: track.durationSec ?? 60);
      _mp3Loaded = false;
      _loadingCaptions = track.captionsUrl != null;
    });

    // Start loading captions and playing audio in parallel.
    final playFuture = _toggleR2PlayPause();

    if (track.captionsUrl != null) {
      try {
        final payload = await ref
            .read(listeningRepositoryProvider)
            .fetchCaptions(track.captionsUrl!);
        if (!mounted || _selectedR2Track?.id != track.id) return;
        setState(() {
          _r2Captions = payload.captions;
          _captionKeys =
              List.generate(payload.captions.length, (_) => GlobalKey());
          _r2TitleOverride = payload.title;
          if (payload.durationSec != null && payload.durationSec! > 0) {
            _duration = Duration(seconds: payload.durationSec!);
          }
          _loadingCaptions = false;
        });
      } catch (e) {
        if (!mounted || _selectedR2Track?.id != track.id) return;
        setState(() {
          _loadingCaptions = false;
          _r2Error = 'Could not load captions: $e';
        });
      }
    }

    await playFuture;
  }

  Future<void> _closeR2Track() async {
    await _mp3Player.stop();
    setState(() {
      _selectedR2Track = null;
      _r2Captions = const [];
      _captionKeys = const [];
      _lastAutoScrolledIdx = -1;
      _r2TitleOverride = null;
      _r2Error = null;
      _position = Duration.zero;
      _mp3Loaded = false;
      _isPlaying = false;
    });
  }

  Future<void> _toggleR2PlayPause() async {
    final track = _selectedR2Track;
    if (track == null) return;

    if (_isPlaying) {
      await _mp3Player.pause();
      return;
    }

    try {
      await _mp3Player.setPlaybackRate(_playbackSpeed);
      if (!_mp3Loaded) {
        await _mp3Player.play(UrlSource(track.audioUrl));
        _mp3Loaded = true;
      } else {
        await _mp3Player.resume();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _r2Error = 'Audio playback failed: $e');
    }
  }

  Future<void> _seekToMs(int ms) async {
    final track = _selectedR2Track;
    if (track == null) return;
    final target = Duration(milliseconds: ms.clamp(0, _duration.inMilliseconds));
    _lastAutoScrolledIdx = -1;
    if (!_mp3Loaded) {
      await _mp3Player.setPlaybackRate(_playbackSpeed);
      await _mp3Player.play(UrlSource(track.audioUrl), position: target);
      _mp3Loaded = true;
    } else {
      await _mp3Player.seek(target);
      if (!_isPlaying) {
        await _mp3Player.resume();
      }
    }
  }

  int _activeR2CaptionIndex() {
    if (_r2Captions.isEmpty) return -1;
    final posMs = _position.inMilliseconds;
    for (var i = 0; i < _r2Captions.length; i++) {
      final c = _r2Captions[i];
      if (posMs >= c.startMs && posMs < c.endMs) {
        return i;
      }
    }
    return -1;
  }

  // --- Fallback TTS playlist controls ---
  void _togglePlayPause() {
    if (_selectedR2Track != null) {
      _toggleR2PlayPause();
      return;
    }
    if (_isPlaying) {
      _pause();
    } else {
      _playCurrentTrack();
    }
  }

  void _playCurrentTrack() {
    setState(() => _isPlaying = true);
    final current = _playlist[_currentTrackIndex];
    ref.read(audioPlaybackServiceProvider).speak(current.de);

    _playbackTimer?.cancel();
    final delaySeconds =
        ((current.de.length / 14) / _playbackSpeed).clamp(3, 10).toInt();

    _playbackTimer = Timer(Duration(seconds: delaySeconds), () {
      if (!mounted || !_isPlaying) return;
      setState(() {
        _elapsedSeconds += delaySeconds;
        if (_currentTrackIndex < _playlist.length - 1) {
          _currentTrackIndex++;
          _playCurrentTrack();
        } else {
          if (_elapsedSeconds < _targetMinutes * 60) {
            _currentTrackIndex = 0;
            _playCurrentTrack();
          } else {
            _isPlaying = false;
          }
        }
      });
    });
  }

  void _pause() {
    _playbackTimer?.cancel();
    ref.read(audioPlaybackServiceProvider).stop();
    setState(() => _isPlaying = false);
  }

  void _skipNext(List<ListeningTrack> r2Tracks) {
    if (_selectedR2Track != null && r2Tracks.isNotEmpty) {
      final idx = r2Tracks.indexWhere((t) => t.id == _selectedR2Track!.id);
      if (idx >= 0 && idx < r2Tracks.length - 1) {
        _openR2Track(r2Tracks[idx + 1]);
      }
      return;
    }
    if (_currentTrackIndex < _playlist.length - 1) {
      setState(() => _currentTrackIndex++);
      if (_isPlaying) _playCurrentTrack();
    }
  }

  void _skipPrevious(List<ListeningTrack> r2Tracks) {
    if (_selectedR2Track != null && r2Tracks.isNotEmpty) {
      final idx = r2Tracks.indexWhere((t) => t.id == _selectedR2Track!.id);
      if (idx > 0) {
        _openR2Track(r2Tracks[idx - 1]);
      }
      return;
    }
    if (_currentTrackIndex > 0) {
      setState(() => _currentTrackIndex--);
      if (_isPlaying) _playCurrentTrack();
    }
  }

  void _jumpToTrack(int index) {
    setState(() => _currentTrackIndex = index);
    if (_isPlaying) {
      _playCurrentTrack();
    } else {
      ref.read(audioPlaybackServiceProvider).speak(_playlist[index].de);
    }
  }

  String _formatTime(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  String _extractFolderLabel(ListeningTrack track) {
    if (track.level != null && track.level!.isNotEmpty) return track.level!;
    if (track.id.contains('/')) {
      return track.id.split('/').first;
    }
    return 'A1 level';
  }

  int _levelTabIndexForTrack(ListeningTrack track) {
    final hint = '${track.level ?? ''} ${track.id}'.toLowerCase();
    if (hint.contains('basic') || hint.contains('a0')) return 0;
    if (hint.contains('a2')) return 2;
    if (hint.contains('b1')) return 3;
    if (hint.contains('b2')) return 4;
    return 1; // Default to A1 Listening
  }

  String _formatSize(int? bytes) {
    if (bytes == null || bytes <= 0) return '';
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(0)} KB';
    return '${(kb / 1024).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = ref.watch(appLocaleProvider);
    final isArabic = locale.languageCode == 'ar';
    final repo = ref.watch(listeningRepositoryProvider);
    final tracksAsync =
        repo.isConfigured ? ref.watch(listeningTracksProvider) : null;
    final r2Tracks = tracksAsync?.value ?? const <ListeningTrack>[];

    final inPlayerMode = _selectedR2Track != null;
    final showLibrary = repo.isConfigured && !inPlayerMode;

    return Scaffold(
      backgroundColor: isDark ? AppColors.surfaceDark : const Color(0xFFF8F9FD),
      body: SafeArea(
        child: Column(
          children: [
            // Screen Header Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 14, 6),
              child: Row(
                children: [
                  if (inPlayerMode)
                    IconButton(
                      tooltip: 'Back to Audio Library',
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: _closeR2Track,
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          inPlayerMode
                              ? (_r2TitleOverride ?? _selectedR2Track!.title)
                              : t(context, Str.listeningSessions),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : AppColors.secondary,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          inPlayerMode
                              ? _extractFolderLabel(_selectedR2Track!)
                              : t(context, Str.listeningSubtitle),
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.white60 : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (showLibrary)
                    IconButton(
                      tooltip: 'Refresh R2 library',
                      icon: const Icon(Icons.refresh_rounded),
                      onPressed: () => ref.invalidate(listeningTracksProvider),
                    ),
                  if (!showLibrary)
                    IconButton(
                      tooltip: t(context, Str.toggleTranslations),
                      icon: Icon(
                        _showTranslation
                            ? Icons.subtitles_rounded
                            : Icons.subtitles_off_rounded,
                        color:
                            _showTranslation ? AppColors.primary : Colors.grey,
                      ),
                      onPressed: () =>
                          setState(() => _showTranslation = !_showTranslation),
                    ),
                ],
              ),
            ),

            if (_r2Error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                child: Text(
                  _r2Error!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),

            // Main Body: R2 Audio Library OR R2 Player Captions OR Fallback TTS
            if (showLibrary)
              Expanded(child: _buildR2LibraryView(tracksAsync!, isDark, isArabic))
            else if (inPlayerMode) ...[
              Expanded(
                child: _buildR2CaptionsList(
                  isDark,
                  locale.languageCode,
                  _activeR2CaptionIndex(),
                ),
              ),
              _buildBottomPlayerBar(
                context,
                isDark: isDark,
                isArabic: isArabic,
                useR2: true,
                r2Tracks: r2Tracks,
                activeCaptionText: _getActiveR2Text(),
              ),
            ] else ...[
              _buildFallbackDurationSelector(isDark),
              Expanded(child: _buildFallbackList(isDark, locale.languageCode)),
              _buildBottomPlayerBar(
                context,
                isDark: isDark,
                isArabic: isArabic,
                useR2: false,
                r2Tracks: r2Tracks,
                activeCaptionText: _playlist[_currentTrackIndex].de,
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getActiveR2Text() {
    final idx = _activeR2CaptionIndex();
    if (idx >= 0 && idx < _r2Captions.length) {
      return _r2Captions[idx].de;
    }
    return _r2TitleOverride ?? _selectedR2Track?.title ?? '';
  }

  Widget _buildR2LibraryView(
    AsyncValue<List<ListeningTrack>> tracksAsync,
    bool isDark,
    bool isArabic,
  ) {
    final currentTab = _levelTabs[_selectedLevelTab];
    final currentTabLabel = t(context, currentTab.labelKey);
    final allTracks = tracksAsync.value ?? const <ListeningTrack>[];

    final steps = List.generate(_levelTabs.length, (i) {
      final tab = _levelTabs[i];
      final count =
          allTracks.where((track) => _levelTabIndexForTrack(track) == i).length;
      return ListeningLevelStep(
        id: tab.id,
        shortBadge: tab.badge,
        title: t(context, tab.labelKey),
        subtitle: t(context, Str.listeningTrackCount, args: ['$count']),
        icon: tab.icon,
      );
    });

    return Column(
      children: [
        ListeningLevelStepper(
          steps: steps,
          selectedIndex: _selectedLevelTab,
          onChanged: (idx) => setState(() => _selectedLevelTab = idx),
          stepCounterLabelBuilder: (current, total) => t(
            context,
            Str.listeningLevelStepLabel,
            args: ['$current', '$total'],
          ),
          hintText: t(context, Str.listeningLevelSwipeHint),
          primaryColor: AppColors.primary,
          goldColor: const Color(0xFFF0B90B),
        ),
        Expanded(
          child: tracksAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off_rounded,
                        size: 40, color: Colors.orange),
                    const SizedBox(height: 12),
                    Text(
                      'Could not load audio library ($err)',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () => ref.invalidate(listeningTracksProvider),
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(t(context, Str.retryButton)),
                    ),
                  ],
                ),
              ),
            ),
            data: (tracksData) {
              final tracks = tracksData
                  .where((t) => _levelTabIndexForTrack(t) == _selectedLevelTab)
                  .toList();

              if (tracks.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.headphones_rounded,
                          size: 42,
                          color: isDark ? Colors.white24 : Colors.black26,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          t(context, Str.listeningLevelNoTracks,
                              args: [currentTabLabel]),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${currentTab.r2Hint} (R2)',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isDark ? Colors.white54 : Colors.black45,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async => ref.invalidate(listeningTracksProvider),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                  itemCount: tracks.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final track = tracks[index];
                    final folder = _extractFolderLabel(track);
                    final sizeText = _formatSize(track.sizeBytes);
                    final hasCaptions = track.captionsUrl != null;

                    return InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => _openR2Track(track),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color:
                              isDark ? const Color(0xFF1E1E22) : Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isDark
                                ? Colors.white10
                                : Colors.black.withValues(alpha: 0.06),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color:
                                    AppColors.primary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.play_arrow_rounded,
                                color: AppColors.primary,
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary
                                              .withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          folder,
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      if (hasCaptions)
                                        const Icon(
                                          Icons.subtitles_rounded,
                                          size: 15,
                                          color: Colors.teal,
                                        ),
                                      const Spacer(),
                                      if (sizeText.isNotEmpty)
                                        Text(
                                          sizeText,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    track.title,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: isDark
                                          ? Colors.white
                                          : Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: isDark ? Colors.white38 : Colors.black38,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildR2CaptionsList(
      bool isDark, String languageCode, int activeIdx) {
    if (_loadingCaptions) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_r2Captions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Press Play to listen to ${_selectedR2Track!.title}.\nUpload a matching .json caption file in R2 to see synced German & translated captions.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.white60 : Colors.black54,
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: _r2Captions.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = _r2Captions[index];
        final isCurrent = index == activeIdx;
        final translated = item.localized(languageCode);

        return Container(
          key: index < _captionKeys.length ? _captionKeys[index] : null,
          child: GestureDetector(
            onTap: () => _seekToMs(item.startMs),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isCurrent
                    ? (isDark
                        ? AppColors.primary.withValues(alpha: 0.2)
                        : const Color(0xFFFFF3ED))
                    : (isDark ? const Color(0xFF1E1E22) : Colors.white),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isCurrent
                      ? AppColors.primary
                      : (isDark
                          ? Colors.white10
                          : Colors.black.withValues(alpha: 0.05)),
                  width: isCurrent ? 2 : 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCurrent
                          ? AppColors.primary
                          : (isDark
                              ? Colors.white10
                              : Colors.black.withValues(alpha: 0.05)),
                    ),
                    child: Icon(
                      isCurrent && _isPlaying
                          ? Icons.volume_up_rounded
                          : Icons.play_arrow_rounded,
                      size: 18,
                      color: isCurrent ? Colors.white : Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (item.speaker.isNotEmpty)
                              Text(
                                item.speaker,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isCurrent
                                      ? AppColors.primary
                                      : Colors.grey,
                                ),
                              ),
                            const Spacer(),
                            Text(
                              _formatTime(item.startMs ~/ 1000),
                              style: const TextStyle(
                                  fontSize: 10.5, color: Colors.grey),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              item.de,
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight:
                                    isCurrent ? FontWeight.w800 : FontWeight.w600,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                          ),
                        ),
                        if (_showTranslation && translated.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            translated,
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark ? Colors.white60 : Colors.black54,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomPlayerBar(
    BuildContext context, {
    required bool isDark,
    required bool isArabic,
    required bool useR2,
    required List<ListeningTrack> r2Tracks,
    required String activeCaptionText,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E22) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (useR2)
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              ),
              child: Slider(
                value: _position.inMilliseconds
                    .clamp(0, _duration.inMilliseconds.clamp(1, 1 << 30))
                    .toDouble(),
                max: _duration.inMilliseconds.clamp(1, 1 << 30).toDouble(),
                activeColor: AppColors.primary,
                onChanged: (val) => _seekToMs(val.round()),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    activeCaptionText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                useR2
                    ? '${_formatTime(_position.inSeconds)} / ${_formatTime(_duration.inSeconds)}'
                    : _formatTime(_elapsedSeconds),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () async {
                  setState(() {
                    if (_playbackSpeed == 0.75) {
                      _playbackSpeed = 1.0;
                    } else if (_playbackSpeed == 1.0) {
                      _playbackSpeed = 1.25;
                    } else {
                      _playbackSpeed = 0.75;
                    }
                  });
                  if (_selectedR2Track != null) {
                    await _mp3Player.setPlaybackRate(_playbackSpeed);
                  }
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white10
                        : Colors.black.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${_playbackSpeed}x',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.skip_previous_rounded, size: 28),
                onPressed: () => _skipPrevious(r2Tracks),
              ),
              GestureDetector(
                onTap: _togglePlayPause,
                child: Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    _isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    size: 34,
                    color: Colors.white,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.skip_next_rounded, size: 28),
                onPressed: () => _skipNext(r2Tracks),
              ),
              IconButton(
                icon: const Icon(Icons.quiz_rounded,
                    size: 24, color: Colors.teal),
                tooltip: t(context, Str.comprehensionQuiz),
                onPressed: () => _showQuickQuiz(context, isDark, isArabic),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackDurationSelector(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white10
              : Colors.black.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [15, 30, 60].map((mins) {
            final selected = _targetMinutes == mins;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _targetMinutes = mins),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      t(context, Str.minutesShort, args: [mins.toString()]),
                      style: TextStyle(
                        color: selected
                            ? Colors.white
                            : (isDark ? Colors.white70 : Colors.black87),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildFallbackList(bool isDark, String languageCode) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: _playlist.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = _playlist[index];
        final isCurrent = index == _currentTrackIndex;

        return GestureDetector(
          onTap: () => _jumpToTrack(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isCurrent
                  ? (isDark
                      ? AppColors.primary.withValues(alpha: 0.2)
                      : const Color(0xFFFFF3ED))
                  : (isDark ? const Color(0xFF1E1E22) : Colors.white),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isCurrent
                    ? AppColors.primary
                    : (isDark
                        ? Colors.white10
                        : Colors.black.withValues(alpha: 0.05)),
                width: isCurrent ? 2 : 1,
              ),
              boxShadow: isCurrent
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      )
                    ]
                  : null,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCurrent
                        ? AppColors.primary
                        : (isDark
                            ? Colors.white10
                            : Colors.black.withValues(alpha: 0.05)),
                  ),
                  child: Icon(
                    isCurrent && _isPlaying
                        ? Icons.volume_up_rounded
                        : Icons.play_arrow_rounded,
                    size: 18,
                    color: isCurrent ? Colors.white : Colors.grey,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            item.speaker,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color:
                                  isCurrent ? AppColors.primary : Colors.grey,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white10
                                  : Colors.black.withValues(alpha: 0.04),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              item.topic,
                              style: const TextStyle(
                                  fontSize: 9.5, color: Colors.grey),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            item.de,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight:
                                  isCurrent ? FontWeight.w800 : FontWeight.w600,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      ),
                      if (_showTranslation) ...[
                        const SizedBox(height: 4),
                        Text(
                          item.localized(languageCode),
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isDark ? Colors.white60 : Colors.black54,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showQuickQuiz(BuildContext context, bool isDark, bool isArabic) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                t(context, Str.quickComprehensionCheck),
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(
                isArabic
                    ? 'أين اتفق بن وآنا على اللقاء؟'
                    : 'Where did Ben and Anna agree to meet?',
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 14),
              ...[
                'Vor der Bibliothek (أمام المكتبة)',
                'Im Supermarkt (في السوبرماركت)',
                'Im Café (في المقهى)',
              ].map((opt) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      final isCorrect = opt.startsWith('Vor der');
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isCorrect
                                ? t(context, Str.correctAnswer)
                                : t(context, Str.incorrectTryAgain),
                          ),
                          backgroundColor:
                              isCorrect ? Colors.green : Colors.red,
                        ),
                      );
                    },
                    child: Text(opt),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
