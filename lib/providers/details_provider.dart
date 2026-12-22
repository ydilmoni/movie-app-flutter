// ─── הנתונים של מסך הפרטים ───────────────────────────────────────────────────
// כל ספק כאן מביא סוג אחד של מידע על כותר אחד. ההפרדה מאפשרת למסך להציג
// את מה שכבר הגיע, בלי לחכות לכל השאר.
// כולם מתנקים מהזיכרון כשאף מסך כבר לא משתמש בהם.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/movie.dart';
import '../models/media_details.dart';
import 'search_provider.dart';
import 'language_provider.dart';
import '../models/episode.dart';
import '../services/movie_api.dart';

/// תקציר, ז'אנרים ועונות של כותר אחד. החלפת שפה מביאה אותם מחדש.
final detailsProvider = FutureProvider.autoDispose.family<MediaDetails, Movie>((ref, movie) {
  final api = ref.watch(movieApiProvider);
  final language = ref.watch(languageProvider);
  return api.getDetails(movie.id, movie.mediaType, language);
});

/// איפה אפשר לצפות בכותר בישראל. לא תלוי בשפה.
final watchProvidersProvider =
    FutureProvider.autoDispose.family<List<WatchProvider>, Movie>((ref, movie) {
  final api = ref.watch(movieApiProvider);
  return api.getWatchProviders(movie.mediaType, movie.id);
});

/// שאר הסרטים באותו אוסף. נקרא רק לסרט ששייך לאוסף.
final collectionProvider = FutureProvider.autoDispose.family<List<Movie>, int>((ref, collectionId) {
  final api = ref.watch(movieApiProvider);
  final language = ref.watch(languageProvider);
  return api.getCollection(collectionId, language);
});

/// הפרקים של עונה אחת. צריך שני ערכים, סדרה ומספר עונה, ולכן הם נשלחים כזוג.
final seasonProvider = FutureProvider.autoDispose.family<List<Episode>, ({int tvId, int season})>((ref, key) {
  final api = ref.watch(movieApiProvider);
  final language = ref.watch(languageProvider);
  return api.getSeason(key.tvId, key.season, language);
});