import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_flutter/lucide_flutter.dart';

import '../../core/config/app_locale.dart';
import '../../core/config/onboarding_pref.dart';
import '../../core/i18n/strings.dart';
import '../../core/i18n/translations.dart';
import '../../core/theme/design_system.dart';
import '../../features/listening/data/listening_repository.dart';
import '../../features/monetization/ad_widgets.dart';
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
    final isArabic = locale.languageCode == 'ar';
    final onboarding = ref.watch(onboardingPrefsProvider);
    final rawLevel = onboarding.startLevel?.name.toUpperCase() ?? 'INTRO';
    final levelCode = rawLevel == 'A0' ? 'INTRO' : rawLevel;
    final streak = ref.watch(streakProvider);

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

    final isMainTab = _tabs.any((t) => loc == t.route || loc == '${t.route}/');
    final isListeningPlayerOpen = ref.watch(listeningPlayerOpenProvider);
    final showTopHeader =
        isMainTab && !(loc.startsWith('/listening') && isListeningPlayerOpen);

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
        appBar: showTopHeader
            ? PreferredSize(
                preferredSize: const Size.fromHeight(60),
                child: SafeArea(
                  bottom: false,
                  child: Container(
                    height: 60,
                    padding: const EdgeInsets.symmetric(horizontal: DS.s16),
                    decoration: BoxDecoration(
                      color: DS.surface(context).withValues(alpha: 0.94),
                      border: Border(
                        bottom: BorderSide(
                          color: DS.border(context),
                          width: 1,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        // Brand mark + wordmark (PillHeader style)
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: DS.textPrimary(context),
                            borderRadius: BorderRadius.circular(DS.rSm),
                          ),
                          child: Icon(
                            LucideIcons.sparkles,
                            size: 14,
                            color: DS.surface(context),
                          ),
                        ),
                        const SizedBox(width: DS.s8),
                        Text(
                          'Deutschy',
                          style: DS.subheading(context).copyWith(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(width: DS.s8),

                        // Compact level pill badge (matches PillHeader badge)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: DS.primary.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: DS.primary.withValues(alpha: 0.25),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            levelCode,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                              color: DS.primary,
                            ),
                          ),
                        ),

                        const Spacer(),

                        // Split streak counter pill (matches PillHeader star button)
                        Tooltip(
                          message: t(context, Str.streakActiveTooltip),
                          child: Material(
                            color: DS.surface(context),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(DS.rSm + 2),
                              side: BorderSide(
                                color: DS.border(context),
                                width: 1,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => context.go('/streak'),
                              child: SizedBox(
                                height: 32,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.local_fire_department_rounded,
                                            size: 14,
                                            color: DS.primary,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            isArabic
                                                ? 'السلسلة'
                                                : (locale.languageCode == 'de'
                                                    ? 'Serie'
                                                    : (locale.languageCode ==
                                                            'es'
                                                        ? 'Racha'
                                                        : 'Streak')),
                                            style: DS.caption(
                                              context,
                                              color: DS.textPrimary(context),
                                            ).copyWith(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      width: 1,
                                      height: double.infinity,
                                      color: DS.border(context),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                      ),
                                      child: Text(
                                        '${streak.currentStreak}',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: DS.textSecondary(context),
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : null,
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
