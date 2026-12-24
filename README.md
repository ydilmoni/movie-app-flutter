# Movie App (Flutter)

Browse popular movies and TV series, search the TMDB catalog, and track what you love, want to watch and already watched, down to single episodes. Lists sync to the cloud (Supabase), so the phone and the browser show the same data.
Built with Flutter and Riverpod, with the API layer injected through a provider so it can be replaced by a fake in tests.

| Home | Search | Favorites |
|---|---|---|
| ![Home](docs/screenshots/home.png) | ![Search](docs/screenshots/search.png) | ![Favorites](docs/screenshots/favorites.png) |

The grid adapts to the screen width (landscape):

![Search in landscape](docs/screenshots/search-landscape.png)

## Features

- Popular movies from [TMDB](https://www.themoviedb.org/)
- Endless scrolling: the next 20 load in the background before you reach the end
- For you: recommendations based on your favorites. Titles suggested by several favorites come first, and anything already in your lists is left out
- Popular | New: switch Home to the newest releases first. Movies are the ones released in Israeli cinemas; series are scripted shows with at least 5 ratings
- Genres: a row of chips on Home, separate lists for movies and series
- Search: its own tab, press Enter, results scroll endlessly
- Email + password or Google sign-in (Supabase Auth). On the web run with `--web-port 5000`, the only origin Google accepts
- Three independent lists: Favorites, Watchlist, Watched. Mark a movie from its card, see each list in its own tab. Saved in a Supabase Postgres table with row-level security, so each user sees only their own marks, on any device
- A short message after every mark. If the save fails, the mark is undone and the message says why
- Series tracking: mark single episodes or a whole season. A season shows `4/22` watched, and its ✓ is computed from the episodes. Opening a series from a list shows only the marked seasons and episodes (with a Show all toggle). An Only marked button works from everywhere, with a chip per list to turn it on or off
- Movies and TV series: `Movies | Series` buttons next to the search field. A movie and a series with the same TMDB id are kept apart in the lists
- Details screen: tap a poster to see genres and overview. A movie that is part of a collection shows the other parts in release order. A TV show shows its years (`1989–Today`), season tiles, and the episodes of the chosen season. Phone and wide layouts. Long season and episode names slide to show the rest
- Quick look: long-press a poster for a pop-up with the full title, poster, overview and the three list buttons. Tap the pop-up to open the details screen
- Hebrew / English: a dropdown in the profile panel switches the TMDB language, and the whole app switches to right-to-left in Hebrew
- Loading and error states
- Dark theme with a single accent color ([DESIGN_SYSTEM.md](DESIGN_SYSTEM.md))

## Tech

Flutter · Dart · [Riverpod 3](https://riverpod.dev/) · `http` · [Supabase](https://supabase.com/) (Postgres, Auth, RLS) · TMDB REST API · Web + Android

## How it is built

```
UI        screens/ + widgets/      ConsumerWidget, reads providers with ref.watch
State     providers/               favorites, search text, language (Notifier), movies (FutureProvider)
Service   services/movie_api.dart          MovieApi: HTTP + JSON -> Movie
          services/marks_repository.dart   MarksRepository: Supabase marks table
```

- **No prop drilling.** The movie card and the list screens read straight from the list providers.
- **One class, three lists.** `MovieListNotifier` takes a list name, and `favoritesProvider`, `watchlistProvider` and `watchedProvider` are three instances of it.
- **Optimistic saving.** A tap updates the screen at once, then saves to Supabase. If the save fails, the list reloads from the server.
- **One table for everything.** Every mark is a row (`list`, `media_type`, `media_id`, `part`). `part` is empty for a whole movie, `s3` for a season, `s3e5` for an episode.
- **Movies follow the search text and language.** `moviesPageProvider` watches `searchQueryProvider` and `languageProvider`, so a new search or language refetches by itself.
- **Dependency injection.** `moviesPageProvider` does not create `MovieApi`. It gets it from `movieApiProvider`. In tests the provider is overridden with `FakeMovieApi`, so tests run without network and with known data.

```dart
final container = ProviderContainer(
  overrides: [movieApiProvider.overrideWithValue(FakeMovieApi())],
);
```

## Run it

1. Get a free API key at [themoviedb.org](https://www.themoviedb.org/settings/api).
2. Create a Supabase project with a `marks` table and RLS policies (schema in [ARCHITECTURE.md](ARCHITECTURE.md#5-data-flow)).
3. Create `env.json` in the project root (it is in `.gitignore`, the keys never go to git):
   ```json
   {
     "TMDB_KEY": "your_key_here",
     "SUPABASE_URL": "https://your-project.supabase.co",
     "SUPABASE_ANON_KEY": "your_publishable_key"
   }
   ```
4. Run:
   ```bash
   flutter pub get
   flutter run -d chrome --dart-define-from-file=env.json
   ```

## Tests

```bash
flutter test
```

- `test/movies_provider_test.dart` checks that `moviesPageProvider` uses the injected API, with a fake that returns fixed movies.
- `test/movie_model_test.dart` checks that `Movie.fromJson` reads TV fields (`name`).

## Project structure

```
lib/
  main.dart                 ProviderScope, theme, bottom navigation
  models/movie.dart         Movie + fromJson
  services/                 MovieApi (TMDB calls), MarksRepository (Supabase)
  providers/                lists, series part marks, search, movies, details, language, media type
  screens/                  login_screen, home_screen, movie_list_screen, details_screen
  widgets/                  movie_card, movie_grid, seasons_section, season/episode tiles, part_buttons, list_buttons, expandable_text
  theme/app_theme.dart      colors and ThemeData
test/                       movie_model_test, movies_provider_test
```
