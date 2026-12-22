// ─── שלושת כפתורי הסימון של כותר ─────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/movie.dart';
import '../providers/movie_lists_provider.dart';
import '../theme/app_theme.dart';
import '../models/media_details.dart';
import '../models/part_mark.dart';
import '../providers/part_marks_provider.dart';

/// מועדף, צפיתי, רוצה לצפות. מופיע במסך הפרטים ובהצצה המהירה.
class ListButtons extends ConsumerWidget {
  final Movie movie;
  final List<Season>? seasons;

  const ListButtons({super.key, required this.movie, this.seasons});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _button(
          ref,
          favoritesProvider,
          Icons.favorite,
          Icons.favorite_border,
          l10n.addToFavorites,
        ),
        movie.mediaType == 'tv'
            ? _seriesWatchButton(ref, l10n.alreadySeen)
            : _button(
                ref,
                watchedProvider,
                Icons.check_circle,
                Icons.check_circle_outline,
                l10n.alreadySeen,
              ),
        _button(
          ref,
          watchlistProvider,
          Icons.bookmark,
          Icons.bookmark_border,
          l10n.wantToWatch,
        ),
      ],
    );
  }

  /// כפתור אחד לרשימה אחת. מלא וירוק כשהכותר נמצא בה.
  Widget _button(
    WidgetRef ref,
    NotifierProvider<MovieListNotifier, List<Movie>> provider,
    IconData iconOn,
    IconData iconOff,
    String tooltip,
  ) {
    final isInList = ref.watch(provider).any((m) => m.isSame(movie));
    return IconButton(
      tooltip: tooltip,
      icon: Icon(
        isInList ? iconOn : iconOff,
        color: isInList ? AppColors.accent : AppColors.textSecondary,
      ),
      onPressed: () => ref.read(provider.notifier).toggle(movie),
    );
  }

  /// בסדרה "צפיתי" מסמן את כל הפרקים. כבוי עד שמספר הפרקים מגיע מהשרת.
  Widget _seriesWatchButton(WidgetRef ref, String tooltip) {
    final marks = allEpisodes(movie, seasons ?? []);
    final watched = ref.watch(watchedPartsProvider);
    final count = marks.where((m) => watched.any((w) => w.isSame(m))).length;
    final isAll = marks.isNotEmpty && count == marks.length;
    return IconButton(
      tooltip: tooltip,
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
