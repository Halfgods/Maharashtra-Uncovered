import 'dart:async' show unawaited;
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'app_config.dart';
import 'media_service.dart';

/// View-3D endpoint — Dart port of FastAPI `GET /view-3d` + `WS /view-3d/ws`.
///
/// `get` resolves the best ready model (Sketchfab first, then pre-generated
/// GLB). `watch` is the Serverpod streaming twin of the WebSocket route:
/// it emits the same flag payloads (generating -> ping heartbeats ->
/// glb/sketchfab | failed | unavailable) over Serverpod's managed stream.
///
/// Live generation (OpenCode agent + Sculta via the local Node sidecar)
/// only works where that sidecar runs (local dev via spdev) and only when
/// HERITAGE_ENABLE_GENERATION=1. On Serverpod Cloud it returns
/// `unavailable` and ready models serve normally — same contract as the
/// hosted FastAPI version. Generation completion is recorded through
/// [completeGeneration]/[failGeneration] (called by the finish step).
class View3dEndpoint extends Endpoint {
  static String? _sketchfabEmbedUrl(String url) {
    final m = RegExp(r'([0-9a-f]{32})').firstMatch(url);
    if (m == null) return null;
    return 'https://sketchfab.com/models/${m.group(1)}/embed';
  }

  View3dResult? _readyPayload(HeritageSite site) {
    if (site.sketchfabModel != null && site.sketchfabModel!.isNotEmpty) {
      return View3dResult(
        siteId: site.id!,
        siteName: site.name,
        modelType: 'sketchfab',
        url: site.sketchfabModel,
        embedUrl: _sketchfabEmbedUrl(site.sketchfabModel!),
      );
    }
    if (site.generated3dModel != null && site.generated3dModel!.isNotEmpty) {
      return View3dResult(
        siteId: site.id!,
        siteName: site.name,
        modelType: 'glb',
        url: site.generated3dModel,
        format: 'glb',
      );
    }
    return null;
  }

  Future<GenerationJob?> _latestJob(Session session, int siteId) async {
    return GenerationJob.db.findFirstRow(
      session,
      where: (t) => t.siteId.equals(siteId),
      orderBy: (t) => t.createdAt.desc(),
    );
  }

