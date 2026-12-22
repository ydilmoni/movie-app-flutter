// ─── מומלצים בשבילי ──────────────────────────────────────────────────────────
// לוקח את המועדפים, מביא לכל אחד כותרים דומים, ומאחד הכול לרשימה אחת מדורגת.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/movie.dart';
import 'language_provider.dart';
import 'media_type_provider.dart';
import 'movie_lists_provider.dart';
import 'part_marks_provider.dart';
import 'search_provider.dart';

// רק המועדפים האחרונים, כדי לא לשלוח מאות בקשות בבת אחת.
const maxSources = 20;

/// הכותרים הדומים למועדף אחד. התוצאה נשמרת בזיכרון, ולכן סימון של סרט אחד
/// לא מביא מחדש את ההמלצות של כל השאר.
final similarProvider =
    FutureProvider.family<List<Movie>, ({int id, String mediaType})>((ref, key) {
  final language = ref.watch(languageProvider);
  final api = ref.watch(movieApiProvider);
  return api.getRecommendations(key.id, key.mediaType, language);
});

/// הרשימה המוכנה להצגה. מתעדכנת לבד כשאחת הרשימות של המשתמש משתנה.
final forYouProvider = FutureProvider<List<Movie>>((ref) async {
  final mediaType = ref.watch(mediaTypeProvider);
  // פונקציית עזר: המספרים המזהים של סרטים בלבד או של סדרות בלבד, בלי כפילויות.
  Set<int> idsIn(Iterable<Movie> movies) => {
    for (final m in movies)
      if (m.mediaType == mediaType) m.id,
  };

  // גם סדרה שסומנו בה רק עונה או פרק נחשבת מועדפת.
  final favorites = idsIn([
    ...ref.watch(favoritesProvider),
    ...ref.watch(favoritePartsProvider).map((mark) => mark.series),
  ]);
  // כל מה שכבר נמצא באחת הרשימות. את אלה אין טעם להמליץ.
  final known = {
    ...favorites,
    ...idsIn(ref.watch(watchedProvider)),
    ...idsIn(ref.watch(watchlistProvider)),
    ...idsIn(ref.watch(watchedPartsProvider).map((mark) => mark.series)),
    ...idsIn(ref.watch(watchlistPartsProvider).map((mark) => mark.series)),
  };

  // ברשימה החדשים נמצאים בסוף, ולכן הופכים אותה לפני שלוקחים מההתחלה.
  final sources = favorites.toList().reversed.take(maxSources);
  // כל הבקשות נשלחות יחד וממתינים לכולן, במקום אחת אחרי השנייה.
  final lists = await Future.wait([
    for (final id in sources)
      ref.watch(similarProvider((id: id, mediaType: mediaType)).future),
  ]);
  return rankRecommendations(lists, known);
});

/// הדירוג עצמו. פונקציה רגילה בלי שרת ובלי מסך, ולכן קל לבדוק אותה.
List<Movie> rankRecommendations(List<List<Movie>> lists, Set<int> known) {
  // ניקוד לכל כותר, והכותר עצמו, שניהם לפי המספר המזהה.
  final scores = <int, double>{};
  final byId = <int, Movie>{};
  for (final list in lists) {
    for (final (index, movie) in list.indexed) {
      if (known.contains(movie.id)) continue;
      byId[movie.id] = movie;
      // כל הופעה שווה בערך נקודה, ולכן כותר שחוזר אצל כמה מועדפים עולה למעלה.
      // מקום נמוך ברשימה מוריד מעט, וזה מכריע בין כותרים עם אותו מספר הופעות.
      scores[movie.id] = (scores[movie.id] ?? 0) + 1 - index / 100;
    }
  }
  // מהניקוד הגבוה לנמוך.
  return byId.values.toList()
    ..sort((a, b) => scores[b.id]!.compareTo(scores[a.id]!));
}