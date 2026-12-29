import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Data model for a single step in [ListeningLevelStepper].
class ListeningLevelStep {
  const ListeningLevelStep({
    required this.id,
    required this.shortBadge,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String id;
  final String shortBadge;
  final String title;
  final String subtitle;
  final IconData icon;
}

/// Isolated, gamified wavy-path stepper with animated gradient progress,
/// interactive nodes, and swipeable 3D-perspective level cards.
class ListeningLevelStepper extends StatefulWidget {
  const ListeningLevelStepper({
    super.key,
    required this.steps,
    required this.selectedIndex,
    required this.onChanged,
    required this.stepCounterLabelBuilder,
    this.hintText,
    this.showCards = true,
    this.footer,
    this.margin = const EdgeInsets.fromLTRB(16, 4, 16, 8),
    this.primaryColor = const Color(0xFFFF6B35),
    this.goldColor = const Color(0xFFF0B90B),
  });

  final List<ListeningLevelStep> steps;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final String Function(int current, int total) stepCounterLabelBuilder;
  final String? hintText;
  final bool showCards;
  final Widget? footer;
  final EdgeInsetsGeometry margin;
  final Color primaryColor;
  final Color goldColor;

  @override
  State<ListeningLevelStepper> createState() => _ListeningLevelStepperState();
}

class _ListeningLevelStepperState extends State<ListeningLevelStepper>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _knobController;
  double _knobFrom = 0;
  double _knobTo = 0;
  late double _pageOffset;
  bool _isAnimatingProgrammatically = false;

  static const double _pathHeight = 72;
  static const double _horizontalPad = 26;

  @override
  void initState() {
    super.initState();
    _pageOffset = widget.selectedIndex.toDouble();
    _knobFrom = _pageOffset;
    _knobTo = _pageOffset;
    _knobController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    )..addListener(() {
        if (!widget.showCards) {
          final t = Curves.easeOutCubic.transform(_knobController.value);
          setState(() => _pageOffset = _knobFrom + (_knobTo - _knobFrom) * t);
        }
      });
    _pageController = PageController(
      initialPage: widget.selectedIndex,
      viewportFraction: 0.78,
    )..addListener(_onPageScroll);
  }

