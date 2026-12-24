// ─── עיגול הפרופיל והחלונית שלו ──────────────────────────────────────────────
// העיגול נמצא בפס העליון. לחיצה פותחת חלונית עם פרטי המשתמש, שפה והתנתקות.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../l10n/app_localizations.dart';
import '../providers/language_provider.dart';
import '../providers/profile_provider.dart';
import '../theme/app_theme.dart';

/// העיגול שבפס העליון. לא מוצג כשאין משתמש מחובר.
class ProfileButton extends ConsumerWidget {
  const ProfileButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    if (profile == null) return const SizedBox.shrink();
    return IconButton(
      tooltip: AppLocalizations.of(context)!.profile,
      icon: ProfileAvatar(profile: profile, radius: 16),
      onPressed: () => showDialog(
        context: context,
        builder: (context) => ProfilePanel(profile: profile),
      ),
    );
  }
}

/// התמונה מגוגל בתוך עיגול. בלי תמונה, או כשהיא לא נטענת, מוצגת האות הראשונה.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.profile, required this.radius});

  final Profile profile;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final photoUrl = profile.photoUrl;
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.accent,
      foregroundImage: photoUrl == null ? null : NetworkImage(photoUrl),
      child: Text(
        profile.name.characters.firstOrNull ?? '?',
        style: TextStyle(color: AppColors.background, fontSize: radius),
      ),
    );
  }
}

/// החלונית. נפתחת מתחת לעיגול, בצד הנכון לפי כיוון השפה.
class ProfilePanel extends ConsumerWidget {
  const ProfilePanel({super.key, required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Dialog(
      alignment: AlignmentDirectional.topEnd,
      insetPadding: const EdgeInsets.fromLTRB(12, kToolbarHeight, 12, 12),
      backgroundColor: AppColors.surfaceHigh,
      child: SizedBox(
        width: 330,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.sm),
            ListTile(
              leading: ProfileAvatar(profile: profile, radius: 24),
              title: Text(profile.name),
              subtitle: Text(profile.email),
            ),
            const Divider(color: Colors.white12),
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(l10n.language),
              trailing: DropdownButton<String>(
                value: ref.watch(languageProvider),
                underline: const SizedBox.shrink(),
                items: [
                  for (final MapEntry(key: code, value: name)
                      in languages.entries)
                    DropdownMenuItem(value: code, child: Text(name)),
                ],
                onChanged: (code) =>
                    ref.read(languageProvider.notifier).setLanguage(code!),
              ),
            ),
            const Divider(color: Colors.white12),
            ListTile(
              leading: const Icon(Icons.logout),
              title: Text(l10n.signOut),
              onTap: () {
                // סוגרים קודם את החלונית, אחרת היא תישאר מעל מסך הכניסה.
                Navigator.pop(context);
                Supabase.instance.client.auth.signOut();
              },
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}