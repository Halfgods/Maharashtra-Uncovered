import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/place_image.dart';
import 'package:material_ui/material_ui.dart';

const List<double> _sepiaGrayscaleMatrix = <double>[
  0.30, 0.59, 0.11, 0, 12, //
  0.26, 0.52, 0.10, 0, 8, //
  0.20, 0.40, 0.08, 0, 2, //
  0, 0, 0, 1, 0, //
];

/// Draggable split comparison between an archival photo and the present day.
class ThenNowCompare extends StatefulWidget {
  const ThenNowCompare({
    super.key,
    required this.thenImage,
    required this.nowImage,
    this.borderRadius = 22,
  });

  final String thenImage;
  final String nowImage;
  final double borderRadius;

  @override
  State<ThenNowCompare> createState() => _ThenNowCompareState();
}

class _ThenNowCompareState extends State<ThenNowCompare> {
  double _position = 0.5;

  void _updateFromLocal(double dx, double width) {
    if (width <= 0) return;
    setState(() => _position = (dx / width).clamp(0.05, 0.95));
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.15,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final split = width * _position;
          return ClipRRect(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) =>
                  _updateFromLocal(details.localPosition.dx, width),
              onHorizontalDragUpdate: (details) =>
                  _updateFromLocal(details.localPosition.dx, width),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PlaceImage(widget.nowImage, fit: BoxFit.cover),
                  ClipRect(
                    clipper: _LeftClipper(split),
                    child: ColorFiltered(
                      colorFilter: const ColorFilter.matrix(
                        _sepiaGrayscaleMatrix,
                      ),
                      child: PlaceImage(widget.thenImage, fit: BoxFit.cover),
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x33000000),
                          Colors.transparent,
                          Color(0x66000000),
                        ],
                        stops: [0, 0.35, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: _CompareBadge(
                      label: 'THEN',
                      background: const Color(0x8017110F),
                      foreground: Colors.white,
                    ),
                  ),
                  Positioned(
                    right: 12,
                    top: 12,
                    child: _CompareBadge(
                      label: 'NOW',
                      background: const Color(0xF2FFFDF8),
                      foreground: const Color(0xFF1B1210),
                    ),
                  ),
                  Positioned(
                    left: split - 1,
                    top: 0,
                    bottom: 0,
                    child: Container(width: 2, color: Colors.white),
                  ),
                  Positioned(
                    left: split - 24,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x59000000),
                              blurRadius: 12,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.swap_horiz_rounded,
                          size: 26,
                          color: Color(0xFF1B1210),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 12,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xB317110F),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0x33FFFFFF)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.swipe_rounded,
                              size: 13,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Drag to compare',
                              style: AppText.body(
                                size: 11,
                                weight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CompareBadge extends StatelessWidget {
  const _CompareBadge({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x33FFFFFF)),
      ),
      child: Text(
        label,
        style: AppText.body(
          size: 10,
          weight: FontWeight.w700,
          color: foreground,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _LeftClipper extends CustomClipper<Rect> {
  const _LeftClipper(this.width);

  final double width;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, width, size.height);

  @override
  bool shouldReclip(covariant _LeftClipper oldClipper) =>
      oldClipper.width != width;
}

/// Full-screen version of the then/now comparison.
class ThenNowFullscreenScreen extends StatelessWidget {
  const ThenNowFullscreenScreen({
    super.key,
    required this.title,
    required this.thenImage,
    required this.nowImage,
    this.description = '',
  });

  final String title;
  final String thenImage;
  final String nowImage;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF120D0B),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: [
                  Material(
                    color: const Color(0x1FFFFFFF),
                    shape: const CircleBorder(
                      side: BorderSide(color: Color(0x33FFFFFF)),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'THEN  →  NOW',
                          style: AppText.body(
                            size: 10.5,
                            weight: FontWeight.w700,
                            color: const Color(0xFFE3B77A),
                            letterSpacing: 1.6,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.heading(
                            size: 18,
                            weight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ThenNowCompare(thenImage: thenImage, nowImage: nowImage),
                    const SizedBox(height: 16),
                    if (description.trim().isNotEmpty)
                      Text(
                        description,
                        style: AppText.body(
                          size: 13.5,
                          color: const Color(0xE6FFFFFF),
                          height: 1.55,
                        ),
                      ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0x0FFFFFFF),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0x26FFFFFF)),
                      ),
                      child: Text(
                        'Archival and present-day photographs can differ in angle, season and quality.',
                        style: AppText.body(
                          size: 11.5,
                          color: const Color(0xB3FFFFFF),
                          height: 1.45,
                        ),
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
