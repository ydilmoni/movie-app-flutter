// ─── שורת הסרטים של אותו אוסף ────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/details_provider.dart';
import 'movie_card.dart';

/// נגללת לצדדים. בזמן טעינה או בשגיאה לא מוצג כלום, כי זו רק תוספת למסך.
class CollectionRow extends ConsumerWidget {
  final int collectionId;

  const CollectionRow({super.key, required this.collectionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final partsAsync = ref.watch(collectionProvider(collectionId));

    return partsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (error, stack) => const SizedBox.shrink(),
      data: (movies) => SizedBox(
        height: 260,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: movies.length,
          separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.sm),
          itemBuilder: (context, index) => SizedBox(
            width: 140,
            child: MovieCard(movie: movies[index]),
          ),
        ),
      ),
    );
  }
}