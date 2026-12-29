import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_flutter/lucide_flutter.dart';

import '../../../../core/i18n/strings.dart';
import '../../../../core/i18n/translations.dart';
import '../../../../core/theme/design_system.dart';
import '../../data/streak_provider.dart';
import '../../data/streak_tiers.dart';

/// Friendly, dismissible daily popup shown on the first app open of the day
/// when today's brick has not been laid yet.
Future<void> showDailyStreakPromptDialog(
  BuildContext context, {
  required StreakState streak,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (_) => _DailyStreakPromptDialog(streak: streak),
  );
}

class _DailyStreakPromptDialog extends StatelessWidget {
  const _DailyStreakPromptDialog({required this.streak});

  final StreakState streak;

  @override
  Widget build(BuildContext context) {
    final isFrozen = streak.isFrozen;
    final assetPath =
        isFrozen ? BrickTier.coldAssetPath : streak.currentTier.assetPath;

    void goAndClose(String route) {
      Navigator.of(context).pop();
      context.go(route);
    }

    return Dialog(
      backgroundColor: DS.surface(context),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DS.rXl),
        side: BorderSide(color: DS.border(context), width: 1),
      ),
      insetPadding: const EdgeInsets.symmetric(
        horizontal: DS.s24,
        vertical: DS.s24,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(DS.s24, DS.s24, DS.s24, DS.s12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 56,
              decoration: BoxDecoration(
                color: DS.surfaceMuted(context),
                borderRadius: BorderRadius.circular(DS.rLg),
                border: Border.all(color: DS.border(context), width: 1),
              ),
              alignment: Alignment.center,
              child: Image.asset(
                assetPath,
                width: 60,
                height: 34,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.medium,
              ),
            ),
            const SizedBox(height: DS.s16),
            Text(
              t(context, Str.streakDailyPromptTitle),
              textAlign: TextAlign.center,
              style: DS.heading(context).copyWith(fontSize: 20),
            ),
            const SizedBox(height: DS.s8),
            Text(
              t(context, Str.streakDailyPromptBody),
              textAlign: TextAlign.center,
              style: DS.body(context).copyWith(fontSize: 13),
            ),
            const SizedBox(height: DS.s16),
            _PromptTaskRow(
              icon: LucideIcons.headphones,
              label: t(context, Str.streakTaskListen),
              onTap: () => goAndClose('/listening'),
            ),
            const SizedBox(height: DS.s8),
            _PromptTaskRow(
              icon: LucideIcons.bookOpen,
              label: t(context, Str.streakTaskRead),
              onTap: () => goAndClose('/reading'),
            ),
            const SizedBox(height: DS.s8),
            _PromptTaskRow(
              icon: LucideIcons.graduationCap,
              label: t(context, Str.streakTaskStudy),
              onTap: () => goAndClose('/study'),
            ),
            const SizedBox(height: DS.s8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                t(context, Str.streakDailyPromptLater),
                style: DS.caption(
                  context,
                  color: DS.textSecondary(context),
                ).copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PromptTaskRow extends StatelessWidget {
  const _PromptTaskRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(DS.rMd),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: DS.s12, vertical: DS.s12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(DS.rMd),
          color: DS.surfaceMuted(context),
          border: Border.all(color: DS.border(context), width: 1),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: DS.primary),
            const SizedBox(width: DS.s12),
            Expanded(
              child: Text(
                label,
                style: DS.caption(
                  context,
                  color: DS.textPrimary(context),
                ).copyWith(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
            Icon(
              LucideIcons.chevronRight,
              color: DS.textSecondary(context),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
