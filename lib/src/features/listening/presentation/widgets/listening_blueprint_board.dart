import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';

import '../../../../core/theme/design_system.dart';
import '../../data/listening_repository.dart';
import 'mood_pill.dart';

/// Data model for a single level node in [ListeningBlueprintBoard].
class ListeningBlueprintLevel {
  const ListeningBlueprintLevel({
    required this.id,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tracks,
    required this.emptyLabel,
    required this.accent,
  });

  final String id;
  final String badge;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<ListeningTrack> tracks;
  final String emptyLabel;
  final Color accent;
}

/// Interactive Workflow Blueprint board for the Listening library.
///
/// Renders each CEFR level as a connected node card over a subtle dot-grid
/// Renders each CEFR level as an always-open card over a subtle dot-grid
/// canvas displaying all of its [MoodPill] audio tracks.
///
/// Built strictly on [DS] tokens and [LucideIcons].
class ListeningBlueprintBoard extends StatelessWidget {
  const ListeningBlueprintBoard({
    super.key,
    required this.levels,
    required this.onTrackTap,
    required this.onRefresh,
    required this.countLabelBuilder,
    this.titleBuilder,
    this.listenedIds = const {},
    this.downloadedIds = const {},
    this.downloadingIds = const {},
    this.onDownloadTap,
  });

  final List<ListeningBlueprintLevel> levels;
  final ValueChanged<ListeningTrack> onTrackTap;
  final Future<void> Function() onRefresh;
  final String Function(int count) countLabelBuilder;
  final String Function(ListeningTrack track)? titleBuilder;
  final Set<String> listenedIds;
  final Set<String> downloadedIds;
  final Set<String> downloadingIds;
  final ValueChanged<ListeningTrack>? onDownloadTap;

