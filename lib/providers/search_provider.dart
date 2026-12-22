import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/movie_api.dart';
import 'language_provider.dart';
import 'media_type_provider.dart';

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String text) {
    state = text.trim();
  }
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

class SelectedGenreNotifier extends Notifier<int?> {
  @override
  int? build() {
    ref.watch(mediaTypeProvider);
    return null;
  }

  void select(int? genreId) => state = genreId;
}

final selectedGenreProvider = NotifierProvider<SelectedGenreNotifier, int?>(
  SelectedGenreNotifier.new,
);
class ShowNewNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setShowNew(bool value) => state = value;
}

final showNewProvider = NotifierProvider<ShowNewNotifier, bool>(
  ShowNewNotifier.new,
);

final movieApiProvider = Provider<MovieApi>((ref) => MovieApi());
final moviesPageProvider = FutureProvider.family<MoviesPage, int>((ref, page) {
  final api = ref.watch(movieApiProvider);
  final language = ref.watch(languageProvider);
  final movieType = ref.watch(mediaTypeProvider);
  final genreId = ref.watch(selectedGenreProvider);
  final showNew = ref.watch(showNewProvider);

  if (showNew) {
    return api.getNewReleases(genreId, language, movieType, page);
  }
  if (genreId != null) {
    return api.discoverByGenre(genreId, language, movieType, page);
  }
  return api.getPopularMovies(language, movieType, page);
});

final genresProvider = FutureProvider<List<Genre>>((ref) {
  final api = ref.watch(movieApiProvider);
  final language = ref.watch(languageProvider);
  final movieType = ref.watch(mediaTypeProvider);
  return api.getGenres(movieType, language);
});

final searchPageProvider = FutureProvider.family<MoviesPage, int>((ref, page) {
  final query = ref.watch(searchQueryProvider);
  final api = ref.watch(movieApiProvider);
  final language = ref.watch(languageProvider);
  final movieType = ref.watch(mediaTypeProvider);
  return api.searchMovies(query, language, movieType, page);
});
