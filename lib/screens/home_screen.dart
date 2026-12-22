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
import '../providers/for_you_provider.dart';
import '../widgets/movie_grid.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);
    final mediaType = ref.watch(mediaTypeProvider);
    final genreId = ref.watch(selectedGenreProvider);
    final feed = ref.watch(homeFeedProvider);
    return Column(
      children: [
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [MediaTypeToggle(), FeedToggle()],
          ),
        ),
        if (feed != HomeFeed.forYou) const GenreBar(),
        Expanded(
          child: feed == HomeFeed.forYou
              ? const ForYouGrid()
              : PagedGrid(
                  key: ValueKey('$language $mediaType $genreId $feed'),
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

class FeedToggle extends ConsumerWidget {
  const FeedToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final feed = ref.watch(homeFeedProvider);
    return SegmentedButton<HomeFeed>(
      segments: [
        ButtonSegment(value: HomeFeed.popular, label: Text(l10n.popular)),
        ButtonSegment(value: HomeFeed.newest, label: Text(l10n.newest)),
        ButtonSegment(value: HomeFeed.forYou, label: Text(l10n.forYou)),
      ],
      selected: {feed},
      onSelectionChanged: (selection) =>
          ref.read(homeFeedProvider.notifier).select(selection.first),
      showSelectedIcon: false,
    );
  }
}

class ForYouGrid extends ConsumerWidget {
  const ForYouGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ref.watch(forYouProvider).when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text(l10n.loadError)),
      data: (movies) => movies.isEmpty
          ? Center(child: Text(l10n.noRecommendations))
          : MovieGrid(movies: movies),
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
