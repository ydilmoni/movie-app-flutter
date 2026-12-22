// ─── המסך הראשי, והגריד שמשותף לו ולחיפוש ────────────────────────────────────
// למעלה המתגים ושורת הז'אנרים, ומתחתיהם רשימת הכותרים.
// הרשימה נטענת בעמודים של עשרים, לפי הגלילה.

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

/// מחליט איזה גריד להציג לפי הבחירה במתג.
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
          // אם אין מקום לשני המתגים בשורה אחת, השני יורד לשורה הבאה.
          child: Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [MediaTypeToggle(), FeedToggle()],
          ),
        ),
        // ההמלצות לא מסוננות לפי ז'אנר, ולכן השורה מוסתרת שם.
        if (feed != HomeFeed.forYou) const GenreBar(),
        Expanded(
          child: feed == HomeFeed.forYou
              ? const ForYouGrid()
              : PagedGrid(
                  // כל שינוי בבחירה יוצר מפתח חדש, ולכן גריד חדש שמתחיל מלמעלה.
                  key: ValueKey('$language $mediaType $genreId $feed'),
                  pageProvider: moviesPageProvider,
                ),
        ),
      ],
    );
  }
}

/// המתג בין סרטים לסדרות. מופיע גם במסך החיפוש.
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
      // הרכיב תומך בכמה בחירות יחד, ולכן הוא מצפה לקבוצה גם כשנבחר רק ערך אחד.
      selected: {mediaType},
      onSelectionChanged: (selection) =>
          ref.read(mediaTypeProvider.notifier).setMediaType(selection.first),
      showSelectedIcon: false,
    );
  }
}

/// המתג בין פופולרי, חדש ובשבילי.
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

/// הצגת ההמלצות. הן מגיעות כרשימה אחת שלמה, ולכן אין כאן עמודים.
class ForYouGrid extends ConsumerWidget {
  const ForYouGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ref.watch(forYouProvider).when(
      // בזמן עדכון הרשימה הישנה נשארת על המסך, כדי שלא יהיה הבהוב.
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text(l10n.loadError)),
      data: (movies) => movies.isEmpty
          ? Center(child: Text(l10n.noRecommendations))
          : MovieGrid(movies: movies),
    );
  }
}

/// גריד שמביא עמודים לפי הגלילה. מקבל מבחוץ מאיפה להביא אותם,
/// ולכן אותו קוד משמש גם את המסך הראשי וגם את החיפוש.
class PagedGrid extends ConsumerWidget {
  final FutureProviderFamily<MoviesPage, int> pageProvider;
  const PagedGrid({super.key, required this.pageProvider});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // המספר הכולל מגיע עם העמוד הראשון, והוא קובע כמה משבצות יש בגריד.
    final total = ref.watch(pageProvider(1)).value?.total;
    return GridView.builder(
      // לפני שהוא הגיע אין גבול, ומוצגים כרטיסי טעינה.
      itemCount: total == null ? null : min(total, maxResults),
      padding: const EdgeInsets.all(AppSpacing.md),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        childAspectRatio: 0.58,
        mainAxisSpacing: AppSpacing.sm,
        crossAxisSpacing: AppSpacing.sm,
      ),
      // בונה רק את הכרטיסים שקרובים למסך, ולא את כל אלפי התוצאות.
      itemBuilder: (context, index) =>
          PagedMovieCard(index: index, pageProvider: pageProvider),
    );
  }
}

// המאגר מחזיר עשרים כותרים בעמוד, ולא יותר מ־500 עמודים.
const pageSize = 20;
const maxResults = 10000;

/// משבצת אחת בגריד. יודעת רק את המקום שלה, ומחשבת לבד מאיזה עמוד להביא.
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
    // חלוקה שלמה נותנת את העמוד, והשארית נותנת את המקום בתוכו.
    // למשל משבצת 45 נמצאת בעמוד 3, במקום 5.
    final page = index ~/ pageSize + 1;
    final indexInPage = index % pageSize;
    // קרוב לסוף העמוד מביאים כבר את הבא, כדי שהגלילה לא תיעצר.
    if (indexInPage == 15) ref.watch(pageProvider(page + 1));
    final pageAsync = ref.watch(pageProvider(page));
    // רק העמוד שנכשל מציג כפתור לניסיון חוזר. השאר ממשיכים לעבוד.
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
    // לפעמים עמוד מגיע עם פחות מעשרים כותרים, ואז המשבצת נשארת ריקה.
    if (indexInPage >= movies.length) return const SizedBox.shrink();
    return MovieCard(movie: movies[indexInPage]);
  }
}

/// שורת הז'אנרים, נגללת לצדדים. הראשון הוא תמיד "הכל".
class GenreBar extends ConsumerWidget {
  const GenreBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    // עד שהז'אנרים מגיעים, או אם הבקשה נכשלה, מוצג רק "הכל".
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
              // רווח בתחילת השורה ולא בצד קבוע, כדי שיעבוד גם מימין לשמאל.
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
