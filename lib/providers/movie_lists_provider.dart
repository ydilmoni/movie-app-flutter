// ─── שלוש הרשימות של כותרים שלמים ────────────────────────────────────────────
// מועדפים, צפיתי, רוצה לצפות. לשלושתן אותה התנהגות, ולכן יש מחלקה אחת
// ושלושה ספקים. סימון של עונות ופרקים נמצא בקובץ נפרד.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/movie.dart';
import '../services/marks_repository.dart';
import 'package:flutter/foundation.dart';
import 'notice_provider.dart';

/// מחזיק רשימה אחת בזיכרון ודואג שהיא תהיה זהה למה ששמור בענן.
class MovieListNotifier extends Notifier<List<Movie>> {
  MovieListNotifier(this.listName);
  final String listName;

  @override
  List<Movie> build() {
    // האזנה למשתמש: בהחלפת משתמש הרשימה נבנית מחדש, ולא נשארים בה נתונים של הקודם.
    final userId = ref.watch(userIdProvider).value;
    if (userId == null) return [];
    // מתחילים מרשימה ריקה ולא מחכים. כשהנתונים מגיעים, הרשימה מתמלאת לבד.
    _load();
    return [];
  }

  /// מביאה את הרשימה מהענן.
  Future<void> _load() async {
    final rows = await ref.read(marksRepositoryProvider).fetch(listName);
    // ייתכן שבזמן ההמתנה המשתמש התחלף. במקרה כזה התשובה כבר לא רלוונטית.
    if (!ref.mounted) return;
    // חלק ריק פירושו שסומן הכותר כולו. עונות ופרקים שייכים לקובץ השני.
    state = [for (final r in rows) if (r.part == '') r.movie];
  }

  bool contains(Movie movie) => state.any((m) => m.isSame(movie));

  /// מוסיפה את הכותר אם הוא לא ברשימה, ומורידה אותו אם הוא כבר שם.
  Future<void> toggle(Movie movie) async {
    final repo = ref.read(marksRepositoryProvider);
    final wasIn = contains(movie);
    // קודם משנים על המסך ורק אחר כך שומרים, כדי שהלחיצה תרגיש מיידית.
    // בונים רשימה חדשה ולא משנים את הקיימת, כי רק כך המסכים יודעים להתעדכן.
    state = wasIn
        ? state.where((m) => !m.isSame(movie)).toList()
        : [...state, movie];
    try {
      if (wasIn) {
        await repo.remove(listName, movie, ['']);
      } else {
        await repo.add(listName, movie, ['']);
      }
      if (!ref.mounted) return;
      // מודיעים רק אחרי שהענן אישר.
      ref
          .read(noticeProvider.notifier)
          .show(wasIn ? NoticeKind.removed : NoticeKind.saved, listName);
    
    } catch (e) {
      // השמירה נכשלה: מבטלים את השינוי שעשינו על המסך, בלי לפנות לענן.
      debugPrint('save failed: $e');
      if (!ref.mounted) return;
      ref.read(noticeProvider.notifier).showError(e, listName);
      state = wasIn
          ? [...state, movie]
          : state.where((m) => !m.isSame(movie)).toList();
    }
  }
}

// אותה מחלקה שלוש פעמים. רק השם של הרשימה בענן שונה.
final favoritesProvider = NotifierProvider<MovieListNotifier, List<Movie>>(
  () => MovieListNotifier('favorites'),
);

final watchedProvider = NotifierProvider<MovieListNotifier, List<Movie>>(
  () => MovieListNotifier('watched'),
);

final watchlistProvider = NotifierProvider<MovieListNotifier, List<Movie>>(
  () => MovieListNotifier('watchlist'),
);
