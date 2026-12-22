// ─── מסך הפרטים של כותר אחד ──────────────────────────────────────────────────
// נפתח בלחיצה על פוסטר. השם והפוסטר מגיעים מהכרטיס ומוצגים מיד,
// והשאר מצטרף כשהוא מגיע מהשרת.
// לטלפון ולמסך רחב יש סידור שונה של אותם חלקים בדיוק.

import 'package:flutter/material.dart';
import '../models/movie.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/details_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/collection_row.dart';
import '../widgets/seasons_section.dart';
import '../widgets/list_buttons.dart';
import '../widgets/expandable_text.dart';
import '../models/media_details.dart';
import '../providers/language_provider.dart';
import '../providers/part_marks_provider.dart';
import '../widgets/watch_providers_row.dart';
import '../l10n/app_localizations.dart';
import '../widgets/scrolling_text.dart';

/// אם הגיעו לכאן מתוך רשימה, הסינון אומר איזו, ומועבר לאזור העונות.
class DetailsScreen extends ConsumerWidget {
  final Movie movie;
  final PartsProvider? filterBy;
  static const wideBreakpoint = 700.0;

  const DetailsScreen({super.key, required this.movie, this.filterBy});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailsAsync = ref.watch(detailsProvider(movie));
    // הפרטים, או ריק כל עוד הם בדרך. כל חלק במסך בודק את זה בעצמו.
    final loaded = detailsAsync.value;
    final language = ref.watch(languageProvider);
    final yearText = Text(
      _years(loaded, language),
      // טווח שנים נכתב משמאל לימין גם בעברית, אחרת ההתחלה והסוף מתחלפים.
      textDirection: TextDirection.ltr,
      style: Theme.of(context).textTheme.titleMedium,
    );
    // כל חלק נבנה פעם אחת כאן, ולמטה רק מסדרים אותם לפי רוחב המסך.
    final title = Text(
      movie.title,
      style: Theme.of(context).textTheme.headlineSmall,
    );
    final genres = loaded == null
        ? const SizedBox.shrink()
        : Text(
            loaded.genres.join(' · '),
            style: const TextStyle(color: AppColors.textSecondary),
          );
    // שלושה מצבים: טעינה, שגיאה, או התקציר עצמו.
    final overview = detailsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Text(AppLocalizations.of(context)!.loadError),
      data: (details) => ExpandableText(text: details.overview),
    );
    // מה שמופיע מתחת בשני הסידורים. כל חלק מוצג רק אם יש לו תוכן:
    // אוסף קיים רק בסרטים מסוימים, ועונות רק בסדרות.
    final extras = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.lg),
        WatchProvidersRow(movie: movie),
        if (loaded != null && loaded.collectionId != null) ...[
          const SizedBox(height: AppSpacing.lg),
          CollectionRow(collectionId: loaded.collectionId!),
        ],
        if (loaded != null && loaded.seasons.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          SeasonsSection(
            series: movie,
            seasons: loaded.seasons,
            filterBy: filterBy,
          ),
        ],
      ],
    );

    return Scaffold(
      appBar: AppBar(title: ScrollingText(movie.title)),
      // בודק כמה מקום יש באמת, ולכן מגיב גם לשינוי גודל החלון.
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > wideBreakpoint;
          return ListView(
            padding:
                const EdgeInsets.all(AppSpacing.lg) +
                // מוסיף את השטח שהטלפון תופס, כדי שהתוכן לא יוסתר מתחת לכפתורים שלו.
                MediaQuery.paddingOf(context),
            // מסך רחב: הפוסטר בצד, וכל השאר לידו. טלפון: הכול זה מתחת לזה.
            children: isWide
                ? [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _poster(220),
                        const SizedBox(width: AppSpacing.xl),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 16,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  title,
                                  yearText,
                                  genres,
                                  ListButtons(
                                    movie: movie,
                                    seasons: loaded?.seasons,
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              overview,
                            ],
                          ),
                        ),
                      ],
                    ),
                    extras,
                  ]
                : [
                    title,
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _poster(130),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              yearText,
                              const SizedBox(height: AppSpacing.xs),
                              genres,
                              const SizedBox(height: AppSpacing.sm),
                              ListButtons(
                                movie: movie,
                                seasons: loaded?.seasons,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    overview,
                    extras,
                  ],
          );
        },
      ),
    );
  }

  /// הפוסטר ברוחב מבוקש. בלי פוסטר נשאר מקום ריק, כדי שהסידור לא יזוז.
  Widget _poster(double width) {
    return SizedBox(
      width: width,
      child: movie.posterUrl == null
          ? null
          : ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.card),
              child: Image.network(movie.posterUrl!),
            ),
    );
  }

  /// בסרט: שנת היציאה. בסדרה: טווח שנים, או "היום" אם היא עוד בהפקה.
  String _years(MediaDetails? loaded, String language) {
    final start = movie.releaseDate.split('-').first;
    if (loaded == null || movie.mediaType != 'tv') return start;
    if (loaded.inProduction)
      return '$start–${language == 'he-IL' ? 'היום' : 'Today'}';
    final end = loaded.lastAirDate.split('-').first;
    // סדרה שהתחילה ונגמרה באותה שנה מוצגת עם שנה אחת.
    if (end.isEmpty || end == start) return start;
    return '$start–$end';
  }
}
