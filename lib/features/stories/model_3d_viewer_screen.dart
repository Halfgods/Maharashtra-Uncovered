import 'dart:async';

import 'package:maharashtra_uncovered/core/api/api_client.dart';
import 'package:maharashtra_uncovered/core/api/models.dart';
import 'package:maharashtra_uncovered/core/api/view_3d_client.dart';
import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/circle_icon_button.dart';
import 'package:maharashtra_uncovered/core/widgets/model_3d_loading.dart';
import 'package:maharashtra_uncovered/core/widgets/model_3d_view.dart';
import 'package:material_ui/material_ui.dart';

/// Follows one FastAPI job over a socket, switching to GET only if that
/// connection ends before the model is ready.
class Model3DViewerScreen extends StatefulWidget {
  const Model3DViewerScreen({
    super.key,
    required this.place,
    this.watch,
    this.resolve,
  });

  final HeritagePlace place;

  final Stream<Model3DResult> Function(String siteId)? watch;
  final Future<Model3DResult> Function(String siteId)? resolve;

  @override
  State<Model3DViewerScreen> createState() => _Model3DViewerScreenState();
}

class _Model3DViewerScreenState extends State<Model3DViewerScreen> {
  Model3DResult? _model;
  String? _error;
  bool _generating = false;
  StreamSubscription<Model3DResult>? _updates;
  Timer? _deadline;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Model3DResult? get _knownEmbed {
    final place = widget.place;
    if (!View3DClient.isSketchfab(Uri.tryParse(place.model3dUrl))) return null;
    return Model3DResult(
      siteId: place.id,
      type: 'sketchfab',
      embedUrl: place.model3dUrl,
    );
  }

  void _start() {
    // Bundled entries can have a Sketchfab embed but no Mongo ID.
    if (!View3DClient.isSiteId(widget.place.id)) {
      _model = _knownEmbed;
      if (_model != null) return;
    }
    _deadline = Timer(const Duration(minutes: 15), () {
      _fail(
        'The model is taking longer than expected. Check back in a few minutes.',
      );
    });
    if (widget.resolve != null && widget.watch == null) {
      _resolve();
      return;
    }
    final watch = widget.watch ?? ApiClient.instance.watch3D;
    _updates = watch(widget.place.id).listen(
      _accept,
      onError: (Object _) => _resolve(),
      onDone: _resolve,
      cancelOnError: true,
    );
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  void _stop() {
    _deadline?.cancel();
    _deadline = null;
    _poll?.cancel();
    _updates?.cancel();
    _updates = null;
  }

  void _accept(Model3DResult result) {
    if (_deadline == null) return;
    if (result.isGenerating) {
      if (!_generating) setState(() => _generating = true);
      return;
    }
    if (!result.isSketchfab && !result.isGlb) {
      _fail(result.detail ?? 'No 3D model is available for this place yet.');
      return;
    }
    _stop();
    setState(() {
      _model = result;
      _generating = false;
    });
  }

  void _fail(String message) {
    _stop();
    setState(() {
      _generating = false;
      _error = message;
    });
  }

  Future<void> _resolve() async {
    final attempt = _deadline;
    if (attempt == null) return;
    try {
      final result = await (widget.resolve ?? ApiClient.instance.resolve3D)(
        widget.place.id,
      );
      if (_deadline != attempt) return;
      _accept(result);
      if (result.isGenerating) {
        final seconds = result.retryAfter.clamp(4, 30);
        _poll = Timer(Duration(seconds: seconds), _resolve);
      }
    } catch (error) {
      if (_deadline != attempt) return;
      // A public Sketchfab embed still works if the laptop is disconnected.
      final embed = _knownEmbed;
      if (embed != null) {
        _accept(embed);
        return;
      }
      _fail(switch (error) {
        ApiException() => error.message,
        TimeoutException() =>
          'The 3D service took too long to respond. Try again.',
        FormatException() =>
          'The 3D service returned an invalid model. Try again later.',
        _ => 'Could not reach the 3D service. Check your connection.',
      });
    }
  }

  void _renderFailed() {
    final model = _model;
    if (!mounted || model == null) return;
    final backup = model.fallbackUrl;
    if (model.isGlb && backup != null && backup != model.url) {
      // Try the saved FastAPI file once if the CDN copy is unavailable.
      setState(() {
        _model = Model3DResult(siteId: model.siteId, type: 'glb', url: backup);
      });
      return;
    }
    _fail('The model could not load. Check your connection and try again.');
  }

  void _retry() {
    if (_deadline != null) return;
    setState(() {
      _model = null;
      _error = null;
    });
    _start();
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
              child: _error != null
                  ? _ModelUnavailable(message: _error, onRetry: _retry)
                  : model == null
                  ? Model3DLoading(
                      title: _generating
                          ? 'Generating the 3D view'
                          : 'Finding the 3D view',
                      subtitle: _generating
                          ? 'Creating a model of ${widget.place.name}. This can take a few minutes.'
                          : 'Checking for an available model…',
                    )
                  : Model3DView(
                      key: ValueKey(model.embedUrl ?? model.url),
                      url: model.isGlb
                          ? model.url!
                          : (model.embedUrl ?? model.url!),
                      isGlb: model.isGlb,
                      onError: _renderFailed,
                    ),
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
