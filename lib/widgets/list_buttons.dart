import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/movie.dart';
import '../providers/movie_lists_provider.dart';
import '../theme/app_theme.dart';
import '../models/media_details.dart';
import '../models/part_mark.dart';
import '../providers/part_marks_provider.dart';

class ListButtons extends ConsumerWidget {
  final Movie movie;
  final List<Season>? seasons;

  const ListButtons({super.key, required this.movie, this.seasons});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisSize: MainAxisSize.min, // (A)
      children: [
        _button(
          ref,
          favoritesProvider,
          Icons.favorite,
          Icons.favorite_border,
          'Add to favorites',
        ),
        movie.mediaType == 'tv'
            ? _seriesWatchButton(ref)
            : _button(
                ref,
                watchedProvider,
                Icons.check_circle,
                Icons.check_circle_outline,
                'Already seen',
              ),
        _button(
          ref,
          watchlistProvider,
          Icons.bookmark,
          Icons.bookmark_border,
          'Want to watch',
        ),
      ],
    );
  }

  Widget _button(
    // (B)
    WidgetRef ref,
    NotifierProvider<MovieListNotifier, List<Movie>> provider,
    IconData iconOn,
    IconData iconOff,
    String tooltip,
  ) {
    final isInList = ref.watch(provider).any((m) => m.isSame(movie)); // (C)
    return IconButton(
      tooltip: tooltip,
      icon: Icon(
        isInList ? iconOn : iconOff,
        color: isInList ? AppColors.accent : AppColors.textSecondary,
      ),
      onPressed: () => ref.read(provider.notifier).toggle(movie),
    );
  }

  Widget _seriesWatchButton(WidgetRef ref) {
    final marks = allEpisodes(movie, seasons ?? []);
    final watched = ref.watch(watchedPartsProvider);
    final count = marks.where((m) => watched.any((w) => w.isSame(m))).length;
    final isAll = marks.isNotEmpty && count == marks.length;
    return IconButton(
      tooltip: 'Already seen',
      icon: Icon(
        isAll ? Icons.check_circle : Icons.check_circle_outline,
        color: isAll ? AppColors.accent : AppColors.textSecondary,
      ),
      onPressed: marks.isEmpty
          ? null
          : () => ref.read(watchedPartsProvider.notifier).setAll(marks, !isAll),
    );
  }
}
