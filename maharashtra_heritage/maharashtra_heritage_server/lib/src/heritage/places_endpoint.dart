import 'dart:convert';
import 'dart:io';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'seed_data.dart';

/// Places endpoint — port of FastAPI `GET /` (full site list) and the
/// site resolution used by /fact, /stories, /contributions and /view-3d.
class PlacesEndpoint extends Endpoint {
  /// All heritage sites, ordered by name. Port of `GET /`.
  Future<List<HeritageSite>> getAll(Session session) async {
    return HeritageSite.db.find(
      session,
      orderBy: (t) => t.name,
    );
  }

  /// Single site by Serverpod int id.
  Future<HeritageSite?> getById(Session session, int id) async {
    return HeritageSite.db.findById(session, id);
  }

  /// Single site by Mongo ObjectId hex string (transition helper).
  Future<HeritageSite?> getByMongoId(Session session, String mongoId) async {
    return HeritageSite.db.findFirstRow(
      session,
      where: (t) => t.mongoId.equals(mongoId),
    );
  }

  /// Site by name: exact (case-insensitive) first, then substring match.
  /// Port of the name branch of Python `resolve_site`.
  Future<HeritageSite?> getByName(Session session, String name) async {
    final exact = await HeritageSite.db.findFirstRow(
      session,
      where: (t) => t.name.ilike(name.trim()),
    );
    if (exact != null) return exact;
    return HeritageSite.db.findFirstRow(
      session,
      where: (t) => t.name.ilike('%${name.trim()}%'),
      orderBy: (t) => t.name,
    );
  }

  /// Number of sites currently stored.
  Future<int> count(Session session) async {
    final rows = await HeritageSite.db.find(session, limit: 1);
    if (rows.isEmpty) return 0;
    // Table is small (73 rows); a full count via find is fine for MVP.
    final all = await HeritageSite.db.find(session);
    return all.length;
  }

  /// Seed the table when empty. Port of Python `seed_if_empty()`.
  ///
  /// Data source order: `$HERITAGE_SEED_FILE` / an explicit local
  /// `heritage_sites.json` near the server package if present, else the
  /// embedded seed data in `seed_data.dart` (Mongo export incl. generated
  /// GLB URLs — this is what Serverpod Cloud deploys use, and the default
  /// locally too).
  /// Returns the number of rows inserted (0 if already seeded).
  Future<int> seedIfEmpty(Session session) async {
    final existing = await HeritageSite.db.find(session, limit: 1);
    if (existing.isNotEmpty) return 0;

    final sites = await _loadSites();
    if (sites.isEmpty) return 0;
    final inserted = await HeritageSite.db.insert(session, sites);
    return inserted.length;
  }

  /// Upsert every seed record by name (insert missing, update existing
  /// fields incl. mongoId + generated GLB URL). Use after re-exporting
  /// Mongo data to pull fresh generated models into PostgreSQL without
  /// wiping the dev database. Returns the number of records processed.
  Future<int> syncSites(Session session) async {
    final sites = await _loadSites();
    var processed = 0;
    for (final incoming in sites) {
      final existing = await HeritageSite.db.findFirstRow(
        session,
        where: (t) => t.name.equals(incoming.name),
      );
      if (existing == null) {
        await HeritageSite.db.insertRow(session, incoming);
      } else {
        existing
          ..mongoId = incoming.mongoId
          ..lat = incoming.lat
          ..lon = incoming.lon
          ..category = incoming.category
          ..imageUrl = incoming.imageUrl
          ..ytVideo = incoming.ytVideo
          ..pastImg = incoming.pastImg
          ..sketchfabModel = incoming.sketchfabModel
          ..generated3dModel = incoming.generated3dModel;
        await HeritageSite.db.updateRow(session, existing);
      }
      processed++;
    }
    return processed;
  }

  Future<List<HeritageSite>> _loadSites() async {
    final file = _findSeedFile();
    final raw = file != null ? await file.readAsString() : heritageSeedJson;
    final decoded = jsonDecode(raw) as List;
    final sites = <HeritageSite>[];
    for (final entry in decoded) {
      final m = entry as Map<String, dynamic>;
      final name = (m['name_of_heritage_site'] as String?)?.trim();
      if (name == null || name.isEmpty) continue;
      sites.add(
        HeritageSite(
          mongoId: (m['_id'] ?? m['id']) as String?,
          name: name,
          lat: (m['lat'] as num).toDouble(),
          lon: (m['lon'] as num).toDouble(),
          category: (m['category'] as String?) ?? 'heritage',
          imageUrl: m['image_url'] as String?,
          ytVideo: m['yt_video'] as String?,
          pastImg: m['past_img'] as String?,
          sketchfabModel: m['3d_model'] as String?,
          generated3dModel: m['generated_3d_model'] as String?,
        ),
      );
    }
    return sites;
  }

  File? _findSeedFile() {
    final envPath = Platform.environment['HERITAGE_SEED_FILE'];
    if (envPath != null && envPath.isNotEmpty) {
      final f = File(envPath);
      if (f.existsSync()) return f;
    }
    var dir = Directory.current;
    for (var i = 0; i < 6; i++) {
      final f = File('${dir.path}/heritage_sites.json');
      if (f.existsSync()) return f;
      final parent = dir.parent;
      if (parent.path == dir.path) break;
      dir = parent;
    }
    // No explicit file: caller falls back to the embedded seed data,
    // which is richer than the Python project's JSON (it carries Mongo
    // ids + generated GLB URLs from the Mongo export).
    return null;
  }
}
