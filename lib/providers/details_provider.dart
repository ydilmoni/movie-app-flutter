import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/movie.dart';
import '../models/media_details.dart';
import 'search_provider.dart';
import 'language_provider.dart';
import '../models/episode.dart';
import '../services/movie_api.dart';

final detailsProvider = FutureProvider.autoDispose.family<MediaDetails, Movie>((ref, movie) {
  final api = ref.watch(movieApiProvider);
  final language = ref.watch(languageProvider);
  return api.getDetails(movie.id, movie.mediaType, language);
});

final watchProvidersProvider =
    FutureProvider.autoDispose.family<List<WatchProvider>, Movie>((ref, movie) {
  final api = ref.watch(movieApiProvider);
  return api.getWatchProviders(movie.mediaType, movie.id);
});

final collectionProvider = FutureProvider.autoDispose.family<List<Movie>, int>((ref, collectionId) {
  final api = ref.watch(movieApiProvider);
  final language = ref.watch(languageProvider);
  return api.getCollection(collectionId, language);
});

final seasonProvider = FutureProvider.autoDispose.family<List<Episode>, ({int tvId, int season})>((ref, key) {
  final api = ref.watch(movieApiProvider);
  final language = ref.watch(languageProvider);
  return api.getSeason(key.tvId, key.season, language);
});