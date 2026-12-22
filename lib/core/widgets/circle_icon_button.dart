import 'package:material_ui/material_ui.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';

/// Frosted circular icon button used over hero images and page headers.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.background = const Color(0xF2FFFFFF),
    this.foreground = AppColors.textPrimary,
    this.size = 42,
    this.iconSize = 21,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;
  final Color background;
  final Color foreground;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final button = DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, size: iconSize, color: foreground),
          ),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

/// Bookmark toggle shown in the top-right corner of detail screens.
class BookmarkButton extends StatefulWidget {
  const BookmarkButton({
    super.key,
    this.initiallySaved = false,
    this.size = 42,
  });

  final bool initiallySaved;
  final double size;

  @override
  State<BookmarkButton> createState() => _BookmarkButtonState();
}

class _BookmarkButtonState extends State<BookmarkButton> {
  late bool _saved = widget.initiallySaved;

  @override
  Widget build(BuildContext context) {
    return CircleIconButton(
      icon: _saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
      tooltip: _saved ? 'Remove bookmark' : 'Save story',
      foreground: _saved ? AppColors.maroon : AppColors.textPrimary,
      size: widget.size,
      onPressed: () {
        setState(() => _saved = !_saved);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              duration: const Duration(seconds: 1),
              content: Text(
                _saved ? 'Saved to your stories' : 'Removed from saved',
              ),
            ),
          );
      },
    );
  }
}
