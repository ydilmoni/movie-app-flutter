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

Future<void> main() async {
  // main שמותר לו לחכות
  WidgetsFlutterBinding.ensureInitialized(); // "Flutter, תתעורר", חובה לפני חבילה שנוגעת במכשיר
  await Supabase.initialize(
    url: const String.fromEnvironment('SUPABASE_URL'),
    publishableKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
  );
  runApp(const ProviderScope(child: MainApp()));
}

class MainApp extends ConsumerStatefulWidget {
  const MainApp({super.key});

  @override
  ConsumerState<MainApp> createState() => _MainAppState();
}

class _MainAppState extends ConsumerState<MainApp> {
  int currentTab = 0; // 0 = Home, 1 = Favorites

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(languageProvider);
    final locale = language == 'he-IL'
        ? const Locale('he')
        : const Locale('en');
    final l10n = lookupAppLocalizations(locale);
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
      debugShowCheckedModeBanner: false, // בלי הסרט האדום DEBUG
      theme: appTheme,
      locale: language == 'he-IL' ? const Locale('he') : const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: AuthGate(
        child: Scaffold(
          appBar: AppBar(
            title: Text(l10n.appTitle),
            actions: [
              const LanguageButton(),
              IconButton(
                icon: const Icon(Icons.logout),
                tooltip: l10n.signOut,
                onPressed: () => Supabase.instance.client.auth.signOut(),
              ),
            ],
          ),
          body: IndexedStack(index: currentTab, children: screens),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: currentTab,
            type: BottomNavigationBarType.fixed,
            onTap: (index) {
              setState(() {
                currentTab = index;
              });
              if (index == 1) {
                // The search screen is hidden until this frame is drawn, and a
                // hidden field cannot take focus, so wait one frame.
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => searchFocus.requestFocus(),
                );
              } else {
                searchFocus.unfocus();
              }
            },
            items: [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: l10n.home),
              BottomNavigationBarItem(icon: Icon(Icons.search), label: l10n.search),
              BottomNavigationBarItem(
                icon: Icon(Icons.favorite),
                label: l10n.favorites,
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.bookmark),
                label: l10n.watchlist,
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.check_circle),
                label: l10n.watched,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
