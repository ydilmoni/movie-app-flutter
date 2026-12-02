import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/movie.dart';
import '../theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/movie_lists_provider.dart';
import '../screens/details_screen.dart';
import '../providers/part_marks_provider.dart';
import '../models/part_mark.dart';
import '../providers/details_provider.dart';
import 'movie_peek.dart';

class MovieCard extends ConsumerWidget {
  final Movie movie;
  final PartsProvider? filterBy;

  const MovieCard({super.key, required this.movie, this.filterBy});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final favorites = ref.watch(favoritesProvider);
    final isFavorite = favorites.any((m) => m.isSame(movie));
    final watchlist = ref.watch(watchlistProvider);
    final isInWatchlist = watchlist.any((m) => m.isSame(movie));
    final isTv = movie.mediaType == 'tv';
    final seasons = isTv
        ? ref.watch(detailsProvider(movie)).value?.seasons
        : null;
    final episodes = seasons == null
        ? <PartMark>[]
        : allEpisodes(movie, seasons);
    final watchedParts = ref.watch(watchedPartsProvider);
    final isItWatched = isTv
        ? episodes.isNotEmpty &&
              episodes.every((m) => watchedParts.any((w) => w.isSame(m)))
        : ref.watch(watchedProvider).any((m) => m.isSame(movie));

    final year = movie.releaseDate.length >= 4
        ? movie.releaseDate.substring(0, 4)
        : '';
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxs), // רווח בין הגבול לתוכן
      decoration: BoxDecoration(
        border: Border.all(
          color: isFavorite
              ? AppColors.accent
              : AppColors.surfaceHigh, // ירוק למועדף, אפור לשאר
          width: 1,
        ),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            DetailsScreen(movie: movie, filterBy: filterBy),
                      ),
                    ),
                    onLongPress: () => showDialog(
                      context: context,
                      builder: (context) => MoviePeek(movie: movie, filterBy: filterBy),                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.poster),
                      child: movie.posterUrl == null
                          ? Container(
                              color: AppColors.surfaceHigh,
                              child: const Icon(
                                Icons.movie,
                                color: AppColors.textSecondary,
                              ),
                            )
                          : Image.network(movie.posterUrl!, fit: BoxFit.cover),
                    ),
                  ),
                ),
                Positioned(
                  top: 4,
                  left: 4,
                  child: _PosterButton(
                    icon: isInWatchlist
                        ? Icons.bookmark
                        : Icons.bookmark_border,
                    isSelected: isInWatchlist,
                    tooltip: l10n.wantToWatch,
                    onPressed: () =>
                        ref.read(watchlistProvider.notifier).toggle(movie),
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 8,
                  child: _PosterButton(
                    icon: isItWatched
                        ? Icons.check_circle
                        : Icons.check_circle_outline,
                    isSelected: isItWatched,
                    tooltip: l10n.alreadySeen,
                    onPressed: () {
                      if (!isTv) {
                        ref.read(watchedProvider.notifier).toggle(movie);
                      } else if (episodes.isNotEmpty) {
                        ref
                            .read(watchedPartsProvider.notifier)
                            .setAll(episodes, !isItWatched);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          Row(
            crossAxisAlignment:
                CrossAxisAlignment.start, // ← חדש: ילדים צמודים למעלה
            children: [
              IconButton(
                iconSize: AppSizes.iconLg, // גדול: בערך בגובה 3 השורות
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite
                      ? AppColors.accent
                      : AppColors.textSecondary,
                ),
                tooltip: l10n.addToFavorites,
                onPressed: () =>
                    ref.read(favoritesProvider.notifier).toggle(movie),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start, // טקסט צמוד לשמאל
                  children: [
                    Text(
                      movie.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      year,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PosterButton extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final String tooltip;
  final VoidCallback onPressed;

  const _PosterButton({
    required this.icon,
    required this.isSelected,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.black54,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        iconSize: AppSizes.iconMd,
        padding: const EdgeInsets.all(AppSpacing.xs),
        constraints: const BoxConstraints(),
        tooltip: tooltip,
        icon: Icon(icon, color: isSelected ? AppColors.accent : Colors.white70),
        onPressed: onPressed,
      ),
    );
  }
}
