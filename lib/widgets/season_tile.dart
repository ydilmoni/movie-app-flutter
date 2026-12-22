// ─── ריבוע של עונה אחת ───────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../models/media_details.dart';
import '../theme/app_theme.dart';
import '../utils/date_format.dart';
import '../models/movie.dart';
import '../models/part_mark.dart';
import 'part_buttons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/part_marks_provider.dart';
import '../l10n/app_localizations.dart';
import 'scrolling_text.dart';

/// שם, מספר פרקים, תאריך וכפתורי סימון. לחיצה פותחת את הפרקים מתחת.
class SeasonTile extends ConsumerWidget {
  final Movie series;
  final Season season;
  final VoidCallback onTap;
  final bool isSelected;
  static const width =
      3 * AppSizes.minTap + 2 * AppSpacing.sm; // שלושה כפתורים והרווח שמסביב

  const SeasonTile({
    super.key,
    required this.series,
    required this.season,
    required this.onTap,
    required this.isSelected,
  });
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // אחרי שמתחילים לצפות מוצג גם כמה נצפו, למשל 4 מתוך 22.
    final prefix = 's${season.number}e';
    final watchedCount = ref
        .watch(watchedPartsProvider)
        .where((m) => m.series.isSame(series) && m.part.startsWith(prefix))
        .length;
    final episodesText = watchedCount == 0
        ? '${season.episodeCount} ${AppLocalizations.of(context)!.episodesShort}'
        : '$watchedCount/${season.episodeCount} ${AppLocalizations.of(context)!.episodesShort}';
    return Material(
      color: AppColors.surfaceHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: isSelected
            ? const BorderSide(color: AppColors.accent, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: onTap,
        child: SizedBox(
          width: width,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: ScrollingText(
                        season.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: Text(
                        episodesText,
                        textDirection: TextDirection.ltr,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: AppSizes.textSmall,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  formatDate(season.airDate),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppSizes.textSmall,
                  ),
                ),
                PartButtons(
                  series: series,
                  part: seasonPart(season.number),
                  watchParts: [
                    for (var e = 1; e <= season.episodeCount; e++)
                      episodePart(season.number, e),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
