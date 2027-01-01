import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_locale.dart';
import '../../core/i18n/strings.dart';
import '../../core/i18n/translations.dart';
import '../../core/theme/design_system.dart';
import '../../features/streak/data/streak_provider.dart';

/// Non-sticky inline top header bar (`CookeIT` logo + wordmark + split streak
/// counter pill) placed at the top of each main tab's scrollable content so it
/// scrolls naturally with the page.
class AppTopHeader extends ConsumerWidget {
  const AppTopHeader({
    super.key,
    this.backgroundColor,
    this.showBottomBorder = false,
  });

  /// Optional background color override (defaults to `DS.surface(context)`).
  final Color? backgroundColor;

  /// Whether to render a subtle 1px bottom hairline border.
  final bool showBottomBorder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(appLocaleProvider);
    final isArabic = locale.languageCode == 'ar';
    final streak = ref.watch(streakProvider);

    final streakLabel = isArabic
        ? 'السلسلة'
        : (locale.languageCode == 'de'
            ? 'Serie'
            : (locale.languageCode == 'es' ? 'Racha' : 'Streak'));

    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: DS.s16),
      decoration: BoxDecoration(
        color: backgroundColor ?? DS.surface(context),
        border: showBottomBorder
            ? Border(
                bottom: BorderSide(
                  color: DS.border(context),
                  width: 1,
                ),
              )
            : null,
      ),
      child: Row(
        children: [
          Image.asset(
            'assets/brand/logo_nav.png',
            width: 30,
            height: 30,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
          ),
          const SizedBox(width: DS.s8),
          Text(
            'CookeIT',
            style: DS.subheading(context).copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
            ),
          ),
          const Spacer(),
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
                        padding: const EdgeInsets.symmetric(horizontal: 10),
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
                              streakLabel,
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
                        padding: const EdgeInsets.symmetric(horizontal: 9),
                        child: Text(
                          '${streak.currentStreak}',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: DS.textSecondary(context),
                            fontFeatures: const [FontFeature.tabularFigures()],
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
    );
  }
}
