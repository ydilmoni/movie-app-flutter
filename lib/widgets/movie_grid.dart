import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/movie.dart';
import 'movie_card.dart';
import '../providers/part_marks_provider.dart';

class MovieGrid extends StatelessWidget {
  final List<Movie> movies;
  final PartsProvider? filterBy;

  const MovieGrid({super.key, required this.movies, this.filterBy});

  @override
  Widget build(BuildContext context) {
    return GridView.extent(
      maxCrossAxisExtent: 200,   // רוחב מקסימלי של כל משבצת
      childAspectRatio: 0.58,      // רוחב חלקי גובה: כל משבצת גבוהה פי 2 מרוחבה
      mainAxisSpacing: AppSpacing.sm,         // רווח בין שורות
      crossAxisSpacing: AppSpacing.sm,        // רווח בין טורים
      padding: const EdgeInsets.all(AppSpacing.md),
      children: movies.map((movie) => 
                    MovieCard(
                      movie: movie,
                      filterBy: filterBy,
                      )).toList(),
                    );
  }
}