  @override
  Widget build(BuildContext context) {
    if (levels.isEmpty) return const SizedBox.shrink();

    final isDark = DS.isDark(context);
    final dotColor = isDark
        ? Colors.white.withValues(alpha: 0.09)
        : const Color(0xFF171717).withValues(alpha: 0.10);

    return RefreshIndicator(
      color: DS.primary,
      onRefresh: onRefresh,
      child: CustomPaint(
        painter: _DotGridPainter(
          dotColor: dotColor,
          spacing: 18,
        ),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(DS.s16, DS.s12, DS.s16, DS.s32),
          children: [
            for (var i = 0; i < levels.length; i++) ...[
              _BlueprintNodeCard(
                level: levels[i],
                index: i,
                onTrackTap: onTrackTap,
                countLabel: countLabelBuilder(levels[i].tracks.length),
                titleBuilder: titleBuilder,
                listenedIds: listenedIds,
                downloadedIds: downloadedIds,
                downloadingIds: downloadingIds,
                onDownloadTap: onDownloadTap,
              ),
              if (i < levels.length - 1) const SizedBox(height: DS.s16),
            ],
            const SizedBox(height: DS.s16),
            // Quiet status footer matching blueprint style
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: DS.s12,
                  vertical: DS.s4 + 2,
                ),
                decoration: BoxDecoration(
                  color: DS.surface(context),
                  borderRadius: BorderRadius.circular(DS.rXl),
                  border: Border.all(color: DS.border(context), width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: DS.primary,
                      ),
                    ),
                    const SizedBox(width: DS.s8),
                    Text(
                      '${levels.length} LEVELS · ${levels.fold<int>(0, (s, l) => s + l.tracks.length)} AUDIOS',
                      style: DS.label(
                        context,
                        color: DS.textSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlueprintNodeCard extends StatelessWidget {
  const _BlueprintNodeCard({
    required this.level,
    required this.index,
    required this.onTrackTap,
    required this.countLabel,
    this.titleBuilder,
    required this.listenedIds,
    required this.downloadedIds,
    required this.downloadingIds,
    this.onDownloadTap,
  });

  final ListeningBlueprintLevel level;
  final int index;
  final ValueChanged<ListeningTrack> onTrackTap;
  final String countLabel;
  final String Function(ListeningTrack track)? titleBuilder;
  final Set<String> listenedIds;
  final Set<String> downloadedIds;
  final Set<String> downloadingIds;
  final ValueChanged<ListeningTrack>? onDownloadTap;

  @override
  Widget build(BuildContext context) {
    final isDark = DS.isDark(context);

    return Container(
      decoration: BoxDecoration(
        color: DS.surface(context),
        borderRadius: BorderRadius.circular(DS.rLg),
        border: Border.all(
          color: DS.border(context),
          width: 1.0,
        ),
        boxShadow: isDark
            ? const []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Static Level Header (always open)
          Padding(
            padding: const EdgeInsets.all(DS.s16),
            child: Row(
              children: [
                // Neutral glyph box matching Streak page style
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: DS.surfaceMuted(context),
                    borderRadius: BorderRadius.circular(DS.rMd),
                  ),
                  child: Icon(
                    level.icon,
                    size: 19,
                    color: DS.textPrimary(context),
                  ),
                ),
                const SizedBox(width: DS.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        level.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DS.subheading(context),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${level.badge.toUpperCase()} · ${level.subtitle.toUpperCase()}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DS.label(
                          context,
                          color: DS.textSecondary(context),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: DS.s8),
                // Count badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DS.s8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: DS.surfaceMuted(context),
                    borderRadius: BorderRadius.circular(DS.rSm),
                    border: Border.all(
                      color: DS.border(context),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    countLabel,
                    style: DS.label(
                      context,
                      color: DS.textSecondary(context),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Always-open tracks list
          Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: DS.border(context),
                  width: 1,
                ),
              ),
            ),
            padding: const EdgeInsets.all(DS.s12),
            child: level.tracks.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: DS.s12,
                      horizontal: DS.s8,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.headphones,
                          size: 16,
                          color: DS.textSecondary(context),
                        ),
                        const SizedBox(width: DS.s8),
                        Expanded(
                          child: Text(
                            level.emptyLabel,
                            style: DS.caption(context),
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < level.tracks.length; i++) ...[
                        if (i > 0) const SizedBox(height: DS.s8 + 2),
                        MoodPill(
                          title: titleBuilder?.call(level.tracks[i]) ??
                              level.tracks[i].title,
                          subtitle: '',
                          hasCaptions: level.tracks[i].captionsUrl != null,
                          listened: listenedIds.contains(level.tracks[i].id),
                          isDownloaded:
                              downloadedIds.contains(level.tracks[i].id),
                          isDownloading:
                              downloadingIds.contains(level.tracks[i].id),
                          colors: _orbColorsFor(index, i),
                          mood: MoodMotion.values[
                              (index + i) % MoodMotion.values.length],
                          onTap: () => onTrackTap(level.tracks[i]),
                          onDownloadTap: onDownloadTap != null
                              ? () => onDownloadTap!(level.tracks[i])
                              : null,
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

const List<(Color, Color)> _kOrbPalettes = [
  (Color(0xFFF43F5E), Color(0xFF7EFFE4)), // Rose / Mint
  (Color(0xFF6366F1), Color(0xFF38BDF8)), // Indigo / Sky
  (Color(0xFF10B981), Color(0xFFFEF08A)), // Emerald / Sun
  (Color(0xFFF97316), Color(0xFFFDE047)), // Orange / Gold
  (Color(0xFF8B5CF6), Color(0xFFF472B6)), // Violet / Pink
  (Color(0xFF0EA5E9), Color(0xFF5EEAD4)), // Ocean / Aqua
  (Color(0xFFEC4899), Color(0xFFC4B5FD)), // Magenta / Lavender
  (Color(0xFF14B8A6), Color(0xFF93C5FD)), // Teal / Ice
  (Color(0xFFEF4444), Color(0xFFFDBA74)), // Coral Red / Peach
  (Color(0xFF3B82F6), Color(0xFFA7F3D0)), // Cobalt / Seafoam
  (Color(0xFFA855F7), Color(0xFF67E8F9)), // Purple / Cyan
  (Color(0xFFF59E0B), Color(0xFFFB7185)), // Amber / Blush
  (Color(0xFF06B6D4), Color(0xFFBBF7D0)), // Cyan / Mint
  (Color(0xFFD946EF), Color(0xFFFDE68A)), // Fuchsia / Cream
  (Color(0xFF22C55E), Color(0xFF7DD3FC)), // Green / Sky
  (Color(0xFFE11D48), Color(0xFFDDD6FE)), // Crimson / Lilac
];

(Color, Color) _orbColorsFor(int levelIndex, int trackIndex) {
  final seed = levelIndex * 7 + trackIndex;
  final base = _kOrbPalettes[seed % _kOrbPalettes.length];
  final cycle = seed ~/ _kOrbPalettes.length;
  if (cycle == 0) return base;
  // Slightly rotate hue on subsequent cycles so every audio stays unique.
  final shift = (cycle * 23.0) % 360.0;
  final c1 = HSLColor.fromColor(base.$1);
  final c2 = HSLColor.fromColor(base.$2);
  return (
    c1.withHue((c1.hue + shift) % 360.0).toColor(),
    c2.withHue((c2.hue + shift) % 360.0).toColor(),
  );
}

class _DotGridPainter extends CustomPainter {
  _DotGridPainter({
    required this.dotColor,
    this.spacing = 18,
  });

  final Color dotColor;
  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = dotColor;
    for (double y = spacing / 2; y < size.height; y += spacing) {
      for (double x = spacing / 2; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 1.1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter oldDelegate) {
    return oldDelegate.dotColor != dotColor || oldDelegate.spacing != spacing;
  }
}
