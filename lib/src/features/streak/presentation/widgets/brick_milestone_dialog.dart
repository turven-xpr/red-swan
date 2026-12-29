import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/i18n/strings.dart';
import '../../../../core/i18n/translations.dart';
import '../../data/streak_tiers.dart';

/// Maps a [BrickTier] to its localized display name key.
String brickTierLabelKey(BrickTier tier) {
  switch (tier) {
    case BrickTier.classic:
      return Str.streakTierClassic;
    case BrickTier.fire:
      return Str.streakTierFire;
    case BrickTier.silver:
      return Str.streakTierSilver;
    case BrickTier.gold:
      return Str.streakTierGold;
    case BrickTier.zomorod:
      return Str.streakTierZomorod;
    case BrickTier.electro:
      return Str.streakTierElectro;
    case BrickTier.green:
      return Str.streakTierGreen;
  }
}

/// Big Duolingo-style congratulations dialog shown when the learner unlocks
/// a new brick tier (Silver, Gold, Emerald, Electro, or Green Master).
Future<void> showBrickMilestoneDialog(
  BuildContext context, {
  required BrickTier tier,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close',
    barrierColor: Colors.black.withValues(alpha: 0.68),
    transitionDuration: const Duration(milliseconds: 360),
    pageBuilder: (dialogContext, _, _) {
      return Center(
        child: _BrickMilestoneCard(tier: tier),
      );
    },
    transitionBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.78, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _BrickMilestoneCard extends StatefulWidget {
  const _BrickMilestoneCard({required this.tier});
  final BrickTier tier;

  @override
  State<_BrickMilestoneCard> createState() => _BrickMilestoneCardState();
}

class _BrickMilestoneCardState extends State<_BrickMilestoneCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tier = widget.tier;
    final tierName = t(context, brickTierLabelKey(tier));

    return Material(
      color: Colors.transparent,
      child: Container(
        width: math.min(MediaQuery.of(context).size.width - 40, 360),
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1C1C24) : Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: tier.accent.withValues(alpha: 0.55),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: tier.accent.withValues(alpha: 0.35),
              blurRadius: 36,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Glowing badge with animated brick showcase
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                final scale = 1.0 + _pulseController.value * 0.06;
                return SizedBox(
                  width: 170,
                  height: 120,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 146 * scale,
                        height: 100 * scale,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              tier.glow.withValues(alpha: 0.50),
                              tier.accent.withValues(alpha: 0.16),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      Transform.scale(scale: scale, child: child),
                    ],
                  ),
                );
              },
              child: Image.asset(
                tier.assetPath,
                width: 150,
                height: 82,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),
            const SizedBox(height: 12),

            // Tier pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: tier.accent.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: tier.accent.withValues(alpha: 0.45)),
              ),
              child: Text(
                '${tier.requiredDays}+ ${t(context, Str.streakBricksUnit)}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: tier.accent,
                ),
              ),
            ),
            const SizedBox(height: 14),

            Text(
              t(context, Str.streakMilestoneCongrats),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : const Color(0xFF1E293B),
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              t(context, Str.streakMilestoneUnlocked, args: [tierName]),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: tier.accent,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              t(context, Str.streakMilestoneSubtitle, args: [tierName]),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.45,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
            const SizedBox(height: 22),

            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: tier.accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  t(context, Str.streakMilestoneContinue),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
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