  Future<bool> _sidecarAvailable() async {
    final url = AppConfig.value(
      'OPENCODE_SIDECAR_URL',
      fallback: 'http://127.0.0.1:4097',
    );
    try {
      final res = await http
          .get(Uri.parse('$url/health'))
          .timeout(const Duration(seconds: 3));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  bool get _generationEnabled =>
      AppConfig.value('HERITAGE_ENABLE_GENERATION') == '1';

  /// Port of `GET /view-3d?id=`.
  Future<View3dResult> get(Session session, int siteId) async {
    final site = await HeritageSite.db.findById(session, siteId);
    if (site == null) {
      throw Exception('site not found: $siteId');
    }
    final ready = _readyPayload(site);
    if (ready != null) return ready;

    final base = View3dResult(
      siteId: site.id!,
      siteName: site.name,
      modelType: 'unavailable',
      detail:
          'no 3D model yet and generation worker (OpenCode+Sculta) not '
          'available on this server',
    );

    if (!_generationEnabled || !await _sidecarAvailable()) return base;

    final job = await _latestJob(session, siteId);
    if (job != null && (job.status == 'queued' || job.status == 'generating')) {
      return View3dResult(
        siteId: site.id!,
        siteName: site.name,
        modelType: 'generating',
        jobId: job.id,
        retryAfter: 15,
      );
    }
    if (job != null && job.status == 'failed') {
      final age = DateTime.now().toUtc().difference(job.updatedAt.toUtc());
      if (age.inSeconds < 120) {
        return View3dResult(
          siteId: site.id!,
          siteName: site.name,
          modelType: 'failed',
          jobId: job.id,
          detail: job.error ?? 'generation failed',
        );
      }
    }

    final jobId = await _triggerGeneration(session, site);
    return View3dResult(
      siteId: site.id!,
      siteName: site.name,
      modelType: 'generating',
      jobId: jobId,
      retryAfter: 15,
    );
  }

  /// Streaming twin of `WS /view-3d/ws?id=`: yields generating, ping
  /// heartbeats (~21s), then the final ready/failed/unavailable payload.
  Stream<View3dResult> watch(Session session, int siteId) async* {
    var current = await get(session, siteId);
    yield current;
    if (current.modelType != 'generating') return;

    final stopwatch = Stopwatch()..start();
    var polls = 0;
    while (stopwatch.elapsed < const Duration(minutes: 15)) {
      await Future<void>.delayed(const Duration(seconds: 3));
      polls++;
      final site = await HeritageSite.db.findById(session, siteId);
      if (site == null) return;
      final ready = _readyPayload(site);
      if (ready != null) {
        yield ready;
        return;
      }
      final job = await _latestJob(session, siteId);
      if (job != null && job.status == 'failed') {
        yield View3dResult(
          siteId: siteId,
          siteName: site.name,
          modelType: 'failed',
          jobId: job.id,
          detail: job.error ?? 'generation failed',
        );
        return;
      }
      if (polls % 7 == 0) {
        yield View3dResult(
          siteId: siteId,
          siteName: site.name,
          modelType: 'generating',
          jobId: current.jobId,
          event: 'ping',
        );
      }
      current = View3dResult(
        siteId: siteId,
        siteName: site.name,
        modelType: 'generating',
        jobId: current.jobId,
      );
    }
    yield View3dResult(
      siteId: siteId,
      siteName: current.siteName,
      modelType: 'failed',
      jobId: current.jobId,
      detail:
          'generation timed out waiting (still running in background; '
          'reconnect to check)',
    );
  }

  Future<bool> _markDone(Session session, int jobId, String url) async {
    final job = await GenerationJob.db.findById(session, jobId);
    if (job == null) return false;
    final now = DateTime.now().toUtc();
    job.status = 'done';
    job.resultUrl = url;
    job.error = null;
    job.updatedAt = now;
    await GenerationJob.db.updateRow(session, job);

    final site = await HeritageSite.db.findById(session, job.siteId);
    if (site != null) {
      site.generated3dModel = url;
      await HeritageSite.db.updateRow(session, site);
    }
    return true;
  }

  Future<bool> _markFailed(Session session, int jobId, String error) async {
    final job = await GenerationJob.db.findById(session, jobId);
    if (job == null) return false;
    job.status = 'failed';
    job.error = error;
    job.updatedAt = DateTime.now().toUtc();
    await GenerationJob.db.updateRow(session, job);
    return true;
  }

  /// Record a finished generation: cache the GLB URL on the site and mark
  /// the job done. Called by the generation finish step (local worker).
  /// Requires the worker secret when HERITAGE_WORKER_SECRET is configured.
  Future<bool> completeGeneration(
    Session session,
    int jobId,
    String glbUrl, {
    String? workerSecret,
  }) async {
    if (!AppConfig.workerAuthorized(workerSecret)) return false;
    return _markDone(session, jobId, glbUrl);
  }

  /// Record a failed generation.
  Future<bool> failGeneration(
    Session session,
    int jobId,
    String error, {
    String? workerSecret,
  }) async {
    if (!AppConfig.workerAuthorized(workerSecret)) return false;
    return _markFailed(session, jobId, error);
  }

  /// Worker finish step: upload the generated GLB bytes to Serverpod
  /// Storage (public bucket) and record the job done — the replacement for
  /// the old Cloudinary `finish_generation.py` flow. Returns the public URL.
  Future<String> uploadGeneration(
    Session session,
    int jobId, {
    required String fileName,
    required ByteData fileData,
    String? workerSecret,
  }) async {
    if (!AppConfig.workerAuthorized(workerSecret)) {
      throw Exception('worker not authorized');
    }
    final job = await GenerationJob.db.findById(session, jobId);
    if (job == null) throw Exception('generation job not found: $jobId');
    final site = await HeritageSite.db.findById(session, job.siteId);
    final slug = MediaService.slugify(site?.name ?? 'site');
    final path = 'heritage_3d_models/$slug-gl$jobId.glb';
    final bytes = fileData.buffer.asUint8List(
      fileData.offsetInBytes,
      fileData.lengthInBytes,
    );
    final stored = await MediaService.storeMediaAtPath(session, bytes, path);
    final url = stored['url']!;
    await _markDone(session, jobId, url);
    return url;
  }

  /// One-shot migration: copy legacy externally-hosted media (the old
  /// Cloudinary GLBs / story MP3s / contribution media still referenced by
  /// seeded rows) into Serverpod Storage and rewrite the stored URLs.
  /// Returns the number of rows migrated. Worker-secret protected.
  Future<int> migrateLegacyMedia(
    Session session, {
    String? workerSecret,
  }) async {
    if (!AppConfig.workerAuthorized(workerSecret)) {
      throw Exception('worker not authorized');
    }
    var migrated = 0;

    Future<String?> copyLegacy(String url, String path) async {
      final res = await http
          .get(Uri.parse(url))
          .timeout(const Duration(minutes: 2));
      if (res.statusCode != 200) return null;
      final stored = await MediaService.storeMediaAtPath(
        session,
        res.bodyBytes,
        path,
      );
      return stored['url'];
    }

    bool isLegacyUrl(String? url) =>
        url != null && url.startsWith('http') && url.contains('cloudinary.com');

    for (final site in await HeritageSite.db.find(session)) {
      final url = site.generated3dModel;
      if (!isLegacyUrl(url)) continue;
      final slug = MediaService.slugify(site.name);
      final newUrl = await copyLegacy(
        url!,
        'heritage_3d_models/$slug-${site.id}.glb',
      );
      if (newUrl != null) {
        site.generated3dModel = newUrl;
        await HeritageSite.db.updateRow(session, site);
        migrated++;
      }
    }

    for (final story in await StoryCache.db.find(session)) {
      final url = story.audioUrl;
      if (!isLegacyUrl(url)) continue;
      final newUrl = await copyLegacy(
        url,
        'heritage_stories/migrated-${story.siteId}-${story.lang}.mp3',
      );
      if (newUrl != null) {
        story.audioUrl = newUrl;
        await StoryCache.db.updateRow(session, story);
        migrated++;
      }
    }

    for (final contribution in await Contribution.db.find(session)) {
      final url = contribution.mediaUrl;
      if (!isLegacyUrl(url)) continue;
      final ext = url.split('.').last.split('?').first.toLowerCase();
      final safeExt = RegExp(r'^[a-z0-9]{2,5}$').hasMatch(ext) ? ext : 'bin';
      final newUrl = await copyLegacy(
        url,
        'heritage_contributions/migrated-${contribution.id}.$safeExt',
      );
      if (newUrl != null) {
        contribution.mediaUrl = newUrl;
        contribution.mediaPublicId =
            'heritage_contributions/migrated-${contribution.id}.$safeExt';
        await Contribution.db.updateRow(session, contribution);
        migrated++;
      }
    }

    return migrated;
  }

  Future<int> _triggerGeneration(Session session, HeritageSite site) async {
    final now = DateTime.now().toUtc();
    final job = await GenerationJob.db.insertRow(
      session,
      GenerationJob(
        siteId: site.id!,
        status: 'queued',
        createdAt: now,
        updatedAt: now,
      ),
    );
    // Background agent run (fire-and-forget). The prompt mirrors the
    // Python sidecar flow; the finish step uploads the GLB bytes through
    // uploadGeneration (Serverpod Storage) with the worker secret.
    unawaited(_runGeneration(session, job, site));
    return job.id!;
  }

  Future<void> _runGeneration(
    Session session,
    GenerationJob job,
    HeritageSite site,
  ) async {
    final baseUrl = AppConfig.value(
      'OPENCODE_SIDECAR_URL',
      fallback: 'http://127.0.0.1:4097',
    );
    final prompt = _buildPrompt(site, job.id!);
    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl/generate'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'title': 'heritage-3d:${site.name}',
              'directory': AppConfig.value(
                'HERITAGE_GENERATION_DIR',
                fallback: '/home/bhavesh/Desktop/maharashtra_heritage_site',
              ),
              'prompt': prompt,
            }),
          )
          .timeout(const Duration(minutes: 30));
      if (res.statusCode != 200) {
        throw StateError('sidecar HTTP ${res.statusCode}');
      }
    } catch (e) {
      // The sidecar could not even start the agent run: fail the job so
      // watchers stop waiting. (A run that starts but never uploads stays
      // 'queued' until a reaper is added.)
      try {
        await _markFailed(
          session,
          job.id!,
          'generation worker unavailable: $e',
        );
      } catch (_) {
        // Session may already be closed; the job staying queued is the
        // same fallback as before this marking existed.
      }
    }
  }

  String _buildPrompt(HeritageSite site, int jobId) {
    final imageUrl =
        site.imageUrl ?? '(none stored - find references on the web)';
    return 'Generate a stylized low-poly 3D model (GLB) of the heritage '
        'site "${site.name}" (category: ${site.category}, Maharashtra, '
        'India).\n\n'
        'Reference images are for YOU (the agent) only - collect them '
        'yourself from the internet before modelling:\n'
        '- Starting photo: $imageUrl\n'
        '- Using your web search / browser / shell tools, find at least '
        '3-4 MORE reference photos of this exact place from MULTIPLE '
        'sources and from different angles. Download those images and '
        'actually look at them before modelling.\n\n'
        'Steps you MUST follow:\n'
        '1. Use the Sculta MCP tools in this session to write Sculta-Pipe '
        'code (Z-up, meters) for a recognizable simplified model: correct '
        'silhouette and key features only, ground at z=0, centered at '
        'origin, roughly 10-30 metres across, low poly. Iterate with a '
        'PNG preview until it looks like the place.\n'
        '2. Export the final GLB to an absolute .glb path, then upload it '
        'to Serverpod Storage by running the finish tool:\n'
        '   /run/media/bhavesh/SERVERPOD/home/.serverpod/flutter/bin/dart '
        'run /run/media/bhavesh/SERVERPOD/projects/maharashtra_heritage/'
        'maharashtra_heritage_client/tool/finish_generation.dart '
        '--job-id $jobId --glb <absolute_glb_path>\n'
        '   (the tool reads HERITAGE_WORKER_SECRET from the environment or '
        '/home/bhavesh/Desktop/maharashtra_heritage_site/main/.env, and '
        'prints the public Serverpod Storage URL).\n'
        '   If that dart path does not exist, the Serverpod disk image is '
        'unmounted - remount it first (do NOT use ~/Desktop/Serverpod/spdev, '
        'it is interactive):\n'
        '   IMG=~/Desktop/Serverpod/serverpod.img; '
        'DEV=\$(losetup -nO NAME -j "\$IMG"); '
        '[ -z "\$DEV" ] && udisksctl loop-setup -f "\$IMG"; '
        'DEV=\$(losetup -nO NAME -j "\$IMG"); udisksctl mount -b "\$DEV" -o exec\n'
        '   then start the backend again so it can receive the upload:\n'
        '   export HOME=/run/media/bhavesh/SERVERPOD/home '
        'TMPDIR=/run/media/bhavesh/SERVERPOD/tmp '
        'PUB_CACHE=\$HOME/.pub-cache XDG_CACHE_HOME=\$HOME/.cache '
        'XDG_CONFIG_HOME=\$HOME/.config XDG_DATA_HOME=\$HOME/.local/share '
        'XDG_STATE_HOME=\$HOME/.local/state; source \$HOME/.serverpod/env.sh; '
        'cd /run/media/bhavesh/SERVERPOD/projects/maharashtra_heritage/'
        'maharashtra_heritage_server && serverpod runner start\n'
        '3. If the upload tool fails, reply with exactly one line: '
        'FAILED <reason>.\n'
        'Do not edit database records yourself.';
  }
}
