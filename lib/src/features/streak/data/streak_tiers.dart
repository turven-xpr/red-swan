import 'package:flutter/material.dart';

/// Milestone tiers for the Brick Wall streak system.
///
/// Brick numbering is 1-based (`totalBricks` placed):
/// - 1..5    -> [BrickTier.classic] (`brick.png`)
/// - 6..15   -> [BrickTier.fire]    (`fire.png`)    — unlocked after 5 days
/// - 16..30  -> [BrickTier.silver]  (`silver.png`)  — unlocked after 15 days
/// - 31..60  -> [BrickTier.gold]    (`gold.png`)    — unlocked after 30 days (1 month)
/// - 61..120 -> [BrickTier.zomorod] (`zomorod.png`) — unlocked after 60 days (2 months)
/// - 121..180-> [BrickTier.electro] (`electro.png`) — unlocked after 120 days (4 months)
/// - 181+    -> [BrickTier.green]   (`green.png`)   — unlocked after 180 days (6 months)
enum BrickTier {
  classic(
    id: 'classic',
    unlockAtBrick: 1,
    assetPath: 'assets/brand/brick.png',
    accent: Color(0xFFD96B43),
    glow: Color(0xFFF59E0B),
  ),
  fire(
    id: 'fire',
    unlockAtBrick: 6,
    assetPath: 'assets/brand/fire.png',
    accent: Color(0xFFEA580C),
    glow: Color(0xFFFB923C),
  ),
  silver(
    id: 'silver',
    unlockAtBrick: 16,
    assetPath: 'assets/brand/silver.png',
    accent: Color(0xFF94A3B8),
    glow: Color(0xFFCBD5E1),
  ),
  gold(
    id: 'gold',
    unlockAtBrick: 31,
    assetPath: 'assets/brand/gold.png',
    accent: Color(0xFFEAB308),
    glow: Color(0xFFFDE047),
  ),
  zomorod(
    id: 'zomorod',
    unlockAtBrick: 61,
    assetPath: 'assets/brand/zomorod.png',
    accent: Color(0xFF10B981),
    glow: Color(0xFF6EE7B7),
  ),
  electro(
    id: 'electro',
    unlockAtBrick: 121,
    assetPath: 'assets/brand/electro.png',
    accent: Color(0xFF3B82F6),
    glow: Color(0xFF93C5FD),
  ),
  green(
    id: 'green',
    unlockAtBrick: 181,
    assetPath: 'assets/brand/green.png',
    accent: Color(0xFF22C55E),
    glow: Color(0xFF86EFAC),
  );

  const BrickTier({
    required this.id,
    required this.unlockAtBrick,
    required this.assetPath,
    required this.accent,
    required this.glow,
  });

  final String id;

  /// 1-based brick number where this tier begins (e.g. 16 means after 15 days).
  final int unlockAtBrick;
  final String assetPath;
  final Color accent;
  final Color glow;

  /// Number of completed bricks required before this tier unlocks (e.g. 15).
  int get requiredDays => unlockAtBrick - 1;

  /// Tier for a specific 1-based brick position on the wall.
  static BrickTier forBrickNumber(int brickNumber) {
    BrickTier result = BrickTier.classic;
    for (final tier in BrickTier.values) {
      if (brickNumber >= tier.unlockAtBrick) {
        result = tier;
      }
    }
    return result;
  }

  /// Highest tier unlocked for a learner with [totalBricks] placed.
  static BrickTier currentForTotal(int totalBricks) {
    if (totalBricks <= 0) return BrickTier.classic;
    return forBrickNumber(totalBricks);
  }

  /// Next tier after [current], or `null` if the learner is already at max tier.
  static BrickTier? nextAfter(BrickTier current) {
    final idx = BrickTier.values.indexOf(current);
    if (idx < 0 || idx >= BrickTier.values.length - 1) return null;
    return BrickTier.values[idx + 1];
  }

  /// Cold / freeze brick asset used when a learner misses one or more days.
  static const String coldAssetPath = 'assets/brand/cold.png';
  static const Color coldAccent = Color(0xFF38BDF8);

  static BrickTier? fromId(String? raw) {
    if (raw == null) return null;
    for (final t in BrickTier.values) {
      if (t.id == raw) return t;
    }
    return null;
  }
}
