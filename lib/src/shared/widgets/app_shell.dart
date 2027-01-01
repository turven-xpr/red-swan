import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_flutter/lucide_flutter.dart';

import '../../core/config/app_locale.dart';
import '../../core/providers.dart';
import '../../core/theme/design_system.dart';
import '../../features/listening/data/listening_offline_store.dart';
import '../../features/listening/data/listening_repository.dart';
import '../../features/monetization/ad_widgets.dart';
import '../../features/reading/data/reading_offline_store.dart';
import '../../features/reading/data/reading_repository.dart';
import '../../features/streak/data/streak_provider.dart';
import '../../features/streak/presentation/widgets/daily_streak_celebration.dart';
import '../../features/streak/presentation/widgets/daily_streak_prompt_dialog.dart';

/// Persistent app shell with a clean top header (Brand, Level, Streak, XP)
/// and a unified Lucide-powered bottom navigation bar.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  static const List<_TabSpec> _tabs = [
    _TabSpec(
      route: '/study',
      label: 'Study',
      labelAr: 'دراسة',
      labelEs: 'Estudio',
      icon: LucideIcons.graduationCap,
    ),
    _TabSpec(
      route: '/listening',
      label: 'Listening',
      labelAr: 'استماع',
      labelEs: 'Escucha',
      icon: LucideIcons.headphones,
    ),
    _TabSpec(
      route: '/streak',
      label: 'Streak',
      labelAr: 'السلسلة',
      labelEs: 'Racha',
      icon: LucideIcons.flame,
    ),
    _TabSpec(
      route: '/reading',
      label: 'Reading',
      labelAr: 'قراءة',
      labelEs: 'Lectura',
      icon: LucideIcons.bookOpen,
    ),
    _TabSpec(
      route: '/profile',
      label: 'Profile',
      labelAr: 'حسابي',
      labelEs: 'Perfil',
      icon: LucideIcons.user,
    ),
  ];

  bool _prefetched = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _prefetched) return;
      _prefetched = true;
      _prefetchAppResources();
    });
  }

  /// Automatically fetches and persists Listening tracks/titles, Reading
  /// books/JSON/covers, plus 50% of R2 audio, books, and lesson voices so they
  /// remain available offline on the device.
  Future<void> _prefetchAppResources() async {
    // 1. Listening catalog + track titles + first 50% offline audio & captions
    final listeningRepo = ref.read(listeningRepositoryProvider);
    if (listeningRepo.isConfigured) {
      Future<void>(() async {
        try {
          final tracks = await ref.read(listeningTracksProvider.future);
          final captionUrls = tracks
              .map((t) => t.captionsUrl)
              .whereType<String>()
              .where((u) => u.trim().isNotEmpty)
              .toList();
          const batchSize = 6;
          for (var i = 0; i < captionUrls.length; i += batchSize) {
            if (!mounted) return;
            final end = (i + batchSize).clamp(0, captionUrls.length);
            final batch = captionUrls.sublist(i, end);
            await Future.wait(
              batch.map(
                (url) => ref
                    .read(listeningTrackTitleProvider(url).future)
                    .catchError((_) => null),
              ),
            );
          }

          // Persist 50% of Listening tracks to phone storage for offline use.
          final offlineCount = (tracks.length * 0.5).ceil();
          final offlineNotifier = ref.read(listeningOfflineProvider.notifier);
          for (var i = 0; i < offlineCount; i++) {
            if (!mounted) return;
            final track = tracks[i];
            if (!ref
                .read(listeningOfflineProvider)
                .downloadedIds
                .contains(track.id)) {
              await offlineNotifier.downloadTrack(track);
            }
          }
        } catch (_) {
          // Non-fatal: the Listening tab handles retries if offline.
        }
      });
    }

    // 2. Reading books catalog + JSON + covers + first 50% offline books & audio
    final readingRepo = ref.read(readingRepositoryProvider);
    if (readingRepo.isConfigured) {
      Future<void>(() async {
        try {
          final books = await ref.read(r2BooksProvider.future);
          for (final book in books) {
            if (!mounted) return;
            // Warm book content JSON + SRT
            ref
                .read(r2BookContentProvider(book).future)
                .catchError((_) => R2BookContent(
                      summary: book,
                      pages: const {},
                      pageNumbers: const [],
                    ));
            // Warm cover image into Flutter's ImageCache
            final cover = book.coverUrl;
            if (cover != null && cover.trim().isNotEmpty && mounted) {
              precacheImage(NetworkImage(cover), context).catchError((_) {});
            }
          }

          // Persist 50% of Reading books (JSON, SRT, MP3) for offline use.
          final offlineCount = (books.length * 0.5).ceil();
          final offlineNotifier = ref.read(readingOfflineProvider.notifier);
          for (var i = 0; i < offlineCount; i++) {
            if (!mounted) return;
            final book = books[i];
            if (!ref
                .read(readingOfflineProvider)
                .downloadedIds
                .contains(book.id)) {
              await offlineNotifier.downloadBook(book);
            }
          }
        } catch (_) {
          // Non-fatal: the Reading tab handles retries if offline.
        }
      });
    }

    // 3. Study lesson voices: pre-cache 50% of R2 MP3 clips on device storage.
    Future<void>(() async {
      try {
        await ref.read(audioPlaybackServiceProvider).prewarmCdnAudio(ratio: 0.5);
      } catch (_) {
        // Non-fatal: device TTS fallback remains available offline.
      }
    });
  }

  int get _currentIndex {
    final loc = GoRouter.of(context)
        .routerDelegate
        .currentConfiguration
        .uri
        .toString();
    final i = _tabs.indexWhere((t) => loc.startsWith(t.route));
    return i == -1 ? 0 : i;
  }

  @override
  Widget build(BuildContext context) {
    final loc = GoRouter.of(context)
        .routerDelegate
        .currentConfiguration
        .uri
        .toString();
    final index = _currentIndex;
    final locale = ref.watch(appLocaleProvider);

    ref.listen<StreakState>(streakProvider, (prev, next) {
      final wasPending = prev?.pendingDailyCelebration ?? false;
      if (!wasPending && next.pendingDailyCelebration) {
        final wasThawed = next.pendingWasThawed;
        ref.read(streakProvider.notifier).dismissDailyCelebration();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          showDailyStreakCelebration(
            context,
            streak: next,
            wasThawed: wasThawed,
          );
        });
        return;
      }

      final wasPrompting = prev?.shouldShowDailyPrompt ?? false;
      if (!wasPrompting && next.shouldShowDailyPrompt) {
        ref.read(streakProvider.notifier).markDailyPromptShown();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          showDailyStreakPromptDialog(context, streak: next);
        });
      }
    });

    return BackButtonListener(
      onBackButtonPressed: () async {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
          return true;
        }
        if (loc != '/study') {
          context.go('/study');
          return true;
        }
        return false;
      },
      child: Scaffold(
        backgroundColor: DS.background(context),
        body: widget.child,
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AdsStrip(),
            Container(
              decoration: BoxDecoration(
                color: DS.surface(context),
                border: Border(
                  top: BorderSide(
                    color: DS.border(context),
                    width: 1,
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  height: 64,
                  child: Row(
                    children: [
                      for (var i = 0; i < _tabs.length; i++)
                        Expanded(
                          child: _NavItem(
                            icon: _tabs[i].icon,
                            label: _tabs[i].localizedLabel(locale.languageCode),
                            selected: i == index,
                            onTap: () {
                              if (i != index) {
                                context.go(_tabs[i].route);
                              }
                            },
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

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? DS.primary : DS.textSecondary(context);

    return InkWell(
      onTap: onTap,
      splashColor: DS.primary.withValues(alpha: 0.08),
      highlightColor: Colors.transparent,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: DS.s12, vertical: DS.s4),
            decoration: BoxDecoration(
              color: selected
                  ? DS.primary.withValues(alpha: 0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(DS.rXl),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(height: DS.s4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DS.label(context, color: color).copyWith(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _TabSpec {
  const _TabSpec({
    required this.route,
    required this.label,
    required this.labelAr,
    required this.labelEs,
    required this.icon,
  });
  final String route;
  final String label;
  final String labelAr;
  final String labelEs;
  final IconData icon;

  String localizedLabel(String languageCode) {
    if (languageCode == 'ar') return labelAr;
    if (languageCode == 'es') return labelEs;
    return label;
  }
}
