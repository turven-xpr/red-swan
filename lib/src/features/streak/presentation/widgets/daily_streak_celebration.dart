import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/config/app_locale.dart';
import '../../../../core/i18n/strings.dart';
import '../../../../core/i18n/translations.dart';
import '../../data/streak_provider.dart';
import '../../data/streak_tiers.dart';

/// Shows the vibrant full-screen Duolingo-style streak celebration overlay
/// with haptic vibration right after the learner places a daily brick.
Future<void> showDailyStreakCelebration(
  BuildContext context, {
  required StreakState streak,
  required bool wasThawed,
}) async {
  // Vibrate immediately for tactile reward.
  HapticFeedback.heavyImpact();

  await Navigator.of(context, rootNavigator: true).push<void>(
    PageRouteBuilder<void>(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 340),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (_, _, _) => _DailyStreakCelebrationView(
        streak: streak,
        wasThawed: wasThawed,
      ),
      transitionsBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    ),
  );
}

class _DailyStreakCelebrationView extends StatefulWidget {
  const _DailyStreakCelebrationView({
    required this.streak,
    required this.wasThawed,
  });

  final StreakState streak;
  final bool wasThawed;

  @override
  State<_DailyStreakCelebrationView> createState() =>
      _DailyStreakCelebrationViewState();
}

class _DailyStreakCelebrationViewState
    extends State<_DailyStreakCelebrationView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    // Second subtle pulse for a lively feel.
    Future<void>.delayed(const Duration(milliseconds: 160), () {
      if (mounted) HapticFeedback.mediumImpact();
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final streak = widget.streak;
    final tier = streak.currentTier;
    final lang = AppLocale.localeOf(context).languageCode;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // Rolling 7-day strip ending today so recent completed days stay checked
    // even across week boundaries (e.g. Saturday + Monday).
    final weekDays = List.generate(
      7,
      (i) => today.subtract(Duration(days: 6 - i)),
    );

    // Use vibrant Duolingo orange for normal/fire/thawed celebrations,
    // or a rich gradient when a special higher tier is unlocked.
    final bool useOrangeHero =
        widget.wasThawed || tier == BrickTier.classic || tier == BrickTier.fire;
    final Color topColor =
        useOrangeHero ? const Color(0xFFFFA000) : tier.accent;
    final Color bottomColor =
        useOrangeHero ? const Color(0xFFFF6D00) : tier.accent;
    final Color numberColor =
        useOrangeHero ? const Color(0xFFFFF394) : Colors.white;
    final Color buttonTextColor =
        useOrangeHero ? const Color(0xFFFF7A00) : tier.accent;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [topColor, bottomColor],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              children: [
                const Spacer(flex: 2),

                // Pulsing glowing fire icon
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    final s = 1.0 + _pulseController.value * 0.08;
                    return SizedBox(
                      width: 210,
                      height: 155,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 175 * s,
                            height: 145 * s,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  const Color(0xFFFFF176).withValues(alpha: 0.72),
                                  const Color(0xFFFFD54F).withValues(alpha: 0.25),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                          Transform.scale(scale: s, child: child),
                        ],
                      ),
                    );
                  },
                  child: Icon(
                    Icons.local_fire_department_rounded,
                    size: 126,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: const Color(0xFFFF5722).withValues(alpha: 0.45),
                        blurRadius: 24,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Huge animated streak counter
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.65, end: 1.0),
                  duration: const Duration(milliseconds: 520),
                  curve: Curves.elasticOut,
                  builder: (context, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: Text(
                    '${streak.currentStreak}',
                    style: TextStyle(
                      fontSize: 92,
                      fontWeight: FontWeight.w900,
                      height: 0.95,
                      color: numberColor,
                      letterSpacing: -2,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.14),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  t(context, Str.streakKeepGoing),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  widget.wasThawed
                      ? 'Streak restored'
                      : (streak.currentStreak == 1
                          ? 'day streak'
                          : 'days streak'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),

                const SizedBox(height: 30),

                // Weekly 7-day circular check strip (Duolingo style)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (var i = 0; i < weekDays.length; i++) ...[
                      Builder(builder: (context) {
                        final day = weekDays[i];
                        final active = streak.isDateActive(day);
                        final isToday = day.isAtSameMomentAs(today);

                        return Column(
                          children: [
                            Text(
                              _weekdayShort(day.weekday - 1, lang),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Colors.white.withValues(
                                  alpha: active || isToday ? 1.0 : 0.8,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isToday && active
                                    ? Colors.white
                                    : active
                                        ? const Color(0xFFFFE57F)
                                        : Colors.black.withValues(alpha: 0.24),
                              ),
                              child: active
                                  ? Icon(
                                      Icons.check_rounded,
                                      size: 22,
                                      color: buttonTextColor,
                                    )
                                  : null,
                            ),
                          ],
                        );
                      }),
                    ],
                  ],
                ),

                const Spacer(flex: 3),

                // Primary bright white pill button
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: buttonTextColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      Navigator.of(context).pop();
                    },
                    child: Text(
                      t(context, Str.streakMilestoneContinue).toUpperCase(),
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _weekdayShort(int mondayIndex, String lang) {
    if (lang == 'ar') {
      const ar = ['إث', 'ثل', 'أر', 'خم', 'جم', 'سب', 'أح'];
      return ar[mondayIndex];
    }
    if (lang == 'de') {
      const de = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
      return de[mondayIndex];
    }
    if (lang == 'es') {
      const es = ['Lu', 'Ma', 'Mi', 'Ju', 'Vi', 'Sá', 'Do'];
      return es[mondayIndex];
    }
    const en = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];
    return en[mondayIndex];
  }
}
