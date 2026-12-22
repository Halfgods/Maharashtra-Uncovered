import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
import 'package:maharashtra_uncovered/core/data/heritage_repository.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/place_image.dart';
import 'package:material_ui/material_ui.dart';

enum _AudioStatus { idle, loading, ready, error }

/// Narrated story player backed by `GET /stories` (raw MP3 response),
/// styled as a dark full-bleed "now playing" card.
class StoryAudioPlayerCard extends StatefulWidget {
  const StoryAudioPlayerCard({
    super.key,
    required this.place,
    this.autoPlay = false,
  });

  final HeritagePlace place;
  final bool autoPlay;

  @override
  State<StoryAudioPlayerCard> createState() => _StoryAudioPlayerCardState();
}

class _StoryAudioPlayerCardState extends State<StoryAudioPlayerCard> {
  static const _speeds = [1.0, 1.25, 1.5, 1.75];

  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;

  _AudioStatus _status = _AudioStatus.idle;
  bool _isPlaying = false;
  bool _busy = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  double _speed = 1.0;
  String _language = HeritageRepository.instance.storyLanguage;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.autoPlay) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _start();
      });
    }
  }

  @override
  void didUpdateWidget(covariant StoryAudioPlayerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.place.id != widget.place.id) {
      _player?.stop();
      setState(() {
        _status = _AudioStatus.idle;
        _isPlaying = false;
        _busy = false;
        _position = Duration.zero;
        _duration = Duration.zero;
        _error = null;
      });
    }
  }

  @override
  void dispose() {
    _stateSub?.cancel();
    _positionSub?.cancel();
    _durationSub?.cancel();
    _player?.dispose();
    super.dispose();
  }

  AudioPlayer _ensurePlayer() {
    final existing = _player;
    if (existing != null) return existing;
    final player = AudioPlayer();
    _player = player;
    _stateSub = player.playerStateStream.listen((state) {
      if (!mounted) return;
      setState(() {
        _isPlaying =
            state.playing && state.processingState != ProcessingState.completed;
        if (state.processingState == ProcessingState.completed) {
          _status = _AudioStatus.ready;
          _position = _duration;
        }
      });
    });
    _positionSub = player.positionStream.listen((position) {
      if (!mounted) return;
      setState(() => _position = position);
    });
    _durationSub = player.durationStream.listen((duration) {
      if (!mounted || duration == null) return;
      setState(() => _duration = duration);
    });
    return player;
  }

  Future<void> _start({bool refresh = false}) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _status = _AudioStatus.loading;
      _error = null;
    });
    try {
      final player = _ensurePlayer();
      final uri = HeritageRepository.instance.storyUri(
        widget.place,
        lang: _language,
        refresh: refresh,
      );
      final duration = await player.setUrl(uri.toString());
      await player.setSpeed(_speed);
      if (!mounted) return;
      setState(() {
        _status = _AudioStatus.ready;
        _busy = false;
        _duration = duration ?? player.duration ?? Duration.zero;
        _position = Duration.zero;
      });
      await player.play();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _AudioStatus.error;
        _busy = false;
        _error = 'Could not load the narration. Check your connection and try again.';
      });
    }
  }

  Future<void> _togglePlayback() async {
    if (_busy) return;
    if (_status == _AudioStatus.idle || _status == _AudioStatus.error) {
      await _start();
      return;
    }
    final player = _player;
    if (player == null) {
      await _start();
      return;
    }
    if (_isPlaying) {
      await player.pause();
      return;
    }
    if (_duration > Duration.zero && _position >= _duration) {
      await player.seek(Duration.zero);
    }
    await player.play();
  }

  Future<void> _setSpeed(double speed) async {
    setState(() => _speed = speed);
    await _player?.setSpeed(speed);
  }

  Future<void> _cycleSpeed() async {
    final index = _speeds.indexOf(_speed);
    await _setSpeed(_speeds[(index + 1) % _speeds.length]);
  }

  Future<void> _previous() async {
    if (_busy) return;
    if (_status == _AudioStatus.idle || _status == _AudioStatus.error) {
      await _start();
      return;
    }
    setState(() => _position = Duration.zero);
    await _player?.seek(Duration.zero);
  }

  Future<void> _selectLanguage(String language) async {
    if (language == _language) return;
    HeritageRepository.instance.storyLanguage = language;
    setState(() => _language = language);
    if (_status != _AudioStatus.idle && !_busy) {
      await _start();
    }
  }

  Future<void> _cycleLanguage() async {
    if (_busy) return;
    final keys = HeritageRepository.storyLanguages.keys.toList();
    final index = keys.indexOf(_language);
    await _selectLanguage(keys[(index + 1) % keys.length]);
  }

  Future<void> _seek(double milliseconds) async {
    final target = Duration(milliseconds: milliseconds.round());
    setState(() => _position = target);
    await _player?.seek(target);
  }

  String _format(Duration duration) {
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String get _quote {
    final didYouKnow = widget.place.didYouKnow.trim();
    if (didYouKnow.isNotEmpty) return didYouKnow;
    final description = widget.place.description.trim();
    if (description.isNotEmpty) return description;
    return 'Listen to the story of ${widget.place.name}';
  }

  @override
  Widget build(BuildContext context) {
    final durationMs = _duration.inMilliseconds;
    final maxMs = durationMs > 0 ? durationMs.toDouble() : 1.0;
    final valueMs = _position.inMilliseconds
        .clamp(0, durationMs > 0 ? durationMs : 0)
        .toDouble();
    final loading = _status == _AudioStatus.loading;
    final languageLabel =
        HeritageRepository.storyLanguages[_language] ?? _language;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        children: [
          Positioned.fill(
            child: PlaceImage(widget.place.image, fit: BoxFit.cover),
          ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x99181210),
                    Color(0xCC1B1210),
                    Color(0xF2160F0D),
                  ],
                  stops: [0.0, 0.45, 1.0],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Listen to the story',
                        style: AppText.body(
                          size: 11.5,
                          weight: FontWeight.w600,
                          color: const Color(0xE6FFFFFF),
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0x24FFFFFF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$languageLabel • ${_speed}x',
                        style: AppText.body(
                          size: 10.5,
                          weight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 92),
                Text(
                  _quote,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style:
                      AppText.heading(
                        size: 20,
                        weight: FontWeight.w600,
                        color: Colors.white,
                        height: 1.28,
                      ).copyWith(
                        shadows: const [
                          Shadow(
                            color: Color(0x99000000),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: PlaceImage(
                        widget.place.image,
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.place.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(
                              size: 14.5,
                              weight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            loading
                                ? 'Creating your narration…'
                                : 'AI narration • $languageLabel',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(
                              size: 11.5,
                              color: const Color(0xBFFFFFFF),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (loading)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    else if (_status == _AudioStatus.ready)
                      const Icon(
                        Icons.check_circle_rounded,
                        color: Color(0xFF1DB954),
                        size: 22,
                      )
                    else if (_status == _AudioStatus.error)
                      const Icon(
                        Icons.error_outline_rounded,
                        color: Color(0xFFFF8A80),
                        size: 22,
                      )
                    else
                      const Icon(
                        Icons.headphones_rounded,
                        color: Color(0x99FFFFFF),
                        size: 20,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      _format(_position),
                      style: AppText.body(
                        size: 10.5,
                        color: const Color(0xBFFFFFFF),
                        weight: FontWeight.w500,
                      ),
                    ),
                    Expanded(
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 3,
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 5.5,
                            disabledThumbRadius: 4,
                          ),
                          overlayShape: const RoundSliderOverlayShape(
                            overlayRadius: 13,
                          ),
                          activeTrackColor: Colors.white,
                          inactiveTrackColor: const Color(0x3DFFFFFF),
                          thumbColor: Colors.white,
                          disabledActiveTrackColor: const Color(0x66FFFFFF),
                          disabledInactiveTrackColor: const Color(0x29FFFFFF),
                          disabledThumbColor: const Color(0x99FFFFFF),
                          overlayColor: const Color(0x1FFFFFFF),
                        ),
                        child: Slider(
                          value: valueMs,
                          max: maxMs,
                          onChanged:
                              _status == _AudioStatus.ready && durationMs > 0
                              ? _seek
                              : null,
                        ),
                      ),
                    ),
                    Text(
                      _format(_duration),
                      style: AppText.body(
                        size: 10.5,
                        color: const Color(0xBFFFFFFF),
                        weight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _PlayerIconButton(
                      icon: Icons.translate_rounded,
                      tooltip: 'Narration language: $languageLabel',
                      onTap: _busy ? null : _cycleLanguage,
                    ),
                    _PlayerIconButton(
                      icon: Icons.skip_previous_rounded,
                      tooltip: 'Restart narration',
                      size: 28,
                      onTap: _busy ? null : _previous,
                    ),
                    Semantics(
                      button: true,
                      label: loading
                          ? 'Loading narration'
                          : _isPlaying
                          ? 'Pause narration'
                          : 'Play narration',
                      child: Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: loading ? null : _togglePlayback,
                          child: SizedBox(
                            width: 56,
                            height: 56,
                            child: loading
                                ? const Padding(
                                    padding: EdgeInsets.all(16),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.4,
                                      color: AppColors.maroon,
                                    ),
                                  )
                                : Icon(
                                    _isPlaying
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    size: 34,
                                    color: const Color(0xFF1B1210),
                                  ),
                          ),
                        ),
                      ),
                    ),
                    _PlayerIconButton(
                      icon: Icons.skip_next_rounded,
                      tooltip: 'Playback speed: ${_speed}x',
                      size: 28,
                      onTap: _busy ? null : _cycleSpeed,
                    ),
                    _PlayerIconButton(
                      icon: Icons.refresh_rounded,
                      tooltip: 'Regenerate narration',
                      onTap: loading ? null : () => _start(refresh: true),
                    ),
                  ],
                ),
                if (_status == _AudioStatus.error && _error != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
                    decoration: BoxDecoration(
                      color: const Color(0x24FFFFFF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(
                            Icons.error_outline_rounded,
                            size: 15,
                            color: Color(0xFFFFB4AB),
                          ),
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            _error!,
                            style: AppText.body(
                              size: 11.5,
                              color: Colors.white,
                              height: 1.35,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _start(),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 30),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            textStyle: AppText.body(
                              size: 12,
                              weight: FontWeight.w600,
                            ),
                          ),
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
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

class _PlayerIconButton extends StatelessWidget {
  const _PlayerIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.size = 21,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(
              icon,
              size: size,
              color: onTap == null
                  ? const Color(0x4DFFFFFF)
                  : const Color(0xE6FFFFFF),
            ),
          ),
        ),
      ),
    );
  }
}