  @override
  void didUpdateWidget(covariant ListeningLevelStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      if (!widget.showCards) {
        _knobFrom = _pageOffset;
        _knobTo = widget.selectedIndex.toDouble();
        _knobController.forward(from: 0);
      } else if (!_isAnimatingProgrammatically && _pageController.hasClients) {
        final currentPage =
            _pageController.page?.round() ?? widget.selectedIndex;
        if (currentPage != widget.selectedIndex) {
          _animateToPage(widget.selectedIndex);
        }
      }
    }
  }

  void _onPageScroll() {
    if (!widget.showCards || !_pageController.hasClients) return;
    final p = _pageController.page;
    if (p != null) {
      setState(() => _pageOffset = p);
    }
  }

  Future<void> _animateToPage(int index) async {
    if (!widget.showCards || !_pageController.hasClients) return;
    _isAnimatingProgrammatically = true;
    await _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    );
    _isAnimatingProgrammatically = false;
  }

  void _selectStep(int index) {
    if (index < 0 || index >= widget.steps.length) return;
    widget.onChanged(index);
    if (!widget.showCards) {
      _knobFrom = _pageOffset;
      _knobTo = index.toDouble();
      _knobController.forward(from: 0);
    } else {
      _animateToPage(index);
    }
  }

  @override
  void dispose() {
    _knobController.dispose();
    _pageController.removeListener(_onPageScroll);
    _pageController.dispose();
    super.dispose();
  }

  static double _waveY(double t, double height) {
    final center = height * 0.5;
    final amp = height * 0.24;
    return center + amp * math.sin(t * math.pi * 2.3 + 0.55);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final steps = widget.steps;
    if (steps.isEmpty) return const SizedBox.shrink();

    final last = math.max(1, steps.length - 1);
    final activeIdx = widget.selectedIndex.clamp(0, steps.length - 1);

    return Container(
      margin: widget.margin,
      padding: widget.showCards
          ? const EdgeInsets.fromLTRB(12, 12, 12, 10)
          : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.black.withValues(alpha: 0.07),
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  widget.goldColor.withValues(alpha: 0.10),
                  const Color(0xFF1A1A20),
                ]
              : [
                  widget.goldColor.withValues(alpha: 0.11),
                  Colors.white,
                ],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Wavy path + nodes + active glowing knob (LTR geometry for wave consistency)
          Directionality(
            textDirection: TextDirection.ltr,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final usableWidth = math.max(1.0, width - _horizontalPad * 2);
                final clampedProgress = _pageOffset.clamp(0.0, last.toDouble());
                final knobT = clampedProgress / last;
                final knobX = _horizontalPad + knobT * usableWidth;
                final knobY = _waveY(knobT, _pathHeight);

                return SizedBox(
                  height: _pathHeight,
                  width: width,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      CustomPaint(
                        size: Size(width, _pathHeight),
                        painter: _WavePathPainter(
                          progress: knobT,
                          horizontalPad: _horizontalPad,
                          primaryColor: widget.primaryColor,
                          goldColor: widget.goldColor,
                          trackColor: isDark
                              ? Colors.white12
                              : Colors.black.withValues(alpha: 0.12),
                        ),
                      ),
                      ...List.generate(steps.length, (i) {
                        final t = i / last;
                        final nx = _horizontalPad + t * usableWidth;
                        final ny = _waveY(t, _pathHeight);
                        final isActive = i == activeIdx;
                        final isVisited = i < activeIdx;

                        return Positioned(
                          left: nx - 18,
                          top: ny - 18,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _selectStep(i),
                            child: SizedBox(
                              width: 36,
                              height: 36,
                              child: Center(
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  width: isActive ? 28 : 24,
                                  height: isActive ? 28 : 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: (isActive || isVisited)
                                        ? widget.primaryColor
                                        : (isDark
                                            ? const Color(0xFF26262E)
                                            : Colors.white),
                                    border: Border.all(
                                      color: (isActive || isVisited)
                                          ? widget.primaryColor
                                          : (isDark
                                              ? Colors.white24
                                              : Colors.black26),
                                      width: 2,
                                    ),
                                  ),
                                  child: Center(
                                    child: isVisited
                                        ? const Icon(
                                            Icons.check_rounded,
                                            size: 13,
                                            color: Colors.white,
                                          )
                                        : Text(
                                            steps[i].shortBadge,
                                            style: TextStyle(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w800,
                                              color: isActive
                                                  ? Colors.white
                                                  : (isDark
                                                      ? Colors.white60
                                                      : Colors.black54),
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                      // Glowing draggable-looking active knob
                      Positioned(
                        left: knobX - 15,
                        top: knobY - 15,
                        child: IgnorePointer(
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [widget.goldColor, widget.primaryColor],
                              ),
                              border: Border.all(
                                color: isDark
                                    ? const Color(0xFF1A1A20)
                                    : Colors.white,
                                width: 3,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: widget.primaryColor
                                      .withValues(alpha: 0.45),
                                  blurRadius: 10,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                steps[activeIdx].shortBadge,
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          if (widget.showCards) ...[
            const SizedBox(height: 6),

            // Swipeable 3D-perspective level cards
            SizedBox(
              height: 98,
              child: PageView.builder(
              controller: _pageController,
              itemCount: steps.length,
              onPageChanged: (index) {
                if (!_isAnimatingProgrammatically) {
                  widget.onChanged(index);
                }
              },
              itemBuilder: (context, index) {
                final step = steps[index];
                final delta = (index - _pageOffset).clamp(-2.0, 2.0);
                final scale = (1.0 - delta.abs() * 0.10).clamp(0.84, 1.0);
                final opacity = (1.0 - delta.abs() * 0.42).clamp(0.35, 1.0);
                final rotateY = (-delta.clamp(-1.2, 1.2) * 0.35);

                final matrix = Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateY(rotateY);

                return Opacity(
                  opacity: opacity,
                  child: Transform(
                    alignment: Alignment.center,
                    transform: matrix,
                    child: Transform.scale(
                      scale: scale,
                      child: GestureDetector(
                        onTap: () {
                          if (index != activeIdx) _selectStep(index);
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 4),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF23232A)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: index == activeIdx
                                  ? widget.primaryColor.withValues(alpha: 0.45)
                                  : (isDark
                                      ? Colors.white12
                                      : Colors.black.withValues(alpha: 0.06)),
                              width: index == activeIdx ? 1.5 : 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: widget.primaryColor
                                    .withValues(alpha: index == activeIdx ? 0.16 : 0.04),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Stack(
                            children: [
                              PositionedDirectional(
                                end: 4,
                                top: -10,
                                child: Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    fontSize: 64,
                                    fontWeight: FontWeight.w900,
                                    height: 1,
                                    color: widget.primaryColor
                                        .withValues(alpha: 0.09),
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          widget.primaryColor,
                                          widget.goldColor,
                                        ],
                                      ),
                                    ),
                                    child: Icon(
                                      step.icon,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          widget.stepCounterLabelBuilder(
                                              index + 1, steps.length),
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: isDark
                                                ? Colors.white54
                                                : Colors.black45,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          step.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w800,
                                            color: isDark
                                                ? Colors.white
                                                : Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          step.subtitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: widget.primaryColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

            if (widget.hintText != null && widget.hintText!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                widget.hintText!,
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? Colors.white38 : Colors.black45,
                ),
              ),
            ],
          ],
          if (widget.footer != null) ...[
            const SizedBox(height: 8),
            widget.footer!,
          ],
        ],
      ),
    );
  }
}

class _WavePathPainter extends CustomPainter {
  _WavePathPainter({
    required this.progress,
    required this.horizontalPad,
    required this.primaryColor,
    required this.goldColor,
    required this.trackColor,
  });

  final double progress;
  final double horizontalPad;
  final Color primaryColor;
  final Color goldColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final usableWidth = math.max(1.0, size.width - horizontalPad * 2);

    // 1. Dotted background route
    final dotPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.fill;

    const dotCount = 34;
    for (var i = 0; i <= dotCount; i++) {
      final t = i / dotCount;
      final x = horizontalPad + t * usableWidth;
      final y = _ListeningLevelStepperState._waveY(t, size.height);
      canvas.drawCircle(Offset(x, y), 2.2, dotPaint);
    }

    // 2. Filled gradient route up to `progress`
    if (progress <= 0.005) return;

    final path = Path();
    const samples = 60;
    for (var i = 0; i <= samples; i++) {
      final t = (i / samples) * progress;
      final x = horizontalPad + t * usableWidth;
      final y = _ListeningLevelStepperState._waveY(t, size.height);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..color = primaryColor.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawPath(path, glowPaint);

    final rect = Offset.zero & size;
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        colors: [primaryColor, goldColor],
      ).createShader(rect);
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant _WavePathPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.goldColor != goldColor;
  }
}
