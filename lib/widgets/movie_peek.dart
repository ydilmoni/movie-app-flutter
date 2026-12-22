// ─── הצצה מהירה ──────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/movie.dart';
import '../providers/details_provider.dart';
import '../theme/app_theme.dart';
import 'list_buttons.dart';
import '../screens/details_screen.dart';
import '../providers/part_marks_provider.dart';

/// חלון שנפתח בלחיצה ארוכה על כרטיס: שם מלא, פוסטר, כפתורי סימון ותקציר.
class MoviePeek extends ConsumerWidget {
  final Movie movie;
  final PartsProvider? filterBy;
  static const posterHeight = 200.0;

  const MoviePeek({super.key, required this.movie, this.filterBy});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final details = ref.watch(detailsProvider(movie)).value;
    return Dialog(
      child: InkWell(
        // מסך הפרטים מחליף את החלון, ולכן חזרה אחורה מובילה לגריד ולא לחלון.
        onTap: () => Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                DetailsScreen(movie: movie, filterBy: filterBy),
          ),
        ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (movie.posterUrl != null)
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    child: Image.network(movie.posterUrl!, height: posterHeight),
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              Text(movie.title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              ListButtons(movie: movie, seasons: details?.seasons),
              const SizedBox(height: AppSpacing.sm),
              Text(details?.overview ?? ''),
            ],
          ),
          ),
        ),
      ),
    );
  }
}