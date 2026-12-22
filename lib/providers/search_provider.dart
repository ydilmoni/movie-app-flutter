// ─── הבחירות של המשתמש, והרשימות שמגיעות לפיהן ───────────────────────────────
// החצי הראשון של הקובץ זוכר מה המשתמש בחר: טקסט חיפוש, ז'אנר ומצב תצוגה.
// החצי השני מביא מהשרת את הסרטים שמתאימים לבחירות האלה.
// כשבחירה משתנה, הרשימות שתלויות בה מתעדכנות לבד. אף מסך לא צריך לבקש את זה.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/movie_api.dart';
import 'language_provider.dart';
import 'media_type_provider.dart';

// ─── טקסט החיפוש ─────────────────────────────────────────────────────────────
/// זוכר מה הוקלד בלשונית החיפוש.
class SearchQueryNotifier extends Notifier<String> {
  // הערך ההתחלתי: טקסט ריק. כל עוד הוא ריק, מסך החיפוש לא מציג תוצאות.
  @override
  String build() => '';

  /// מסך החיפוש קורא לה כשמאשרים את החיפוש במקלדת.
  void setQuery(String text) {
    // מורידים רווחים מהקצוות, כדי שרווח מיותר לא ייחשב חיפוש חדש.
    // שינוי הערך מודיע לכל מי שמאזין לו, והוא מתעדכן לבד.
    state = text.trim();
  }
}

// השם שדרכו שאר האפליקציה מגיעה לטקסט החיפוש, כדי לקרוא או לשנות אותו.
// בסוגריים המשולשים: קודם מי מנהל את הערך, ואחריו סוג הערך.
final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

// ─── הז'אנר שנבחר ────────────────────────────────────────────────────────────
/// זוכר את המספר המזהה של הז'אנר. ערך ריק פירושו "הכל".
/// סימן השאלה אחרי הסוג אומר שמותר לערך להיות ריק.
class SelectedGenreNotifier extends Notifier<int?> {
  @override
  int? build() {
    // התוצאה לא נשמרת, וזה בכוונה: מעבר בין סרטים לסדרות מריץ את הפונקציה שוב
    // ומאפס את הבחירה, כי לסרטים ולסדרות יש ז'אנרים שונים.
    ref.watch(mediaTypeProvider);
    // מתחילים בלי ז'אנר, כלומר "הכל".
    return null;
  }

  /// נקראת בלחיצה על כפתור ז'אנר. הכפתור "הכל" שולח ערך ריק.
  void select(int? genreId) => state = genreId;
}

// דרכו שורת הז'אנרים יודעת איזה כפתור להדליק, והרשימה יודעת לפי מה לסנן.
final selectedGenreProvider = NotifierProvider<SelectedGenreNotifier, int?>(
  SelectedGenreNotifier.new,
);

// ─── מה מוצג במסך הראשי ──────────────────────────────────────────────────────
/// שלוש האפשרויות במתג: פופולרי, חדש, בשבילי.
/// זו רשימה סגורה: אי אפשר לבחור בטעות אפשרות שלא קיימת.
enum HomeFeed { popular, newest, forYou }

/// זוכר איזו אפשרות נבחרה במתג.
class HomeFeedNotifier extends Notifier<HomeFeed> {
  // האפליקציה נפתחת תמיד על פופולרי.
  @override
  HomeFeed build() => HomeFeed.popular;

  /// נקראת בלחיצה על אחד מחלקי המתג.
  void select(HomeFeed feed) => state = feed;
}

// המתג קורא ממנו מה מסומן, והמסך הראשי מחליט לפיו מה להציג.
final homeFeedProvider = NotifierProvider<HomeFeedNotifier, HomeFeed>(
  HomeFeedNotifier.new,
);

// ─── החיבור לשרת ─────────────────────────────────────────────────────────────
/// כל מי שצריך נתונים מהשרת מקבל אותו מכאן, ולא יוצר אותו בעצמו.
/// לכן בבדיקות אפשר להחליף אותו במקום אחד בשרת מדומה, בלי אינטרנט.
final movieApiProvider = Provider<MovieApi>((ref) => MovieApi());

// ─── הרשימות שמגיעות מהשרת ───────────────────────────────────────────────────
/// עמוד אחד של סרטים למסך הראשי. מקבל מספר עמוד, וכל עמוד נשמר בנפרד,
/// ולכן גלילה למטה מביאה רק עמודים חדשים.
final moviesPageProvider = FutureProvider.family<MoviesPage, int>((ref, page) {
  // קוראים את כל הבחירות הנוכחיות, וגם נרשמים להאזין להן:
  // שינוי באחת מהן מריץ את הפונקציה שוב ומביא את העמוד מחדש.
  final api = ref.watch(movieApiProvider);
  final language = ref.watch(languageProvider);
  final movieType = ref.watch(mediaTypeProvider);
  final genreId = ref.watch(selectedGenreProvider);
  final feed = ref.watch(homeFeedProvider);

  // הסדר חשוב: "חדש" נבדק ראשון, כי הוא יודע לסנן גם לפי ז'אנר.
  // "בשבילי" לא מטופל כאן. יש לו קובץ משלו, והמסך הראשי מציג אותו בנפרד.
  if (feed == HomeFeed.newest) {
    // הז'אנר נשלח גם אם הוא ריק. במקרה כזה פשוט אין סינון לפיו.
    return api.getNewReleases(genreId, language, movieType, page);
  }
  // לא נבחר "חדש". אם נבחר ז'אנר, מביאים את הפופולריים שבו.
  if (genreId != null) {
    return api.discoverByGenre(genreId, language, movieType, page);
  }
  // לא נבחר גם ז'אנר: הרשימה הפופולרית הרגילה.
  return api.getPopularMovies(language, movieType, page);
});

/// שמות הז'אנרים לשורת הכפתורים, בשפה שנבחרה.
/// אין כאן מספר עמוד, כי כל הז'אנרים מגיעים בבקשה אחת.
final genresProvider = FutureProvider<List<Genre>>((ref) {
  final api = ref.watch(movieApiProvider);
  final language = ref.watch(languageProvider);
  final movieType = ref.watch(mediaTypeProvider);
  // לסרטים ולסדרות יש רשימות שונות, ולכן שולחים גם את הסוג.
  return api.getGenres(movieType, language);
});

/// עמוד אחד של תוצאות חיפוש. בנוי כמו הרשימה של המסך הראשי,
/// ולכן שני המסכים משתמשים באותו גריד.
final searchPageProvider = FutureProvider.family<MoviesPage, int>((ref, page) {
  // גם כאן: חיפוש חדש, שפה אחרת או מעבר לסדרות מביאים את התוצאות מחדש.
  final query = ref.watch(searchQueryProvider);
  final api = ref.watch(movieApiProvider);
  final language = ref.watch(languageProvider);
  final movieType = ref.watch(mediaTypeProvider);
  // הז'אנר והמתג לא משפיעים על החיפוש. הוא עובר על כל הקטלוג.
  return api.searchMovies(query, language, movieType, page);
});
