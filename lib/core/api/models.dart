class HealthStatus {
  const HealthStatus({required this.status, required this.mongo});

  final String status;
  final bool mongo;

  bool get isHealthy => status == 'ok' && mongo;

  factory HealthStatus.fromJson(Map<String, dynamic> json) => HealthStatus(
    status: json['status'] as String? ?? 'unknown',
    mongo: json['mongo'] as bool? ?? false,
  );
}

class HeritageSiteDto {
  const HeritageSiteDto({
    required this.id,
    required this.name,
    required this.lat,
    required this.lon,
    required this.category,
    required this.ytVideo,
    this.imageUrl,
    this.pastImg,
    this.model3d,
    this.glbModel,
  });

  final String id;
  final String name;
  final double lat;
  final double lon;
  final String category;
  final String ytVideo;
  final String? imageUrl;
  final String? pastImg;
  final String? model3d;

  /// Server-generated GLB model URL (`generated_3d_model`), if any.
  final String? glbModel;

  factory HeritageSiteDto.fromJson(Map<String, dynamic> json) =>
      HeritageSiteDto(
        id:
            json['id'] as String? ??
            (json['_id'] as String? ?? json['name_of_heritage_site'] as String),
        name: json['name_of_heritage_site'] as String,
        lat: (json['lat'] as num).toDouble(),
        lon: (json['lon'] as num).toDouble(),
        category: json['category'] as String? ?? '',
        ytVideo: json['yt_video'] as String? ?? '',
        imageUrl: json['image_url'] as String?,
        pastImg: json['past_img'] as String?,
        model3d: json['3d_model'] as String?,
        glbModel: json['generated_3d_model'] as String?,
      );
}

class UserLocation {
  const UserLocation({required this.lat, required this.lon});

  final double lat;
  final double lon;

  static UserLocation? tryParse(Object? value) {
    if (value is Map) {
      final lat = value['lat'];
      final lon = value['lon'];
      if (lat is num && lon is num) {
        return UserLocation(lat: lat.toDouble(), lon: lon.toDouble());
      }
    }
    return null;
  }
}

class Contribution {
  const Contribution({
    required this.id,
    required this.siteId,
    required this.siteName,
    required this.type,
    required this.mediaUrl,
    required this.text,
    required this.contributorName,
    required this.status,
    required this.createdAt,
    this.userLocation,
  });

  final String id;
  final String siteId;
  final String siteName;
  final String type;
  final String mediaUrl;
  final String text;
  final String contributorName;
  final String status;
  final DateTime createdAt;
  final UserLocation? userLocation;

  bool get isVideo => type.toLowerCase() == 'video';
  bool get isApproved {
    final value = status.toLowerCase();
    return value == 'approved' || value == 'verified' || value == 'published';
  }

  factory Contribution.fromJson(Map<String, dynamic> json) => Contribution(
    id: json['id'] as String? ?? '',
    siteId: json['site_id'] as String? ?? '',
    siteName: json['site_name'] as String? ?? '',
    type: json['type'] as String? ?? 'image',
    mediaUrl: json['media_url'] as String? ?? '',
    text: json['text'] as String? ?? '',
    contributorName: json['contributor_name'] as String? ?? 'Visitor',
    status: json['status'] as String? ?? 'approved',
    createdAt:
        DateTime.tryParse(json['created_at'] as String? ?? '')?.toLocal() ??
        DateTime.now(),
    userLocation: UserLocation.tryParse(json['user_location']),
  );
}

class FactResult {
  const FactResult({
    required this.response,
    required this.sourceLinks,
    required this.source,
  });

  final String response;
  final List<String> sourceLinks;
  final String source;

  factory FactResult.fromJson(Map<String, dynamic> json) => FactResult(
    response: json['response'] as String? ?? '',
    sourceLinks: [
      for (final link in (json['source_link'] as List? ?? const []))
        if (link is String && link.trim().isNotEmpty) link.trim(),
    ],
    source: json['source'] as String? ?? '',
  );
}

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode, this.payload});

  final String message;
  final int? statusCode;
  final Object? payload;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Result of `/view-3d`: a ready model, an in-progress generation, or a failure.
class Model3DResult {
  const Model3DResult({
    required this.siteId,
    this.type = 'unavailable',
    this.url,
    this.embedUrl,
    this.fallbackUrl,
    this.detail,
    this.retryAfter = 15,
  });

  final String siteId;

  /// `sketchfab`, `glb`, `generating`, `failed`, `unavailable` or `error`.
  final String type;
  final String? url;
  final String? embedUrl;
  final String? fallbackUrl;
  final String? detail;
  final int retryAfter;

  bool get isSketchfab =>
      type == 'sketchfab' && (embedUrl ?? url ?? '').trim().isNotEmpty;
  bool get isGlb => type == 'glb' && (url ?? '').trim().isNotEmpty;
  bool get isGenerating => type == 'generating';

  factory Model3DResult.fromJson(Map<String, dynamic> json) => Model3DResult(
    siteId: json['site_id'] as String? ?? '',
    type: json['model_type'] as String? ?? 'unavailable',
    url: json['url'] as String?,
    embedUrl: json['embed_url'] as String?,
    fallbackUrl: json['fallback_url'] as String?,
    detail: json['detail'] as String?,
    retryAfter: (json['retry_after'] as num?)?.toInt() ?? 15,
  );
}
