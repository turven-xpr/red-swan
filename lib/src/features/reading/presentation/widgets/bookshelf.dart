import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';

import 'book_sounds.dart';
import 'flight_path_rail.dart';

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
    this.isDownloaded = false,
    this.isDownloading = false,
    this.onDownloadTap,
  });

  final String id;
  final String title;
  final String? author;
  final String? badge;
  final String? coverImageUrl;
  final Color color;
  final Color? textColor;
  final double thickness;
  final bool isDownloaded;
  final bool isDownloading;
  final VoidCallback? onDownloadTap;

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
    this.booksPerShelf = 4,
    this.shelfTitles,
    this.shelfSubtitles,
    this.activeShelfIndex = 0,
    this.onShelfTap,
    this.shelfKeys,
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
  final int booksPerShelf;
  final List<String>? shelfTitles;
  final List<String>? shelfSubtitles;
  final int activeShelfIndex;
  final ValueChanged<int>? onShelfTap;
  final List<GlobalKey>? shelfKeys;
  final bool sound;
  final String semanticLabel;

  @override
  State<Bookshelf> createState() => _BookshelfState();
}

class _BookshelfState extends State<Bookshelf>
    with SingleTickerProviderStateMixin {
  /// Tracks which book is pulled out (showing its cover) on each shelf index.
  /// Defaults to the first book on every shelf.
  final Map<int, String?> _openPerShelf = {};
  String? _hoveredId;
  BookSounds? _sounds;
  late final AnimationController _planeAnim;
  double _planePos = 0;
  double _planeFrom = 0;
  double _planeTo = 0;
  int _planeDir = 1;

  String? _openIdForShelf(int shelfIndex, List<BookshelfBook> shelfBooks) {
    if (shelfBooks.isEmpty) return null;
    if (_openPerShelf.containsKey(shelfIndex)) {
      final saved = _openPerShelf[shelfIndex];
      if (saved == null || shelfBooks.any((b) => b.id == saved)) {
        return saved;
      }
    }
    // Default: first book on every shelf shows its front cover
    return shelfBooks.first.id;
  }

  BookSounds? _ensureSounds() {
    if (!widget.sound) return null;
    return _sounds ??= BookSounds();
  }

  @override
  void initState() {
    super.initState();
    _planePos = widget.activeShelfIndex.toDouble();
    _planeTo = _planePos;
    _planeAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    )..addListener(() {
        final t = Curves.easeInOutCubic.transform(_planeAnim.value);
        setState(() {
          _planePos = _planeFrom + (_planeTo - _planeFrom) * t;
        });
      });
  }

  @override
  void didUpdateWidget(covariant Bookshelf oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sound && !widget.sound) {
      _sounds?.dispose();
      _sounds = null;
    }
    if (widget.activeShelfIndex != oldWidget.activeShelfIndex) {
      final target = widget.activeShelfIndex.toDouble();
      if ((target - _planePos).abs() > 0.01) {
        _planeDir = target < _planePos ? -1 : 1;
      }
      _planeFrom = _planePos;
      _planeTo = target;
      _planeAnim.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _planeAnim.dispose();
    _sounds?.dispose();
    _sounds = null;
    super.dispose();
  }

  void _toggleBook(int shelfIndex, String id, String? currentOpenId) {
    final next = currentOpenId == id ? null : id;
    setState(() {
      _openPerShelf[shelfIndex] = next;
    });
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
    final allBooks = widget.books;
    final perShelf = widget.booksPerShelf < 1 ? 1 : widget.booksPerShelf;

    final shelves = <List<BookshelfBook>>[];
    for (var i = 0; i < allBooks.length; i += perShelf) {
      final end = (i + perShelf).clamp(0, allBooks.length);
      shelves.add(allBooks.sublist(i, end));
    }

    final hasFlightPath =
        widget.shelfTitles != null && widget.shelfTitles!.isNotEmpty;
    final pageBg = isDark ? const Color(0xFF141418) : const Color(0xFFF8F9FD);
    final planeColor = isDark ? Colors.white : const Color(0xFF171717);
    final lineVisited = isDark ? const Color(0xFF52525B) : const Color(0xFFA1A1AA);
    final lineFuture = isDark ? const Color(0xFF3F3F46) : const Color(0xFFD4D4D8);
    final contrailColor = isDark ? const Color(0xFFF4F4F5) : const Color(0xFF18181B);
    final nodeVisited = isDark ? const Color(0xFF71717A) : const Color(0xFF71717A);
    final nodeFuture = isDark ? const Color(0xFF52525B) : const Color(0xFFA1A1AA);

    return Semantics(
      label: widget.semanticLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var s = 0; s < shelves.length; s++)
            Container(
              key: (widget.shelfKeys != null && s < widget.shelfKeys!.length)
                  ? widget.shelfKeys![s]
                  : null,
              child: hasFlightPath
                  ? IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Left vertical flight-path rail connecting shelves
                          SizedBox(
                            width: 30,
                            child: CustomPaint(
                              painter: ShelfFlightPathPainter(
                                isFirst: s == 0,
                                isLast: s == shelves.length - 1,
                                waypointY: 18.0,
                                shelfIndex: s,
                                planeShelfPos: _planePos,
                                direction: _planeDir,
                                planeColor: planeColor,
                                lineVisited: lineVisited,
                                lineFuture: lineFuture,
                                contrailColor: contrailColor,
                                nodeVisited: nodeVisited,
                                nodeFuture: nodeFuture,
                                nodeFillColor: pageBg,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                bottom: s < shelves.length - 1 ? 18 : 0,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () => widget.onShelfTap?.call(s),
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        4,
                                        6,
                                        16,
                                        2,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  s < widget.shelfTitles!.length
                                                      ? widget.shelfTitles![s]
                                                      : 'Shelf ${s + 1}',
                                                  style: TextStyle(
                                                    fontSize: 15,
                                                    fontWeight: s ==
                                                            widget
                                                                .activeShelfIndex
                                                        ? FontWeight.w800
                                                        : FontWeight.w600,
                                                    letterSpacing: -0.2,
                                                    color: s ==
                                                            widget
                                                                .activeShelfIndex
                                                        ? (isDark
                                                            ? Colors.white
                                                            : const Color(
                                                                0xFF171717,
                                                              ))
                                                        : (isDark
                                                            ? Colors.white60
                                                            : const Color(
                                                                0xFF737373,
                                                              )),
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                '${shelves[s].length}',
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: isDark
                                                      ? Colors.white38
                                                      : Colors.black45,
                                                ),
                                              ),
                                            ],
                                          ),
                                          if (widget.shelfSubtitles != null &&
                                              s < widget.shelfSubtitles!.length)
                                            Padding(
                                              padding:
                                                  const EdgeInsets.only(top: 2),
                                              child: Text(
                                                widget.shelfSubtitles![s],
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  height: 1.3,
                                                  color: isDark
                                                      ? Colors.white54
                                                      : const Color(0xFF737373),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  _buildShelfRow(
                                    shelfIndex: s,
                                    books: shelves[s],
                                    openId: _openIdForShelf(s, shelves[s]),
                                    coverWidth: coverWidth,
                                    isDark: isDark,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Padding(
                      padding: EdgeInsets.only(top: s > 0 ? 18 : 0),
                      child: _buildShelfRow(
                        shelfIndex: s,
                        books: shelves[s],
                        openId: _openIdForShelf(s, shelves[s]),
                        coverWidth: coverWidth,
                        isDark: isDark,
                      ),
                    ),
            ),
        ],
      ),
    );
  }

  Widget _buildShelfRow({
    required int shelfIndex,
    required List<BookshelfBook> books,
    required String? openId,
    required double coverWidth,
    required bool isDark,
  }) {
    return Column(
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
                    onTap: () => _toggleBook(shelfIndex, books[i].id, openId),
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
    final hasCover =
        book.coverImageUrl != null && book.coverImageUrl!.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: book.color,
        borderRadius: BorderRadius.circular(2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Derive the spine's exact color directly from its cover artwork
          // (blurred so zero cover text leaks through).
          if (hasCover)
            ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Image.network(
                book.coverImageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => ColoredBox(color: book.color),
                loadingBuilder: (_, child, progress) {
                  if (progress == null) return child;
                  return ColoredBox(color: book.color);
                },
              ),
            ),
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
          // Subtle top and bottom embossed bands
          Positioned(
            top: 10,
            left: 0,
            right: 0,
            height: 1,
            child: Container(color: Colors.white.withValues(alpha: 0.22)),
          ),
          Positioned(
            bottom: 10,
            left: 0,
            right: 0,
            height: 1,
            child: Container(color: Colors.white.withValues(alpha: 0.22)),
          ),
          // Book title only on the spine (vertical)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 4),
            child: Center(
              child: RotatedBox(
                quarterTurns: 1,
                child: Text(
                  book.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'serif',
                    color: Colors.white,
                    height: 1.0,
                    shadows: [
                      Shadow(
                        color: Color(0x99000000),
                        blurRadius: 4,
                        offset: Offset(0, 1),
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
          // Offline download button (visible only when the front cover is shown)
          if (book.onDownloadTap != null)
            Positioned(
              right: 8,
              bottom: 8,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: book.isDownloading ? null : book.onDownloadTap,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: book.isDownloaded
                        ? const Color(0xFF16A34A)
                        : Colors.black.withValues(alpha: 0.62),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.82),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.28),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: book.isDownloading
                        ? const SizedBox(
                            width: 13,
                            height: 13,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            book.isDownloaded
                                ? LucideIcons.check
                                : LucideIcons.download,
                            size: 14,
                            color: Colors.white,
                          ),
                  ),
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
