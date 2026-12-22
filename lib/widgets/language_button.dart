// ─── תפריט בחירת השפה ────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/language_provider.dart';

/// נמצא בפס העליון. שמות השפות לא מתורגמים, כדי שכל אחד ימצא את שלו.
class LanguageButton extends ConsumerWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);

    return PopupMenuButton<String>(
      
      tooltip: AppLocalizations.of(context)!.language,
      initialValue: language,
      onSelected: (value) => ref.read(languageProvider.notifier).setLanguage(value),
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'he-IL', child: Text('עברית')),
        PopupMenuItem(value: 'en-US', child: Text('English')),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language),
            const SizedBox(width: AppSpacing.sm),
            Text(language == 'he-IL' ? 'HE' : 'EN'),
          ],
        ),
      ),
    );
  }
}