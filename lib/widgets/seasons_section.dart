// ─── העונות והפרקים של סדרה ──────────────────────────────────────────────────
// ריבועי העונות, הפרקים של העונה שנבחרה, והסינון לפי מה שסומן.

import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/media_details.dart';
import '../providers/details_provider.dart';
import 'season_tile.dart';
import 'episode_tile.dart';
import '../models/episode.dart';
import '../utils/date_format.dart';
import '../theme/app_theme.dart';
import '../models/movie.dart';
import '../models/part_mark.dart';
import '../providers/part_marks_provider.dart';

/// אם הגיעו מתוך רשימה, הסינון מתחיל דלוק ולפי הרשימה הזו בלבד.
class SeasonsSection extends ConsumerStatefulWidget {
  final Movie series;
  final List<Season> seasons;
  final PartsProvider? filterBy;

  const SeasonsSection({
    super.key,
    required this.series,
    required this.seasons,
    this.filterBy,
  });

  @override
  ConsumerState<SeasonsSection> createState() => _SeasonsSectionState();
}

class _SeasonsSectionState extends ConsumerState<SeasonsSection> {
  static const gap = AppSpacing.sm;
  // האם להציג את כל העונות או רק שתי שורות.
  bool showAll = false;
  // כל הרשימות שאפשר לסנן לפיהן.
  static final List<PartsProvider> allLists = [
    favoritePartsProvider,
    watchlistPartsProvider,
    watchedPartsProvider,
  ];
  // הרשימות שמסננים לפיהן עכשיו. כל כפתור קטן מוסיף או מוריד אחת.
  late Set<PartsProvider> lists = widget.filterBy == null
      ? {...allLists}
      : {widget.filterBy!};
  // האם הסינון דלוק.
  // אם הכותר כולו סומן ולא חלקים ממנו, הסינון מתחיל כבוי, אחרת לא היו מוצגות עונות.
  late bool onlyMarked = widget.filterBy != null && _marks(lists).isNotEmpty;
  // העונה שהפרקים שלה פתוחים, או ריק אם עוד לא נבחרה עונה.
  int? selectedNumber;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final seasons = _filteredSeasons();
    // אין סימונים בסדרה: אין מה לסנן, ולכן הכפתור לא מופיע.
    final canFilter = onlyMarked || _marks(allLists).isNotEmpty;
    return LayoutBuilder(
      builder: (context, constraints) {
        // כמה ריבועים נכנסים ברוחב הזה. הרווח נוסף, כי אחרי הריבוע האחרון אין רווח.
        final perRow = ((constraints.maxWidth + gap) / (SeasonTile.width + gap))
            .floor();
        // שתי שורות, ולפחות ריבוע אחד בשורה גם במסך צר מאוד.
        final limit = (perRow < 1 ? 1 : perRow) * 2;
        final hasMore = seasons.length > limit;
        final visible = showAll || !hasMore
            ? seasons
            : seasons.take(limit).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (canFilter)
              Wrap(
                spacing: gap,
                runSpacing: gap,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TextButton.icon(
                    onPressed: () => setState(() => onlyMarked = !onlyMarked),
                    icon: Icon(
                      onlyMarked ? Icons.filter_alt_off : Icons.filter_alt,
                    ),
                    label: Text(onlyMarked ? l10n.showAll : l10n.onlyMarked),
                  ),
                  if (onlyMarked) ...[
                    _listChip(favoritePartsProvider, l10n.favorites),
                    _listChip(watchlistPartsProvider, l10n.watchlist),
                    _listChip(watchedPartsProvider, l10n.watched),
                  ],
                ],
              ),
            Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final season in visible)
                  SeasonTile(
                    series: widget.series,
                    season: season,
                    isSelected: season.number == selectedNumber,
                    onTap: () => setState(() => selectedNumber = season.number),
                  ),
              ],
            ),
            if (hasMore)
              TextButton.icon(
                onPressed: () => setState(() => showAll = !showAll),
                icon: Icon(showAll ? Icons.expand_less : Icons.expand_more),
                label: Text(showAll ? l10n.showLess : l10n.seeMore),
              ),
            if (selectedNumber != null) ...[
              const SizedBox(height: AppSpacing.lg),
              _buildEpisodes(selectedNumber!),
            ],
          ],
        );
      },
    );
  }

  /// כפתור קטן לרשימה אחת. דלוק פירושו שהרשימה משתתפת בסינון.
  Widget _listChip(PartsProvider list, String label) {
    return FilterChip(
      label: Text(label),
      selected: lists.contains(list),
      onSelected: (isOn) => setState(() {
        // יוצרים קבוצה חדשה בכל לחיצה, ולא משנים את הקיימת.
        lists = isOn ? {...lists, list} : lists.difference({list});
      }),
    );
  }


    /// הסימונים של הסדרה הזו בלבד, מכל הרשימות שהתקבלו.
    List<PartMark> _marks(Iterable<PartsProvider> from) {
    return [
      for (final list in from)
        ...ref.watch(list).where((m) => m.series.isSame(widget.series)),
    ];
  }

  /// עונה מוצגת אם היא סומנה, או אם סומן בה לפחות פרק אחד.
  List<Season> _filteredSeasons() {
    if (!onlyMarked) return widget.seasons;
    final marks = _marks(lists);
    return widget.seasons.where((s) {
      return marks.any(
        (m) =>
            m.part == seasonPart(s.number) ||
            m.part.startsWith('s${s.number}e'),
      );
    }).toList();
  }

  /// פרק מוצג אם הוא סומן, או אם סומנה כל העונה שלו.
  bool _isShown(int seasonNumber, int episodeNumber) {
    if (!onlyMarked) return true;
    return _marks(lists).any(
      (m) =>
          m.part == seasonPart(seasonNumber) ||
          m.part == episodePart(seasonNumber, episodeNumber),
    );
  }


  /// הפרקים של עונה אחת. הם מגיעים מהשרת רק אחרי שלוחצים עליה.
  Widget _buildEpisodes(int seasonNumber) {
    final episodesAsync = ref.watch(
      seasonProvider((tvId: widget.series.id, season: seasonNumber)),
    );

    return episodesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Text(AppLocalizations.of(context)!.loadError),
      data: (episodes) {
        final range = _dateRange(episodes);
        // טווח התאריכים מחושב מכל הפרקים, והסינון משפיע רק על הריבועים.
        final shown = episodes
            .where((e) => _isShown(seasonNumber, e.number))
            .toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (range.isNotEmpty) ...[
              Text(
                range,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final episode in shown)
                  EpisodeTile(
                    series: widget.series,
                    seasonNumber: seasonNumber,
                    episode: episode,
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  /// מהפרק הראשון עד האחרון. מדלגת על פרקים שעוד אין להם תאריך.
  String _dateRange(List<Episode> episodes) {
    final dates = episodes
        .map((e) => e.airDate)
        .where((d) => d.isNotEmpty)
        .toList();
    if (dates.isEmpty) return '';
    return '${formatDate(dates.first)} - ${formatDate(dates.last)}';
  }
}
