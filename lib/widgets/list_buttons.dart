// ─── שלושת כפתורי הסימון של כותר ─────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/movie.dart';
import '../providers/movie_lists_provider.dart';
import 'mark_icon.dart';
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
          MarkKind.favorite,
          l10n.addToFavorites,
        ),
        movie.mediaType == 'tv'
            ? _seriesWatchButton(ref, l10n.alreadySeen)
            : _button(
                ref,
                watchedProvider,
                MarkKind.watched,
                l10n.alreadySeen,
              ),
        _button(
          ref,
          watchlistProvider,
          MarkKind.watchlist,
          l10n.wantToWatch,
        ),
      ],
    );
  }

  /// כפתור אחד לרשימה אחת. מלא וירוק כשהכותר נמצא בה.
  Widget _button(
    WidgetRef ref,
    NotifierProvider<MovieListNotifier, List<Movie>> provider,
    MarkKind kind,
    String tooltip,
  ) {
    final isInList = ref.watch(provider).any((m) => m.isSame(movie));
    return IconButton(
      tooltip: tooltip,
      icon: MarkIcon(kind, isOn: isInList),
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
      icon: MarkIcon(MarkKind.watched, isOn: isAll),
      onPressed: marks.isEmpty
          ? null
          : () => ref.read(watchedPartsProvider.notifier).setAll(marks, !isAll),
    );
  }
}
