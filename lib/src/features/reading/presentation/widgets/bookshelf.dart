import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'book_sounds.dart';

/// Data model for a single book rendered on [Bookshelf].
class BookshelfBook {
  const BookshelfBook({
    required this.id,
    required this.title,
    required this.color,
    this.author,
    this.badge,
    this.coverImageUrl,
    this.textColor,
    this.thickness = 44,
  });

  final String id;
  final String title;
  final String? author;
  final String? badge;
  final String? coverImageUrl;
  final Color color;
  final Color? textColor;
  final double thickness;

  /// Picks a high-contrast foreground color from [color] luminance.
  Color get resolvedTextColor {
    if (textColor != null) return textColor!;
    return color.computeLuminance() > 0.5 ? const Color(0xFF1C1917) : const Color(0xFFFAFAF9);
  }
}

/// Interactive 3D-style bookshelf ported from the React/Framer Motion design.
///
/// Books stand spine-out in a row. Tapping a spine pulls it forward, smoothly
/// slides neighboring books apart, and rotates the book from spine to front
/// cover with realistic lighting/shading and a soft shadow pool underneath.
class Bookshelf extends StatefulWidget {
  const Bookshelf({
    super.key,
    required this.books,
    this.value,
    this.defaultValue,
    this.onValueChange,
    this.onBookDoubleTap,
    this.height = 240,
    this.coverRatio = 0.68,
    this.gap = 5,
    this.openGap = 18,
    this.sound = true,
    this.semanticLabel = 'Bookshelf',
  });

  final List<BookshelfBook> books;
  final String? value;
  final String? defaultValue;
  final ValueChanged<String?>? onValueChange;
  final ValueChanged<String>? onBookDoubleTap;
  final double height;
  final double coverRatio;
  final double gap;
  final double openGap;
  final bool sound;
  final String semanticLabel;

  @override
  State<Bookshelf> createState() => _BookshelfState();
}

class _BookshelfState extends State<Bookshelf> {
  String? _uncontrolledId;
  String? _hoveredId;
  BookSounds? _sounds;

  String? get _openId => widget.value ?? _uncontrolledId;

  BookSounds? _ensureSounds() {
    if (!widget.sound) return null;
    return _sounds ??= BookSounds();
  }

  @override
  void initState() {
    super.initState();
    _uncontrolledId = widget.defaultValue;
  }

