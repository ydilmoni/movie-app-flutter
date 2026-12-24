// ─── נקודת הכניסה לאפליקציה ──────────────────────────────────────────────────
// כאן האפליקציה עולה: מתחברת לשרת, בונה את המסגרת עם הלשוניות
// ומעבירה למסך הכניסה את מי שעוד לא מחובר.

import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'theme/app_theme.dart';
import 'screens/movie_list_screen.dart';
import 'providers/movie_lists_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'widgets/language_button.dart';
import 'providers/language_provider.dart';
import 'providers/part_marks_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/login_screen.dart';
import 'l10n/app_localizations.dart';
import 'widgets/notice_capsule.dart';
import 'widgets/mark_icon.dart';
Future<void> main() async {
  // הפונקציה הראשונה שרצה. היא מחכה לחיבור לשרת לפני שמציגים משהו.
  // חובה לפני כל חבילה שנוגעת במכשיר עצמו.
  WidgetsFlutterBinding.ensureInitialized();
  // הכתובת והמפתח מגיעים מקובץ סודות מקומי שלא עולה לגיט.
  await Supabase.initialize(
    url: const String.fromEnvironment('SUPABASE_URL'),
    publishableKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
  );
  // העטיפה הזו מחזיקה את כל הספקים. בלעדיה אף מסך לא יכול לקרוא מהם.
  runApp(const ProviderScope(child: MainApp()));
}

/// המסגרת של האפליקציה: פס עליון, לשוניות למטה, והמסך שביניהם.
class MainApp extends ConsumerStatefulWidget {
  const MainApp({super.key});

  @override
  ConsumerState<MainApp> createState() => _MainAppState();
}

class _MainAppState extends ConsumerState<MainApp> {
  // איזו לשונית פתוחה. הספירה מתחילה מאפס, לפי הסדר ברשימת המסכים.
  int currentTab = 0;

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(languageProvider);
    final locale = language == 'he-IL'
        ? const Locale('he')
        : const Locale('en');
    // המסגרת עצמה עוד לא נמצאת בתוך אפליקציה עם שפה, ולכן טוענים את התרגום ישירות.
    final l10n = lookupAppLocalizations(locale);
    // הסדר כאן חייב להתאים לסדר הכפתורים בתחתית.
    // שלוש הרשימות משתמשות באותו מסך, וכל אחת מקבלת ספק והודעה משלה.
    final screens = [
      const HomeScreen(), // 0
      const SearchScreen(), // 1
      MovieListScreen(
        provider: favoritesProvider,
        partsProvider: favoritePartsProvider,
        emptyMessage: l10n.noFavorites,
      ),
      MovieListScreen(
        provider: watchlistProvider,
        partsProvider: watchlistPartsProvider,
        emptyMessage: l10n.nothingToWatch,
      ),
      MovieListScreen(
        provider: watchedProvider,
        partsProvider: watchedPartsProvider,
        emptyMessage: l10n.nothingWatched,
      ),
    ];
    return MaterialApp(
      // הקפסולה יושבת בשכבה מעל כל המסכים, גם מעל חלונות שנפתחים.
      builder: (context, child) =>
          Stack(children: [child!, const NoticeCapsule()]),
      debugShowCheckedModeBanner: false, // בלי הסרט האדום DEBUG
      theme: appTheme,
      // השפה קובעת גם את הכיוון: בעברית כל המסכים מתהפכים לימין לבד.
      locale: language == 'he-IL' ? const Locale('he') : const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      // מציג את האפליקציה רק למי שמחובר, ולאחרים את מסך הכניסה.
      home: AuthGate(
        child: Scaffold(
          appBar: AppBar(
            title: Text(l10n.appTitle),
            actions: [
              const LanguageButton(),
              IconButton(
                icon: const Icon(Icons.logout),
                tooltip: l10n.signOut,
                // אחרי היציאה השומר שמעל מזהה שאין משתמש, ועובר לבד למסך הכניסה.
                onPressed: () => Supabase.instance.client.auth.signOut(),
              ),
            ],
          ),
          // כל המסכים נשארים חיים ורק אחד מוצג, ולכן מקום הגלילה נשמר במעבר בין לשוניות.
          body: IndexedStack(index: currentTab, children: screens),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: currentTab,
            type: BottomNavigationBarType.fixed,
            onTap: (index) {
              setState(() {
                currentTab = index;
              });
              if (index == 1) {
                // מסך החיפוש עוד מוסתר ברגע הלחיצה, ושדה מוסתר לא יכול לקבל סמן.
                // לכן מחכים עד שהמסך יצויר, ורק אז פותחים את המקלדת.
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => searchFocus.requestFocus(),
                );
              } else {
                // עברנו ללשונית אחרת, אז סוגרים את המקלדת.
                searchFocus.unfocus();
              }
            },
            items: [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: l10n.home),
              BottomNavigationBarItem(
                icon: Icon(Icons.search),
                label: l10n.search,
              ),
              BottomNavigationBarItem(
                icon: MarkIcon(MarkKind.favorite, isOn: false),
                activeIcon: MarkIcon(MarkKind.favorite, isOn: true),
                label: l10n.favorites,
              ),
              BottomNavigationBarItem(
                icon: MarkIcon(MarkKind.watchlist, isOn: false),
                activeIcon: MarkIcon(MarkKind.watchlist, isOn: true),
                label: l10n.watchlist,
              ),
              BottomNavigationBarItem(
                icon: MarkIcon(MarkKind.watched, isOn: false),
                activeIcon: MarkIcon(MarkKind.watched, isOn: true),
                label: l10n.watched,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
