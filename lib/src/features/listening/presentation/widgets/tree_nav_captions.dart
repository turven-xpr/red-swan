import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/design_system.dart';
import '../../data/listening_repository.dart';

/// Synced caption tracker modeled directly on the `TreeNav` component.
///
/// Features a minimal left-hand rail with a dot terminal, an accent line that
/// grows down to the active caption, a rotated diamond marker that smoothly
/// glides to the current row's vertical center, and a single shared highlight
/// pill sliding behind the active row.
class TreeNavCaptionsList extends StatefulWidget {
  const TreeNavCaptionsList({
    super.key,
    required this.captions,
    required this.activeIndex,
    required this.languageCode,
    required this.showTranslation,
    required this.onSeekMs,
    required this.formatTime,
  });

  final List<ListeningCaption> captions;
  final int activeIndex;
  final String languageCode;
  final bool showTranslation;
  final ValueChanged<int> onSeekMs;
  final String Function(int seconds) formatTime;

  @override
  State<TreeNavCaptionsList> createState() => _TreeNavCaptionsListState();
}

class _TreeNavCaptionsListState extends State<TreeNavCaptionsList> {
  static const double _railX = 10.0;
  static const double _gutterW = 26.0;
  static const double _markerSize = 8.5;

  final GlobalKey _stackKey = GlobalKey();
  List<GlobalKey> _rowKeys = const [];
  List<({double top, double height, double center})> _rects = const [];
  double _railTop = 0;
  double _railEnd = 0;
  int _lastScrolledIdx = -1;
  int _lastValidIdx = -1;

