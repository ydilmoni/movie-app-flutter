// ─── מסך החיפוש ──────────────────────────────────────────────────────────────
// משתמש באותו גריד ובאותו מתג של המסך הראשי.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/app_localizations.dart';
import '../providers/language_provider.dart';
import '../providers/media_type_provider.dart';
import '../providers/search_provider.dart';
import 'home_screen.dart';

// שולט בסמן של שדה החיפוש. נמצא מחוץ למחלקה, כי המסגרת של האפליקציה פותחת
// דרכו את המקלדת. חי כל עוד האפליקציה פתוחה, ולכן לא משחררים אותו.
final searchFocus = FocusNode();

/// מחפש רק כשמאשרים את החיפוש במקלדת, ולא על כל אות.
class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final language = ref.watch(languageProvider);
    final mediaType = ref.watch(mediaTypeProvider);
    final query = ref.watch(searchQueryProvider);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                focusNode: searchFocus,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: mediaType == 'tv'
                      ? l10n.searchSeries
                      : l10n.searchMovies,
                ),
                textInputAction: TextInputAction.search,
                onSubmitted: (text) =>
                    ref.read(searchQueryProvider.notifier).setQuery(text),
              ),
            ),
            const MediaTypeToggle(),
          ],
        ),
        Expanded(
          child: query.isEmpty
              ? const SizedBox.shrink()
              : PagedGrid(
                  key: ValueKey('$query $language $mediaType'),
                  pageProvider: searchPageProvider,
                ),
        ),
      ],
    );
  }
}
