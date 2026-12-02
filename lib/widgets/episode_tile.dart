import 'package:flutter/material.dart';
import '../models/episode.dart';
import '../theme/app_theme.dart';
import '../utils/date_format.dart';
import '../models/movie.dart';
import '../models/part_mark.dart';
import 'part_buttons.dart';
import 'season_tile.dart';

class EpisodeTile extends StatelessWidget {
  final Movie series;
  final int seasonNumber;
  final Episode episode;
  static const width = SeasonTile.width; // same size as a season, 2 per row on a phone

  const EpisodeTile({
    super.key,
    required this.series,
    required this.seasonNumber,
    required this.episode,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // (A)
      width: width,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '${episode.number}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  episode.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ), // (B)
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            formatDate(episode.airDate),
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppSizes.textSmall,
            ),
          ),
          PartButtons(
            series: series,
            part: episodePart(seasonNumber, episode.number),
            watchParts: [episodePart(seasonNumber, episode.number)],
          ),
        ],
      ),
    );
  }
}
