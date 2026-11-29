import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';
import 'screens/movie_list_screen.dart';
import 'providers/movie_lists_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'widgets/language_button.dart';
import 'providers/language_provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'providers/part_marks_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/login_screen.dart';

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
    final screens = [
      const HomeScreen(), // 0
      MovieListScreen(
        provider: favoritesProvider,
        partsProvider: favoritePartsProvider,
        emptyMessage: 'No favorites yet.',
      ),
      MovieListScreen(
        provider: watchlistProvider,
        partsProvider: watchlistPartsProvider,
        emptyMessage: 'Nothing to watch yet.',
      ),
      MovieListScreen(
        provider: watchedProvider,
        partsProvider: watchedPartsProvider,
        emptyMessage: 'Nothing watched yet.',
      ),
    ];
    return MaterialApp(
      debugShowCheckedModeBanner: false, // בלי הסרט האדום DEBUG
      theme: appTheme,
      locale: language == 'he-IL' ? const Locale('he') : const Locale('en'),
      supportedLocales: const [Locale('he'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: AuthGate(
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Movie App'),
            actions: [
              const LanguageButton(),
              IconButton(
                icon: const Icon(Icons.logout),
                tooltip: 'Sign out',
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
            },
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
              BottomNavigationBarItem(
                icon: Icon(Icons.favorite),
                label: 'Favorites',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.bookmark),
                label: 'Watchlist',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.check_circle),
                label: 'Watched',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
