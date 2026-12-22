// ─── הפרטים המלאים של כותר, והעונות שלו ──────────────────────────────────────

/// מה שמסך הפרטים צריך מעבר למה שיש על הכרטיס.
class MediaDetails {
  final String overview;
  final List<String> genres;
  final int? collectionId;
  final List<Season> seasons;
  final String lastAirDate;
  final bool inProduction;

  MediaDetails({
    required this.overview,
    required this.genres,
    required this.collectionId,
    required this.seasons,
    this.lastAirDate = '',
    this.inProduction = false,
  });

  /// שדות שלא תמיד מגיעים מקבלים ערך ברירת מחדל, כדי שהמסך לא ייפול.
  factory MediaDetails.fromJson(Map<String, dynamic> json) {
    return MediaDetails(
      overview: json['overview'] ?? '',
      genres: (json['genres'] as List).map((g) => g['name'] as String).toList(),
      collectionId: json['belongs_to_collection']?['id'],
      seasons: (json['seasons'] as List? ?? []).map((s) => Season.fromJson(s)).toList(),
      lastAirDate: json['last_air_date'] ?? '',
      inProduction: json['in_production'] ?? false,
    );
  }
}

/// עונה אחת, בלי הפרקים עצמם. הם מגיעים בבקשה נפרדת.
class Season {
  final int number;
  final String name;
  final int episodeCount;
  final String airDate;

  Season({
    required this.number,
    required this.name,
    required this.episodeCount,
    required this.airDate,
  });

  factory Season.fromJson(Map<String, dynamic> json) {
    return Season(
      number: json['season_number'],
      name: json['name'] ?? '',
      episodeCount: json['episode_count'] ?? 0,
      airDate: json['air_date'] ?? '',
    );
  }
}
