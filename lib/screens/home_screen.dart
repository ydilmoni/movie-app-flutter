import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movie_app/providers/language_provider.dart';
import '../providers/search_provider.dart';
import '../widgets/movie_grid.dart';
import '../providers/media_type_provider.dart';
import '../widgets/movie_card.dart';
import 'dart:math';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);
    final mediaType = ref.watch(mediaTypeProvider);
    final query = ref.watch(searchQueryProvider);
    final genreId = ref.watch(selectedGenreProvider);    
    final total = ref.watch(moviesPageProvider(1)).value?.total;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                decoration: const InputDecoration(hintText: 'Search movies...'),
                onSubmitted: (String userSearchInput) {
                  ref
                      .read(searchQueryProvider.notifier)
                      .setQuery(userSearchInput);
                },
              ),
            ),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'movie', label: Text('Movies')),
                ButtonSegment(value: 'tv', label: Text('Series')),
              ],
              selected: {mediaType},
              onSelectionChanged: (selection) => ref
                  .read(mediaTypeProvider.notifier)
                  .setMediaType(selection.first),
              showSelectedIcon: false,
            ),
          ],
        ),
        if (query.isEmpty) const GenreBar(),
        Expanded(
          child: GridView.builder(
            key: ValueKey('$query $language $mediaType $genreId'),            itemCount: total == null ? null : min(total, maxResults),
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 200,
              childAspectRatio: 0.58,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemBuilder: (context, index) => PagedMovieCard(index: index),
          ),
        ),
      ],
    );
  }
}

const pageSize = 20;
const maxResults = 10000;

class PagedMovieCard extends ConsumerWidget {
  final int index;
  const PagedMovieCard({super.key, required this.index});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = index ~/ pageSize + 1;
    final indexInPage = index % pageSize;
    if (indexInPage == 15) ref.watch(moviesPageProvider(page + 1));
    final pageAsync = ref.watch(moviesPageProvider(page));
    if (pageAsync.hasError) {
      return Center(
        child: IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: () => ref.invalidate(moviesPageProvider(page)),
        ),
      );
    }
    final movies = pageAsync.value?.movies;
    if (movies == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (indexInPage >= movies.length) return const SizedBox.shrink();
    return MovieCard(movie: movies[indexInPage]);
  }
}

class GenreBar extends ConsumerWidget {
  const GenreBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final genres = ref.watch(genresProvider).value ?? [];
    final selected = ref.watch(selectedGenreProvider);
    final notifier = ref.read(selectedGenreProvider.notifier);
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          ChoiceChip(
            label: const Text('All'),
            selected: selected == null,
            onSelected: (_) => notifier.select(null),
          ),
          for (final genre in genres)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: ChoiceChip(
                label: Text(genre.name),
                selected: selected == genre.id,
                onSelected: (_) => notifier.select(genre.id),
              ),
            ),
        ],
      ),
    );
  }
}
