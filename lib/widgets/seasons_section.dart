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
  bool showAll = false;
  bool showUnmarked = false;
  int? selectedNumber; // (B)

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final seasons = _filteredSeasons();
    final canFilter = _marks() != null;
    return LayoutBuilder(
      builder: (context, constraints) {
        final perRow = ((constraints.maxWidth + gap) / (SeasonTile.width + gap))
            .floor();
        final limit = (perRow < 1 ? 1 : perRow) * 2;
        final hasMore = seasons.length > limit;
        final visible = showAll || !hasMore
            ? seasons
            : seasons.take(limit).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (canFilter)
              TextButton.icon(
                onPressed: () => setState(() => showUnmarked = !showUnmarked),
                icon: Icon(
                  showUnmarked ? Icons.filter_alt : Icons.filter_alt_off,
                ),
                label: Text(showUnmarked ? l10n.onlyMarked : l10n.showAll),
              ),
            Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final season in visible)
                  SeasonTile(
                    series: widget.series,
                    season: season,
                    isSelected: season.number == selectedNumber, // (C)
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
              // (D)
              const SizedBox(height: AppSpacing.lg),
              _buildEpisodes(selectedNumber!),
            ],
          ],
        );
      },
    );
  }

  List<PartMark>? _marks() {
    final filter = widget.filterBy;
    if (filter == null) return null;
    final marks = ref
        .watch(filter)
        .where((m) => m.series.isSame(widget.series))
        .toList();
    return marks.isEmpty ? null : marks;
  }

  List<Season> _filteredSeasons() {
    final marks = showUnmarked ? null : _marks();
    if (marks == null) return widget.seasons;
    return widget.seasons.where((s) {
      return marks.any(
        (m) =>
            m.part == seasonPart(s.number) ||
            m.part.startsWith('s${s.number}e'),
      );
    }).toList();
  }

  bool _isShown(int seasonNumber, int episodeNumber) {
    final marks = showUnmarked ? null : _marks();
    if (marks == null) return true;
    return marks.any(
      (m) =>
          m.part == seasonPart(seasonNumber) ||
          m.part == episodePart(seasonNumber, episodeNumber),
    );
  }

  Widget _buildEpisodes(int seasonNumber) {
    // (E)
    final episodesAsync = ref.watch(
      seasonProvider((tvId: widget.series.id, season: seasonNumber)),
    );

    return episodesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Text(AppLocalizations.of(context)!.loadError),
      data: (episodes) {
        // (D)
        final range = _dateRange(episodes);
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

  String _dateRange(List<Episode> episodes) {
    final dates = episodes
        .map((e) => e.airDate) // (A)
        .where((d) => d.isNotEmpty) // (B)
        .toList();
    if (dates.isEmpty) return '';
    return '${formatDate(dates.first)} - ${formatDate(dates.last)}'; // (C)
  }
}
