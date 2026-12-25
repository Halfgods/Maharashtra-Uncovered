import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'gnani_service.dart';
import 'media_service.dart';

/// Stories endpoint — Dart port of FastAPI `GET /stories`.
/// Gnani emotion-tagged story -> Timbre TTS -> MP3 on Serverpod Storage,
/// cached in `story_cache` per site + language.
class StoriesEndpoint extends Endpoint {
  Future<StoryResult> getStory(
    Session session,
    int siteId, {
    String lang = 'en',
    String? voice,
    bool refresh = false,
  }) async {
    final site = await HeritageSite.db.findById(session, siteId);
    if (site == null) throw Exception('site not found: $siteId');

    if (!refresh) {
      final cached = await StoryCache.db.findFirstRow(
        session,
        where: (t) => t.siteId.equals(siteId) & t.lang.equals(lang),
        orderBy: (t) => t.createdAt.desc(),
      );
      if (cached != null) {
        return StoryResult(
          siteId: site.id!,
          siteName: site.name,
          lang: lang,
          audioUrl: cached.audioUrl,
          text: cached.text,
          engine: cached.engine,
        );
      }
    }

    final text = await GnaniService.storyForSite(
      site.name,
      site.category,
      lang,
    );
    final mp3 = await GnaniService.ttsSynthesize(
      text,
      voice: voice,
      lang: lang,
    );
    final stored = await MediaService.storeMedia(
      session,
      mp3,
      '${MediaService.slugify(site.name)}-story-$lang.mp3',
      'audio',
      folder: 'heritage_stories',
    );

    await StoryCache.db.insertRow(
      session,
      StoryCache(
        siteId: siteId,
        lang: lang,
        audioUrl: stored['url']!,
        text: text,
        engine: 'gnani-timbre',
        createdAt: DateTime.now().toUtc(),
      ),
    );

    return StoryResult(
      siteId: site.id!,
      siteName: site.name,
      lang: lang,
      audioUrl: stored['url'],
      text: text,
      engine: 'gnani-timbre',
    );
  }
}
