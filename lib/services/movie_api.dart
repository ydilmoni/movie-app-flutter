// ─── כל הבקשות למאגר הסרטים ──────────────────────────────────────────────────
// המקום היחיד שמדבר עם מאגר הסרטים באינטרנט. כל פונקציה שולחת בקשה אחת,
// בודקת שהיא הצליחה, והופכת את התשובה לאובייקטים שהאפליקציה מכירה.
// הספקים קוראים לפונקציות האלה. מסכים לא פונים לכאן ישירות.

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:movie_app/models/media_details.dart';
import '../models/movie.dart';
import '../models/episode.dart';

// המפתח מגיע מקובץ סודות בזמן ההרצה, ולכן הוא לא כתוב בקוד.
const _apiKey = String.fromEnvironment('TMDB_KEY');
const _baseUrl = 'https://api.themoviedb.org/3';
// שמות קצרים לצורות של נתונים שחוזרות בהרבה מקומות.
// עמוד הוא רשימת סרטים, ואיתה המספר הכולל של התוצאות בכל העמודים.
typedef MoviesPage = ({List<Movie> movies, int total});
typedef Genre = ({int id, String name});
typedef WatchProvider = ({String name, String logoUrl});

/// בבדיקות מחליפים את המחלקה הזו בגרסה מדומה, שמחזירה נתונים קבועים.
class MovieApi {
  /// עמוד אחד של כותרים פופולריים. הסוג, סרט או סדרה, הוא חלק מהכתובת.
  Future<MoviesPage> getPopularMovies(
    String language,
    String mediaType,
    int page,
  ) async {
    final response = await http.get(
      Uri.parse(
        '$_baseUrl/$mediaType/popular?api_key=$_apiKey&language=$language&page=$page',
      ),
    );
    if (response.statusCode != 200) {
      // קוד 200 פירושו הצלחה. בכל קוד אחר זורקים שגיאה, והמסך מציג הודעה.
      throw Exception('Failed to fetch popular movies');
    }
    // התשובה מגיעה כטקסט. כאן היא הופכת למבנה שאפשר לשלוף ממנו שדות.
    final data = jsonDecode(response.body);
    final List results = data['results'];
    return (
      movies: results
          // השרת לא כותב בתשובה אם זה סרט או סדרה, ולכן מוסיפים את הסוג בעצמנו.
          .map((json) => Movie.fromJson(json, mediaType: mediaType))
          .toList(),
      total: data['total_results'] as int,
    );
  }

  /// עמוד אחד של תוצאות חיפוש. הטקסט עובר קידוד, כדי שרווחים ועברית
  /// לא ישברו את הכתובת.
  Future<MoviesPage> searchMovies(
    String query,
    String language,
    String mediaType,
    int page,
  ) async {
    final response = await http.get(
      Uri.parse(
        '$_baseUrl/search/$mediaType?api_key=$_apiKey&language=$language&page=$page&query=${Uri.encodeQueryComponent(query)}',
      ),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to search movies');
    }
    final data = jsonDecode(response.body);
    final List results = data['results'];

    return (
      movies: results
          .map((json) => Movie.fromJson(json, mediaType: mediaType))
          .toList(),
      total: data['total_results'] as int,
    );
  }

