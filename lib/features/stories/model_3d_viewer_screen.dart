import 'dart:async';

import 'package:maharashtra_uncovered/core/api/api_client.dart';
import 'package:maharashtra_uncovered/core/api/models.dart';
import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/circle_icon_button.dart';
import 'package:maharashtra_uncovered/core/widgets/model_3d_loading.dart';
import 'package:maharashtra_uncovered/core/widgets/model_3d_view.dart';
import 'package:material_ui/material_ui.dart';

/// Full-screen interactive 3D view of a heritage place. Uses a known
/// Sketchfab/GLB model when available and otherwise asks the API to resolve
/// (or generate) one, animating while that happens.
class Model3DViewerScreen extends StatefulWidget {
  const Model3DViewerScreen({super.key, required this.place, this.resolve});

  final HeritagePlace place;

  /// Injectable resolver for tests; defaults to [ApiClient.resolve3D].
  final Future<Model3DResult> Function(String siteId)? resolve;

  @override
  State<Model3DViewerScreen> createState() => _Model3DViewerScreenState();
}

class _Model3DViewerScreenState extends State<Model3DViewerScreen> {
  Model3DResult? _model;
  String? _error;
  bool _generating = false;
  Timer? _poll;
  int _polls = 0;

  @override
  void initState() {
    super.initState();
    final place = widget.place;
    if (place.modelGlbUrl.isNotEmpty) {
      _model = Model3DResult(
        siteId: place.id,
        type: 'glb',
        url: place.modelGlbUrl,
      );
    } else if (place.model3dUrl.isNotEmpty) {
      _model = Model3DResult(
        siteId: place.id,
        type: 'sketchfab',
        embedUrl: place.model3dUrl,
      );
    } else {
      _generating = true;
      _resolve();
    }
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _resolve() async {
    _poll?.cancel();
    try {
      final result = await (widget.resolve ?? ApiClient.instance.resolve3D)(
        widget.place.id,
      );
      if (!mounted) return;
      if (result.isSketchfab || result.isGlb) {
        setState(() {
          _model = result;
          _generating = false;
          _error = null;
        });
        return;
      }
      if (result.isGenerating && _polls < 40) {
        _polls++;
        setState(() {
          _generating = true;
          _error = null;
        });
        final seconds = result.retryAfter.clamp(4, 30);
        _poll = Timer(Duration(seconds: seconds), _resolve);
        return;
      }
      setState(() {
        _generating = false;
        _error = result.isGenerating
            ? 'This one is taking longer than expected. Try again in a bit.'
            : (result.detail?.trim().isNotEmpty ?? false)
            ? result.detail
            : 'No 3D model is available for this place yet.';
      });
    } catch (error) {
      debugPrint('Could not resolve 3D model: $error');
      if (!mounted) return;
      setState(() {
        _generating = false;
        _error = 'Could not reach the 3D service. Check your connection.';
      });
    }
  }

  void _retry() {
    setState(() {
      _polls = 0;
      _error = null;
      _generating = true;
    });
    _resolve();
  }

  @override
  Widget build(BuildContext context) {
    final model = _model;
    return Scaffold(
      backgroundColor: const Color(0xFF1E1714),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: Row(
                children: [
                  CircleIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Back',
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.place.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.heading(
                            size: 20,
                            weight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _generating
                              ? 'Generating a 3D model'
                              : 'Interactive 3D view',
                          style: AppText.body(
                            size: 12,
                            color: const Color(0xB3FFFFFF),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _generating
                  ? Model3DLoading(
                      title: 'Generating the 3D view',
                      subtitle:
                          'Our AI is sculpting ${widget.place.name}.\n'
                          'This can take a minute — it will appear here.',
                    )
                  : model != null
                  ? Model3DView(
                      url: model.isGlb
                          ? model.url!
                          : (model.embedUrl ?? model.url!),
                      isGlb: model.isGlb,
                    )
                  : _ModelUnavailable(message: _error, onRetry: _retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModelUnavailable extends StatelessWidget {
  const _ModelUnavailable({this.message, required this.onRetry});

  final String? message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.threed_rotation,
              size: 42,
              color: Color(0xFFF0C27B),
            ),
            const SizedBox(height: 14),
            Text(
              '3D view not ready',
              style: AppText.heading(
                size: 17,
                weight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message ?? 'No 3D model is available for this place yet.',
              textAlign: TextAlign.center,
              style: AppText.body(
                size: 12.5,
                color: const Color(0xB3FFFFFF),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFF0C27B),
                foregroundColor: AppColors.maroonDark,
                minimumSize: const Size(0, 44),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