  @override
  void initState() {
    super.initState();
    _syncKeys();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  @override
  void didUpdateWidget(covariant TreeNavCaptionsList oldWidget) {
    super.didUpdateWidget(oldWidget);
    final countChanged = oldWidget.captions.length != widget.captions.length;
    final layoutChanged =
        countChanged || oldWidget.showTranslation != widget.showTranslation;
    if (countChanged) {
      _syncKeys();
      _lastScrolledIdx = -1;
      _lastValidIdx = -1;
    }
    if (widget.activeIndex >= 0) {
      _lastValidIdx = widget.activeIndex;
    }
    if (layoutChanged) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    }
    if (oldWidget.activeIndex != widget.activeIndex &&
        widget.activeIndex >= 0 &&
        widget.activeIndex != _lastScrolledIdx) {
      _lastScrolledIdx = widget.activeIndex;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToActive(widget.activeIndex);
      });
    }
  }

  void _syncKeys() {
    _rowKeys = List.generate(widget.captions.length, (_) => GlobalKey());
  }

  void _measure() {
    if (!mounted) return;
    final stackBox =
        _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (stackBox == null || !stackBox.hasSize) return;

    final next = <({double top, double height, double center})>[];
    for (final key in _rowKeys) {
      final box = key.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) {
        next.add((top: 0, height: 0, center: 0));
        continue;
      }
      final offset = box.localToGlobal(Offset.zero, ancestor: stackBox);
      final h = box.size.height;
      next.add((top: offset.dy, height: h, center: offset.dy + h / 2));
    }

    final firstCenter = next.isNotEmpty ? next.first.center : 0.0;
    final lastCenter = next.isNotEmpty ? next.last.center : 0.0;

    setState(() {
      _rects = next;
      _railTop = firstCenter;
      _railEnd = lastCenter;
    });
  }

  void _scrollToActive(int idx) {
    if (!mounted || idx < 0 || idx >= _rowKeys.length) return;
    final ctx = _rowKeys[idx].currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.42,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DS.isDark(context);
    final activeIdx = widget.activeIndex;
    final displayIdx = activeIdx >= 0 ? activeIdx : _lastValidIdx;
    final hasActive = displayIdx >= 0 &&
        displayIdx < _rects.length &&
        _rects[displayIdx].height > 0;
    final activeRect = hasActive ? _rects[displayIdx] : null;
    final railHeight = math.max(0.0, _railEnd - _railTop);
    final accentHeight = activeRect != null
        ? math.max(0.0, activeRect.center - _railTop)
        : 0.0;

    final baseRailColor = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : const Color(0xFFE5E5E5);
    final pillColor = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.black.withValues(alpha: 0.045);

    const glideDuration = Duration(milliseconds: 220);
    const glideCurve = Curves.easeOutCubic;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(DS.s16, DS.s12, DS.s16, DS.s24),
      child: NotificationListener<SizeChangedLayoutNotification>(
        onNotification: (_) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
          return true;
        },
        child: SizeChangedLayoutNotifier(
          child: Stack(
            key: _stackKey,
            children: [
              // Base vertical rail + dot terminal
              if (railHeight > 0) ...[
                Positioned(
                  left: _railX - 0.5,
                  top: _railTop,
                  width: 1,
                  height: railHeight,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: baseRailColor),
                  ),
                ),
                Positioned(
                  left: _railX - 2.25,
                  top: _railEnd - 2.25,
                  width: 4.5,
                  height: 4.5,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: baseRailColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],

              // Growing accent rail from top to active caption center
              if (railHeight > 0)
                AnimatedPositioned(
                  duration: glideDuration,
                  curve: glideCurve,
                  left: _railX - 0.75,
                  top: _railTop,
                  width: 1.5,
                  height: accentHeight,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 140),
                    opacity: hasActive ? 1.0 : 0.0,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(color: DS.primary),
                    ),
                  ),
                ),

              // Gliding rotated diamond marker
              if (railHeight > 0)
                AnimatedPositioned(
                  duration: glideDuration,
                  curve: glideCurve,
                  left: _railX - _markerSize / 2,
                  top: (activeRect?.center ?? _railTop) - _markerSize / 2,
                  width: _markerSize,
                  height: _markerSize,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 140),
                    opacity: hasActive ? 1.0 : 0.0,
                    child: Transform.rotate(
                      angle: math.pi / 4,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: DS.primary,
                          borderRadius: BorderRadius.circular(1.5),
                        ),
                      ),
                    ),
                  ),
                ),

              // Shared gliding background pill behind the active row
              if (activeRect != null)
                AnimatedPositioned(
                  duration: glideDuration,
                  curve: glideCurve,
                  left: _gutterW,
                  right: 0,
                  top: activeRect.top,
                  height: activeRect.height,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 140),
                    opacity: hasActive ? 1.0 : 0.0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: pillColor,
                        borderRadius: BorderRadius.circular(DS.rMd),
                      ),
                    ),
                  ),
                ),

              // Caption rows
              Padding(
                padding: const EdgeInsets.only(left: _gutterW),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < widget.captions.length; i++)
                      _CaptionTreeRow(
                        key: _rowKeys[i],
                        item: widget.captions[i],
                        isActive: i == activeIdx,
                        showTranslation: widget.showTranslation,
                        languageCode: widget.languageCode,
                        timeText:
                            widget.formatTime(widget.captions[i].startMs ~/ 1000),
                        onTap: () => widget.onSeekMs(widget.captions[i].startMs),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CaptionTreeRow extends StatelessWidget {
  const _CaptionTreeRow({
    super.key,
    required this.item,
    required this.isActive,
    required this.showTranslation,
    required this.languageCode,
    required this.timeText,
    required this.onTap,
  });

  final ListeningCaption item;
  final bool isActive;
  final bool showTranslation;
  final String languageCode;
  final String timeText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = DS.isDark(context);
    final translated = item.localized(languageCode);
    final activeFg = DS.textPrimary(context);
    final inactiveFg = DS.textSecondary(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(DS.rMd),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DS.s12,
            vertical: DS.s12,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.speaker.isNotEmpty) ...[
                      Text(
                        item.speaker.toUpperCase(),
                        style: DS.label(
                          context,
                          color: isActive ? DS.primary : inactiveFg,
                        ).copyWith(fontSize: 10.5),
                      ),
                      const SizedBox(height: 3),
                    ],
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 160),
                          style: TextStyle(
                            fontSize: isActive ? 18.0 : 16.5,
                            height: 1.38,
                            fontWeight:
                                isActive ? FontWeight.w700 : FontWeight.w500,
                            color: isActive ? activeFg : inactiveFg,
                          ),
                          child: Text(item.de),
                        ),
                      ),
                    ),
                    if (showTranslation && translated.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        translated,
                        style: DS.caption(
                          context,
                          color: isActive
                              ? activeFg.withValues(alpha: 0.78)
                              : inactiveFg.withValues(alpha: 0.75),
                        ).copyWith(fontSize: 14.0, height: 1.35),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: DS.s8),
              // Subtle TreeNav-style timestamp badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: isActive
                      ? DS.primary.withValues(alpha: isDark ? 0.20 : 0.10)
                      : (isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : Colors.black.withValues(alpha: 0.035)),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  timeText,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: isActive ? DS.primary : inactiveFg,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
