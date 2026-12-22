import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:movie_app/providers/language_provider.dart';
import '../providers/search_provider.dart';
import '../providers/media_type_provider.dart';
import '../widgets/movie_card.dart';
import '../widgets/skeleton_card.dart';
import 'dart:math';
import '../l10n/app_localizations.dart';
import '../services/movie_api.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);
    final mediaType = ref.watch(mediaTypeProvider);
    final genreId = ref.watch(selectedGenreProvider);
    final showNew = ref.watch(showNewProvider);
    return Column(
      children: [
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [MediaTypeToggle(), NewToggle()],
          ),
        ),
        const GenreBar(),
        Expanded(
          child: PagedGrid(
            key: ValueKey('$language $mediaType $genreId $showNew'),
            pageProvider: moviesPageProvider,
          ),
        ),
      ],
    );
  }
}

class MediaTypeToggle extends ConsumerWidget {
  const MediaTypeToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final mediaType = ref.watch(mediaTypeProvider);
    return SegmentedButton<String>(
      segments: [
        ButtonSegment(value: 'movie', label: Text(l10n.movies)),
        ButtonSegment(value: 'tv', label: Text(l10n.series)),
      ],
      selected: {mediaType},
      onSelectionChanged: (selection) =>
          ref.read(mediaTypeProvider.notifier).setMediaType(selection.first),
      showSelectedIcon: false,
    );
  }
}

class NewToggle extends ConsumerWidget {
  const NewToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final showNew = ref.watch(showNewProvider);
    return SegmentedButton<bool>(
      segments: [
        ButtonSegment(value: false, label: Text(l10n.popular)),
        ButtonSegment(value: true, label: Text(l10n.newest)),
      ],
      selected: {showNew},
      onSelectionChanged: (selection) =>
          ref.read(showNewProvider.notifier).setShowNew(selection.first),
      showSelectedIcon: false,
    );
  }
}

class PagedGrid extends ConsumerWidget {
  final FutureProviderFamily<MoviesPage, int> pageProvider;
  const PagedGrid({super.key, required this.pageProvider});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = ref.watch(pageProvider(1)).value?.total;
    return GridView.builder(
      itemCount: total == null ? null : min(total, maxResults),
      padding: const EdgeInsets.all(AppSpacing.md),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        childAspectRatio: 0.58,
        mainAxisSpacing: AppSpacing.sm,
        crossAxisSpacing: AppSpacing.sm,
      ),
      itemBuilder: (context, index) =>
          PagedMovieCard(index: index, pageProvider: pageProvider),
    );
  }
}

const pageSize = 20;
const maxResults = 10000;

class PagedMovieCard extends ConsumerWidget {
  final int index;
  final FutureProviderFamily<MoviesPage, int> pageProvider;
  const PagedMovieCard({
    super.key,
    required this.index,
    required this.pageProvider,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = index ~/ pageSize + 1;
    final indexInPage = index % pageSize;
    if (indexInPage == 15) ref.watch(pageProvider(page + 1));
    final pageAsync = ref.watch(pageProvider(page));
    if (pageAsync.hasError) {
      return Center(
        child: IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: () => ref.invalidate(pageProvider(page)),
        ),
      );
    }
    final movies = pageAsync.value?.movies;
    if (movies == null) {
      return const SkeletonCard();
    }
    if (indexInPage >= movies.length) return const SizedBox.shrink();
    return MovieCard(movie: movies[indexInPage]);
  }
}

class GenreBar extends ConsumerWidget {
  const GenreBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final genres = ref.watch(genresProvider).value ?? [];
    final selected = ref.watch(selectedGenreProvider);
    final notifier = ref.read(selectedGenreProvider.notifier);
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        children: [
          ChoiceChip(
            label: Text(l10n.all),
            selected: selected == null,
            onSelected: (_) => notifier.select(null),
          ),
          for (final genre in genres)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: AppSpacing.sm),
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
