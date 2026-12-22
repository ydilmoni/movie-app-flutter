import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:movie_app/models/media_details.dart';
import '../models/movie.dart';
import '../models/episode.dart';

const _apiKey = String.fromEnvironment('TMDB_KEY');
const _baseUrl = 'https://api.themoviedb.org/3';
typedef MoviesPage = ({List<Movie> movies, int total});
typedef Genre = ({int id, String name});
typedef WatchProvider = ({String name, String logoUrl});

class MovieApi {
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
      throw Exception('Failed to fetch popular movies');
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
    movies.sort((a, b) => a.releaseDate.compareTo(b.releaseDate));
    return movies;
  }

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

  Future<MoviesPage> getNewReleases(
    int? genreId,
    String language,
    String mediaType,
    int page,
  ) async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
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
    if (response.statusCode == 404) return [];
    if (response.statusCode != 200) {
      throw Exception('Failed to fetch recommendations');
    }
    final List results = jsonDecode(response.body)['results'];
    return results
        .map((json) => Movie.fromJson(json, mediaType: mediaType))
        .toList();
  }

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
    if (israel == null) return [];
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
