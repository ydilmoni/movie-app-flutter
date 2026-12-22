import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/movie.dart';
import 'language_provider.dart';
import 'media_type_provider.dart';
import 'movie_lists_provider.dart';
import 'part_marks_provider.dart';
import 'search_provider.dart';

const maxSources = 20;

final similarProvider =
    FutureProvider.family<List<Movie>, ({int id, String mediaType})>((ref, key) {
  final language = ref.watch(languageProvider);
  final api = ref.watch(movieApiProvider);
  return api.getRecommendations(key.id, key.mediaType, language);
});

final forYouProvider = FutureProvider<List<Movie>>((ref) async {
  final mediaType = ref.watch(mediaTypeProvider);
  Set<int> idsIn(Iterable<Movie> movies) => {
    for (final m in movies)
      if (m.mediaType == mediaType) m.id,
  };

  final favorites = idsIn([
    ...ref.watch(favoritesProvider),
    ...ref.watch(favoritePartsProvider).map((mark) => mark.series),
  ]);
  final known = {
    ...favorites,
    ...idsIn(ref.watch(watchedProvider)),
    ...idsIn(ref.watch(watchlistProvider)),
    ...idsIn(ref.watch(watchedPartsProvider).map((mark) => mark.series)),
    ...idsIn(ref.watch(watchlistPartsProvider).map((mark) => mark.series)),
  };

  final sources = favorites.toList().reversed.take(maxSources);
  final lists = await Future.wait([
    for (final id in sources)
      ref.watch(similarProvider((id: id, mediaType: mediaType)).future),
  ]);
  return rankRecommendations(lists, known);
});

List<Movie> rankRecommendations(List<List<Movie>> lists, Set<int> known) {
  final scores = <int, double>{};
  final byId = <int, Movie>{};
  for (final list in lists) {
    for (final (index, movie) in list.indexed) {
      if (known.contains(movie.id)) continue;
      byId[movie.id] = movie;
      scores[movie.id] = (scores[movie.id] ?? 0) + 1 - index / 100;
    }
  }
  return byId.values.toList()
    ..sort((a, b) => scores[b.id]!.compareTo(scores[a.id]!));
}