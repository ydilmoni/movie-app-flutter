// ─── מסך אחד לשלוש הרשימות ───────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/movie.dart';
import '../models/part_mark.dart';
import '../providers/movie_lists_provider.dart';
import '../providers/part_marks_provider.dart';
import '../widgets/movie_grid.dart';

/// מועדפים, רוצה לצפות וצפיתי. ההבדל ביניהם הוא רק במה שמועבר לכאן.
class MovieListScreen extends ConsumerWidget {
  final NotifierProvider<MovieListNotifier, List<Movie>> provider;
  final NotifierProvider<PartMarksNotifier, List<PartMark>> partsProvider;
  final String emptyMessage;

  const MovieListScreen({
    super.key,
    required this.provider,
    required this.partsProvider,
    required this.emptyMessage,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final movies = ref.watch(provider);
    final parts = ref.watch(partsProvider);

    // סדרה מופיעה ברשימה גם אם סומנו בה רק עונה או פרק, ורק פעם אחת.
    final all = [...movies];
    for (final mark in parts) {
      if (!all.any((m) => m.isSame(mark.series))) {
        all.add(mark.series);
      }
    }

    if (all.isEmpty) {
      return Center(child: Text(emptyMessage));
    }
    return MovieGrid(movies: all, filterBy: partsProvider);  }
}