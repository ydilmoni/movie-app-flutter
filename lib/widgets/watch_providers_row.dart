// ─── איפה אפשר לצפות ─────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/movie.dart';
import '../providers/details_provider.dart';
import '../theme/app_theme.dart';

/// סמלי השירותים בישראל. אם אין מידע, השורה לא מופיעה.
class WatchProvidersRow extends ConsumerWidget {
  final Movie movie;
  const WatchProvidersRow({super.key, required this.movie});

  @override
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providers = ref.watch(watchProvidersProvider(movie)).value ?? [];
    if (providers.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            for (final p in providers)
              Tooltip(
                message: p.name,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  child: Image.network(
                    p.logoUrl,
                    width: AppSizes.minTap,
                    height: AppSizes.minTap,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        // המאגר מחייב לציין את מקור המידע הזה.
        const Text(
          'credit: JustWatch',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppSizes.textSmall,
          ),
        ),
      ],
    );
  }
}