  @override
  void didUpdateWidget(covariant Bookshelf oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sound && !widget.sound) {
      _sounds?.dispose();
      _sounds = null;
    }
  }

  @override
  void dispose() {
    _sounds?.dispose();
    _sounds = null;
    super.dispose();
  }

  void _toggleBook(String id) {
    final next = _openId == id ? null : id;
    if (widget.value == null) {
      setState(() => _uncontrolledId = next);
    }
    if (next == null) {
      _ensureSounds()?.push();
    } else {
      _ensureSounds()?.pull();
    }
    widget.onValueChange?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final coverWidth = (widget.height * widget.coverRatio).roundToDouble();
    final books = widget.books;
    final openId = _openId;

    return Semantics(
      label: widget.semanticLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < books.length; i++) ...[
                    if (i > 0)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 380),
                        curve: const Cubic(0.16, 1, 0.3, 1),
                        width: (books[i].id == openId || books[i - 1].id == openId)
                            ? widget.openGap
                            : widget.gap,
                      ),
                    _BookItem(
                      book: books[i],
                      isOpen: books[i].id == openId,
                      isHovered: _hoveredId == books[i].id,
                      height: widget.height,
                      coverWidth: coverWidth,
                      onTap: () => _toggleBook(books[i].id),
                      onDoubleTap: widget.onBookDoubleTap == null
                          ? null
                          : () {
                              _ensureSounds()?.pull();
                              widget.onBookDoubleTap!.call(books[i].id);
                            },
                      onHoverChanged: (hovering) {
                        if (hovering && books[i].id != openId) {
                          _ensureSounds()?.tap();
                        }
                        setState(() {
                          if (hovering) {
                            _hoveredId = books[i].id;
                          } else if (_hoveredId == books[i].id) {
                            _hoveredId = null;
                          }
                        });
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          // Subtle wooden/neutral shelf ledge beneath the books
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            height: 10,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? const [Color(0xFF33333D), Color(0xFF222229)]
                    : const [Color(0xFFE6DFD5), Color(0xFFD2C7B8)],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.14),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookItem extends StatefulWidget {
  const _BookItem({
    required this.book,
    required this.isOpen,
    required this.isHovered,
    required this.height,
    required this.coverWidth,
    required this.onTap,
    this.onDoubleTap,
    required this.onHoverChanged,
  });

  final BookshelfBook book;
  final bool isOpen;
  final bool isHovered;
  final double height;
  final double coverWidth;
  final VoidCallback onTap;
  final VoidCallback? onDoubleTap;
  final ValueChanged<bool> onHoverChanged;

  @override
  State<_BookItem> createState() => _BookItemState();
}

class _BookItemState extends State<_BookItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _turn;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
      value: widget.isOpen ? 1.0 : 0.0,
    );
    _turn = CurvedAnimation(
      parent: _controller,
      curve: const Cubic(0.16, 1, 0.3, 1),
      reverseCurve: const Cubic(0.16, 1, 0.3, 1),
    );
  }

  @override
  void didUpdateWidget(covariant _BookItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isOpen != widget.isOpen) {
      if (widget.isOpen) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final textColor = book.resolvedTextColor;
    final liftY = widget.isOpen
        ? -10.0
        : (widget.isHovered ? -8.0 : 0.0);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => widget.onHoverChanged(true),
      onExit: (_) => widget.onHoverChanged(false),
      child: GestureDetector(
        onTap: widget.onTap,
        onDoubleTap: widget.onDoubleTap,
        child: Semantics(
          button: true,
          selected: widget.isOpen,
          label: book.author != null ? '${book.title} by ${book.author}' : book.title,
          child: AnimatedBuilder(
            animation: _turn,
            builder: (context, _) {
              final t = _turn.value;
              final currentWidth =
                  book.thickness + (widget.coverWidth - book.thickness) * t;
              final showCover = t >= 0.48;
              final faceProgress = showCover
                  ? ((t - 0.48) / 0.52).clamp(0.0, 1.0)
                  : (1.0 - (t / 0.48)).clamp(0.0, 1.0);
              final angle = showCover
                  ? (1.0 - faceProgress) * (math.pi / 2)
                  : -(1.0 - faceProgress) * (math.pi / 2);
              final shadeOpacity = (1.0 - faceProgress) * 0.42;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                curve: const Cubic(0.16, 1, 0.3, 1),
                transform: Matrix4.translationValues(0, liftY, 0),
                width: currentWidth,
                height: widget.height,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Soft shadow pool under the open book
                    if (t > 0.05)
                      Positioned(
                        left: -4,
                        right: -4,
                        bottom: -12,
                        height: 22,
                        child: Opacity(
                          opacity: t,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                radius: 0.7,
                                colors: [
                                  Colors.black.withValues(alpha: 0.38),
                                  Colors.black.withValues(alpha: 0.0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    // 3D turning face (spine -> front cover)
                    Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0014)
                        ..rotateY(angle),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          showCover
                              ? _CoverFace(
                                  book: book,
                                  textColor: textColor,
                                )
                              : _SpineFace(
                                  book: book,
                                  textColor: textColor,
                                ),
                          if (shadeOpacity > 0.01)
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: shadeOpacity),
                                borderRadius: BorderRadius.circular(showCover ? 4 : 2),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SpineFace extends StatelessWidget {
  const _SpineFace({
    required this.book,
    required this.textColor,
  });

  final BookshelfBook book;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: book.color,
        borderRadius: BorderRadius.circular(2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Rounded cloth highlight + edge shade
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                stops: [0.0, 0.28, 0.55, 1.0],
                colors: [
                  Color(0x47000000),
                  Color(0x24FFFFFF),
                  Color(0x00FFFFFF),
                  Color(0x38000000),
                ],
              ),
            ),
          ),
          // Top and bottom embossed cloth bands
          Positioned(
            top: 10,
            left: 0,
            right: 0,
            height: 1,
            child: Container(color: textColor.withValues(alpha: 0.30)),
          ),
          Positioned(
            bottom: 10,
            left: 0,
            right: 0,
            height: 1,
            child: Container(color: textColor.withValues(alpha: 0.30)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Column(
              children: [
                if (book.badge != null && book.badge!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      book.badge!,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: textColor.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                Expanded(
                  child: Center(
                    child: RotatedBox(
                      quarterTurns: 1,
                      child: Text(
                        book.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'serif',
                          color: textColor,
                          height: 1.0,
                        ),
                      ),
                    ),
                  ),
                ),
                if (book.author != null && book.author!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: RotatedBox(
                      quarterTurns: 1,
                      child: Text(
                        book.author!.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.5,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w600,
                          color: textColor.withValues(alpha: 0.72),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CoverFace extends StatelessWidget {
  const _CoverFace({
    required this.book,
    required this.textColor,
  });

  final BookshelfBook book;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: book.color,
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(6),
          bottomRight: Radius.circular(6),
          topLeft: Radius.circular(2),
          bottomLeft: Radius.circular(2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (book.coverImageUrl != null && book.coverImageUrl!.isNotEmpty)
            Image.network(
              book.coverImageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _buildTypesetCover(),
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return _buildTypesetCover();
              },
            )
          else
            _buildTypesetCover(),
          // Book hinge shading along the spine edge
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                stops: [0.0, 0.04, 0.07, 0.14],
                colors: [
                  Color(0x59000000),
                  Color(0x1AFFFFFF),
                  Color(0x1F000000),
                  Color(0x00000000),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypesetCover() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (book.badge != null && book.badge!.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: textColor.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                book.badge!,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                  color: textColor,
                ),
              ),
            ),
          const SizedBox(height: 16),
          Text(
            book.title,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              fontFamily: 'serif',
              height: 1.18,
              color: textColor,
            ),
          ),
          const Spacer(),
          if (book.author != null && book.author!.isNotEmpty)
            Text(
              book.author!.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.3,
                color: textColor.withValues(alpha: 0.78),
              ),
            ),
        ],
      ),
    );
  }
}