  /// הפרטים המלאים של כותר אחד: תקציר, ז'אנרים, עונות, ולאיזה אוסף הוא שייך.
  Future<MediaDetails> getDetails(
    int id,
    String mediaType,
    String language,
  ) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/$mediaType/$id?api_key=$_apiKey&language=$language'),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to fetch popular movies');
    }
    final data = jsonDecode(response.body);
    return MediaDetails.fromJson(data);
  }

  /// כל הסרטים באותה סדרת סרטים, למשל שלושת החלקים של "שר הטבעות".
  Future<List<Movie>> getCollection(int id, String language) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/collection/$id?api_key=$_apiKey&language=$language'),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to fetch this movies collection');
    }
    final data = jsonDecode(response.body);
    final List results = data['parts'];
    final movies = results.map((json) => Movie.fromJson(json)).toList();
    // ממיינים לפי תאריך יציאה. התאריך כתוב שנה, חודש, יום, ולכן מיון טקסט מספיק.
    movies.sort((a, b) => a.releaseDate.compareTo(b.releaseDate));
    return movies;
  }

  /// הפרקים של עונה אחת. נקראת רק כשלוחצים על עונה.
  Future<List<Episode>> getSeason(
    int tvId,
    int seasonNumber,
    String language,
  ) async {
    final response = await http.get(
      Uri.parse(
        '$_baseUrl/tv/$tvId/season/$seasonNumber?api_key=$_apiKey&language=$language',
      ),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to fetch episodes for this season');
    }
    final data = jsonDecode(response.body);
    final List results = data['episodes'];
    final episodes = results.map((json) => Episode.fromJson(json)).toList();
    return episodes;
  }

  /// שמות הז'אנרים. לסרטים ולסדרות יש רשימות שונות.
  Future<List<Genre>> getGenres(String mediaType, String language) async {
    final response = await http.get(
      Uri.parse(
        '$_baseUrl/genre/$mediaType/list?api_key=$_apiKey&language=$language',
      ),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to fetch genres');
    }
    final List genres = jsonDecode(response.body)['genres'];
    return genres
        .map((g) => (id: g['id'] as int, name: g['name'] as String))
        .toList();
  }

  /// עמוד אחד של כותרים מז'אנר אחד, מהפופולרי ביותר והלאה.
  Future<MoviesPage> discoverByGenre(
    int genreId,
    String language,
    String mediaType,
    int page,
  ) async {
    final response = await http.get(
      Uri.parse(
        '$_baseUrl/discover/$mediaType?api_key=$_apiKey&language=$language&page=$page&with_genres=$genreId&sort_by=popularity.desc',
      ),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to fetch movies by genre');
    }
    final data = jsonDecode(response.body);
    final List results = data['results'];
    return (
      movies: results
          .map((json) => Movie.fromJson(json, mediaType: mediaType))
          .toList(),
      total: data['total_results'] as int,
    );
  }

  /// עמוד אחד של כותרים חדשים, מהחדש לישן. ז'אנר ריק פירושו בלי סינון לפי ז'אנר.
  Future<MoviesPage> getNewReleases(
    int? genreId,
    String language,
    String mediaType,
    int page,
  ) async {
    // רק התאריך, בלי השעה: עשרת התווים הראשונים.
    final today = DateTime.now().toIso8601String().substring(0, 10);
    // בסרטים: רק מה שיצא לקולנוע בישראל, בהפצה מוגבלת או רחבה.
    // בלי המדינה חוזרים אלפי סרטים קטנים מכל העולם.
    // בסדרות אין נתון כזה, ולכן מסננים לסדרות עלילתיות עם חמישה דירוגים לפחות.
    final filters = mediaType == 'movie'
        ? 'sort_by=release_date.desc&release_date.lte=$today&region=IL&with_release_type=2|3'
        : 'sort_by=first_air_date.desc&first_air_date.lte=$today&with_type=2|4&vote_count.gte=5';
    final genre = genreId == null ? '' : '&with_genres=$genreId';
    final response = await http.get(
      Uri.parse(
        '$_baseUrl/discover/$mediaType?api_key=$_apiKey&language=$language&page=$page&$filters$genre',
      ),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to fetch new releases');
    }
    final data = jsonDecode(response.body);
    final List results = data['results'];
    return (
      movies: results
          .map((json) => Movie.fromJson(json, mediaType: mediaType))
          .toList(),
      total: data['total_results'] as int,
    );
  }

  /// עד עשרים כותרים שדומים לכותר אחד.
  Future<List<Movie>> getRecommendations(
    int id,
    String mediaType,
    String language,
  ) async {
    final response = await http.get(
      Uri.parse(
        '$_baseUrl/$mediaType/$id/recommendations?api_key=$_apiKey&language=$language',
      ),
    );
    // הכותר נמחק מהמאגר. רשימה ריקה, כדי שמועדף אחד כזה לא יפיל את כל ההמלצות.
    if (response.statusCode == 404) return [];
    if (response.statusCode != 200) {
      throw Exception('Failed to fetch recommendations');
    }
    final List results = jsonDecode(response.body)['results'];
    return results
        .map((json) => Movie.fromJson(json, mediaType: mediaType))
        .toList();
  }

  /// שירותי הסטרימינג בישראל שבהם אפשר לראות את הכותר במנוי.
  Future<List<WatchProvider>> getWatchProviders(
    String mediaType,
    int id,
  ) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/$mediaType/$id/watch/providers?api_key=$_apiKey'),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to fetch watch providers');
    }
    final israel = jsonDecode(response.body)['results']['IL'];
    // אין מידע על ישראל. זה מצב רגיל ולא שגיאה.
    if (israel == null) return [];
    // לוקחים רק צפייה במנוי, בלי השכרה וקנייה.
    final List stream = israel['flatrate'] ?? [];
    return stream
        .map(
          (p) => (
            name: p['provider_name'] as String,
            logoUrl: 'https://image.tmdb.org/t/p/w92${p['logo_path']}',
          ),
        )
        .toList();
  }
}
