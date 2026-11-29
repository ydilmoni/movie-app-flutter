import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/movie.dart';
import '../services/marks_repository.dart';
import 'package:flutter/foundation.dart';
class MovieListNotifier extends Notifier<List<Movie>> {
  MovieListNotifier(this.listName);
  final String listName;

  @override
  List<Movie> build() {
    final userId = ref.watch(userIdProvider).value;
    if (userId == null) return [];
    _load();
    return [];
  }

  Future<void> _load() async {
    final rows = await ref.read(marksRepositoryProvider).fetch(listName);
    if (!ref.mounted) return;
    state = [for (final r in rows) if (r.part == '') r.movie];
  }

  bool contains(Movie movie) => state.any((m) => m.isSame(movie));

  Future<void> toggle(Movie movie) async {
    final repo = ref.read(marksRepositoryProvider);
    final wasIn = contains(movie);
    state = wasIn
        ? state.where((m) => !m.isSame(movie)).toList()
        : [...state, movie];
    try {
      if (wasIn) {
        await repo.remove(listName, movie, ['']);
      } else {
        await repo.add(listName, movie, ['']);
      }
    } catch (e) {
      debugPrint('save failed: $e');
      await _load();
    }
  }
}

final favoritesProvider = NotifierProvider<MovieListNotifier, List<Movie>>(
  () => MovieListNotifier('favorites'),
);

final watchedProvider = NotifierProvider<MovieListNotifier, List<Movie>>(
  () => MovieListNotifier('watched'),
);

final watchlistProvider = NotifierProvider<MovieListNotifier, List<Movie>>(
  () => MovieListNotifier('watchlist'),
);
