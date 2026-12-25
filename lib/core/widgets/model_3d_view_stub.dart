import 'package:material_ui/material_ui.dart';

/// Placeholder used only when no platform-specific viewer is compiled in.
class Model3DView extends StatelessWidget {
  const Model3DView({
    super.key,
    required this.url,
    this.isGlb = false,
    required this.onError,
  });

  final String url;
  final bool isGlb;
  final VoidCallback onError;

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFF1E1714),
      child: Center(child: Icon(Icons.threed_rotation, color: Colors.white54)),
    );
  }
}
