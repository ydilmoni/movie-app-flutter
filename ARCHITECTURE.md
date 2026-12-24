# Architecture — Movie App

> Status: v0.4 · 2026-11-30 · Flutter (web + Android) · Riverpod 3 · Data: TMDB API · Lists: Supabase (Postgres + Auth)

## 1. What the app does

| Screen | What the user does |
|---|---|
| **Login** | Signs in or creates an account with email + password. Shown whenever there is no session. Logout is in the top bar. |
| **Home** | Browses popular movies or series, or one genre. Taps a heart to add/remove a favorite. |
| **Search** | Types in the search field and presses Enter. Results scroll endlessly. Has its own `Movies \| Series` buttons (shared with Home). |
| **Favorites / Watchlist / Watched** | Sees the movies marked in that list. Can unmark them. A movie can be in any combination of the three lists. |

Navigation: a bottom bar with five tabs (Home, Search, Favorites, Watchlist, Watched). `IndexedStack` keeps the screens alive, so switching tabs does not lose the search.

## 2. Layers

```
┌──────────── UI ─────────────┐
│ screens/   one file per screen (ConsumerWidget)
│ widgets/   MovieGrid, MovieCard
└──────────────┬──────────────┘
               │ ref.watch (read + rebuild) · ref.read (actions)
┌──────────── State ──────────┐
│ providers/   Riverpod providers
└──────────────┬──────────────┘
               │ calls (injected through movieApiProvider / marksRepositoryProvider)
┌──────────── Service ────────────────────────────────┐
│ services/movie_api.dart          MovieApi: HTTP + JSON → Movie
│ services/marks_repository.dart   MarksRepository: rows in the marks table
└──────────────┬──────────────────────────┬───────────┘
               ▼                          ▼
          TMDB REST API          Supabase (Postgres + Auth)
```

**Rules**
- UI never imports `http` and never sees JSON. It only gets `Movie` objects.
- `Movie` is plain data (`final` fields + `fromJson` + `posterUrl` getter). No HTTP.
- No prop drilling: widgets read shared state from providers, not through constructors. `MovieCard` gets only `movie`.
- Providers never create `MovieApi` or `MarksRepository` themselves. They get them from `movieApiProvider` and `marksRepositoryProvider`, so tests can replace them.
- State is immutable: a provider's `state` is replaced with a new list, never changed in place.

## 3. Providers

| Provider | Type | Holds | Who reads it |
|---|---|---|---|
| `movieApiProvider` | `Provider<MovieApi>` | The API client | `moviesPageProvider` |
| `searchQueryProvider` | `NotifierProvider<…, String>` | The search text (`setQuery`, trimmed) | `searchPageProvider`; Search writes it |
| `languageProvider` | `NotifierProvider<…, String>` | TMDB language, `he-IL` or `en-US` (`setLanguage`) | `moviesPageProvider`, `ProfilePanel` |
| `mediaTypeProvider` | `NotifierProvider<…, String>` | `movie` or `tv` (`toggleMediaType`). The value goes straight into the TMDB path (`/movie/popular`, `/tv/popular`). Set by the `Movies \| Series` buttons (`setMediaType`) | `moviesPageProvider`, Home |
| `moviesPageProvider` | `FutureProvider.family<MoviesPage, int>` | One page (20 items + `total_results`) of the new releases, the chosen genre (both `/discover`) or popular, in the chosen language and media type. The key is the page number, so each page is fetched once | `HomeScreen` → `PagedGrid` |
| `searchPageProvider` | `FutureProvider.family<MoviesPage, int>` | One page of search results, same paging | `SearchScreen` → `PagedGrid` |
| `selectedGenreProvider` | `NotifierProvider<…, int?>` | The chosen genre id, `null` = All (`select`). Resets when the media type changes, because movie and TV genre ids differ | `moviesPageProvider`, `GenreBar` |
| `homeFeedProvider` | `NotifierProvider<…, HomeFeed>` | `popular`, `newest` or `forYou` (`select`) | `moviesPageProvider`, `FeedToggle`, Home |
| `similarProvider` | `FutureProvider.family<List<Movie>, ({id, mediaType})>` | Titles similar to one favorite (`/{type}/{id}/recommendations`), kept in memory | `forYouProvider` |
| `forYouProvider` | `FutureProvider<List<Movie>>` | Merges the similar titles of the 20 latest favorites, ranks repeated titles first, drops titles already in a list | `ForYouGrid` |
| `genresProvider` | `FutureProvider<List<Genre>>` | The genre list for the media type and language (`/genre/{type}/list`) | `GenreBar` |
| `favoritesProvider`, `watchlistProvider`, `watchedProvider` | `NotifierProvider<MovieListNotifier, List<Movie>>` | Three independent lists of the same class, each with its own list name (`toggle`). `build` watches `userIdProvider` and loads the user's rows with `part = ''`. `toggle` updates the screen first, then saves; on a save error it reloads from the server | `MovieCard`, `MovieListScreen` |
| `detailsProvider` | `FutureProvider.autoDispose.family<MediaDetails, Movie>` | Overview, genres, collection id, seasons, last air date and in-production flag of one movie / TV show (`/{mediaType}/{id}`) | `DetailsScreen` |
| `collectionProvider` | `FutureProvider.autoDispose.family<List<Movie>, int>` | The movies of one collection, sorted by release date (`/collection/{id}`) | `CollectionRow` |
| `seasonProvider` | `FutureProvider.autoDispose.family<List<Episode>, ({int tvId, int season})>` | The episodes of one season. The key is a record, so each show + season pair gets its own cached result (`/tv/{id}/season/{n}`) | `SeasonsSection` |
| `favoritePartsProvider`, `watchlistPartsProvider`, `watchedPartsProvider` | `NotifierProvider<PartMarksNotifier, List<PartMark>>` | Marks on parts of a series (rows with `part` = `s13` / `s17e4`). Watched is stored per episode only; a season's or a whole series' watched state is computed from its episodes (`4/22`), so they never disagree. `setAll` marks or unmarks many parts in one request | `PartButtons`, `SeasonTile`, `ListButtons`, `MovieCard` |
| `marksRepositoryProvider` | `Provider<MarksRepository>` | The Supabase client wrapper (`fetch`, `add`, `remove`) | both list notifiers |
| `userIdProvider` | `StreamProvider<String?>` | The signed-in user id, from `onAuthStateChange`. A new user → the lists reload; logout → they empty | both list notifiers |

`MainApp` keeps only `currentTab` in `setState`. `SeasonsSection` keeps `showAll` and `selectedNumber`, and `ExpandableText` keeps `isExpanded`. All of these are local UI state, so they do not need a provider.

## 4. Folder structure

```
lib/
├── main.dart                     Supabase.initialize, ProviderScope, MaterialApp, AuthGate, theme, bottom navigation, logout
├── models/
│   ├── movie.dart
│   ├── media_details.dart        MediaDetails (overview, genres, collectionId, seasons, lastAirDate, inProduction) + Season
│   ├── episode.dart              Episode (number, name, airDate)
│   └── part_mark.dart            PartMark (series + part 's13' / 's17e4'), seasonPart, episodePart
├── services/
│   ├── movie_api.dart            class MovieApi: getPopularMovies(language, mediaType), searchMovies(query, language, mediaType), getDetails, getCollection, getSeason
│   └── marks_repository.dart     class MarksRepository (fetch, add, remove) + marksRepositoryProvider + userIdProvider
├── providers/
│   ├── movie_lists_provider.dart MovieListNotifier + favorites, watchlist and watched providers
│   ├── part_marks_provider.dart  PartMarksNotifier (toggle, setAll) + favorite/watchlist/watched parts of a series
│   ├── language_provider.dart    languages (the list to choose from), LanguageNotifier + languageProvider
│   ├── media_type_provider.dart  MediaTypeNotifier + mediaTypeProvider (movie / tv)
│   ├── details_provider.dart     detailsProvider, collectionProvider, seasonProvider
│   ├── search_provider.dart      searchQueryProvider, movieApiProvider, moviesPageProvider, searchPageProvider, selectedGenreProvider, homeFeedProvider, genresProvider
│   ├── profile_provider.dart     profileProvider: name, email and photo of the signed-in user
│   ├── notice_provider.dart      NoticeNotifier: the last save result (saved, removed, offline, failed)
│   └── for_you_provider.dart     similarProvider, forYouProvider, rankRecommendations
├── screens/
│   ├── login_screen.dart         AuthGate (StreamBuilder on auth state) + LoginScreen (email, password, sign in / create account, Google via signInWithOAuth; Android returns through the io.supabase.movieapp://login-callback intent-filter)
│   ├── home_screen.dart          Movies | Series and Popular | New | For you buttons + GenreBar + PagedGrid (shared grid and MediaTypeToggle)
│   ├── search_screen.dart        search field + MediaTypeToggle + PagedGrid(searchPageProvider)
│   ├── movie_list_screen.dart    any list provider as a MovieGrid, or an empty message
│   └── details_screen.dart       LayoutBuilder: phone (title, poster + year/genres/buttons, overview below) or wide > 700 (poster beside title row + overview); then collection or seasons
├── widgets/
│   ├── movie_grid.dart           GridView.extent shared by both screens
│   ├── movie_card.dart           poster, heart, title, year
│   ├── movie_peek.dart           long-press pop-up: poster, title, overview, list buttons; tap opens details
│   ├── scrolling_text.dart       one line that slides to show the rest when it does not fit (season and episode names)
│   ├── profile_button.dart       ProfileButton (avatar in the top bar), ProfileAvatar, ProfilePanel (name, email, language, sign out)
│   ├── collection_row.dart       horizontal row of MovieCards for a collection
│   ├── list_buttons.dart         favorite / watched / watchlist toggles on the details screen
│   ├── expandable_text.dart      overview limited to 4 lines + More / Less (measured with TextPainter)
│   ├── seasons_section.dart      season tiles in a Wrap (2 rows + See more), tap a season to show its episodes below with the date range; Only marked button + a FilterChip per list (starts with the list you came from)
│   ├── season_tile.dart          one season: name, watched/episode count, start date, part buttons
│   ├── mark_icon.dart            heart, ticket or bookmark from assets/icons (on, off, removed)
│   ├── notice_capsule.dart       2-second message above the bottom navigation, on top of every screen and dialog
│   ├── part_buttons.dart         favorite / watchlist / watched on a season or episode tile
│   └── episode_tile.dart         one episode: number, name, air date
├── utils/
│   └── date_format.dart          formatDate: 2015-12-24 -> 24.12.2015
└── theme/
    └── app_theme.dart            AppColors + ThemeData (see DESIGN_SYSTEM.md)
test/
├── movie_model_test.dart         Movie.fromJson (TV fields)
├── movie_lists_provider_test.dart list toggles (needs a fake MarksRepository since the move to Supabase)
├── offline_marks_test.dart       a failed save is undone, and each result shows its own notice
└── movies_provider_test.dart     FakeMovieApi + moviesPageProvider test
```

## 5. Data flow

**Load / search**
```
Home opens        → PagedGrid(moviesPageProvider) → api.getPopularMovies()
Enter in search   → ref.read(searchQueryProvider.notifier).setQuery(text)
                  → searchQueryProvider changes → searchPageProvider runs again
                  → api.searchMovies(text, language)   (empty text → empty screen)
Movies | Series  → ref.read(mediaTypeProvider.notifier).setMediaType('tv')
                  → moviesPageProvider runs again: /tv/popular or /search/tv
Language menu     → ref.read(languageProvider.notifier).setLanguage('en-US')
                  → moviesPageProvider runs again with the new language
Genre chip        → ref.read(selectedGenreProvider.notifier).select(35)
                  → pages run again: /discover/{type}?with_genres=35
```

**Endless scrolling**
```
GridView.builder  → builds only the cells on screen; itemCount = total_results of page 1 (max 10,000, TMDB's 500-page limit)
cell #47          → PagedMovieCard: page = 47 ~/ 20 + 1 = 3, place = 47 % 20 = 7
                  → ref.watch(moviesPageProvider(3)) → spinner until it arrives
cell 15 of a page → also watches the next page, so it loads before you reach it
page failed       → ⟳ button → ref.invalidate(moviesPageProvider(page))
grid key          → query + language + media type + genre + popular/new: any change starts a new grid at the top
```

**Favorites**
```
tap heart  → ref.read(favoritesProvider.notifier).toggle(movie)
           → state = new list (added or removed)   ← screen updates at once
           → every widget that watches favoritesProvider rebuilds:
             MovieCard (filled heart + green border), MovieListScreen
           → repo.add / repo.remove → Supabase marks table
           → on error: reload the list from the server (undoes the change)
Watchlist and Watched work the same way, through the buttons on the poster.
Watched on a whole series = setAll on every episode (allEpisodes).
```

**The marks table** (one row per mark)
```
user_id    default auth.uid(), RLS: a user sees and changes only own rows
list       favorites | watchlist | watched
media_type movie | tv
media_id   TMDB id
part       '' = whole movie/series, 's13' = season, 's17e4' = episode
movie      jsonb copy of the Movie (poster, title) for the list screens
unique (user_id, list, media_type, media_id, part)
```
List items are compared with `Movie.isSame` (`id` + `mediaType`), not by object, because every API call creates new `Movie` objects, and a movie and a TV show can share the same TMDB `id`.

## 6. Testing (dependency injection)

`test/movies_provider_test.dart` builds a `ProviderContainer` with
`movieApiProvider.overrideWithValue(FakeMovieApi())`.
`FakeMovieApi implements MovieApi` and returns fixed movies, so the test runs the real `moviesPageProvider` code with no network and known data.

```
flutter test
```

## 7. Decisions

| Topic | Decision | Why |
|---|---|---|
| API | TMDB, package `http` | Simple, well documented, enough for GET requests |
| API key | Not in code. `--dart-define-from-file=env.json` (gitignored) | Public repo |
| State | Riverpod 3 (started with `setState`, moved in step 7) | Removes prop drilling, and allows overriding providers in tests |
| Async UI | `FutureProvider` + `AsyncValue.when` | Loading, error and data in one place, refetches when the search changes |
| Service | A class, injected through `movieApiProvider` | Can be replaced by a fake in tests |
| Lists | One `MovieListNotifier` class, three providers, three separate lists (not one status field) | A movie can be favorite, watched and on the watchlist in any combination |
| Navigation | `BottomNavigationBar` (fixed, 4 tabs) + `IndexedStack`, no router | Few screens. GoRouter only if deep links are needed |
| List storage | Supabase: one `marks` table for all lists and parts, RLS per user (was `shared_preferences` until 2026-11-29) | Same lists on the phone and in the browser. RLS keeps each user's rows private with no server code |
| Login | Email + password (Supabase Auth, email confirmation off) | Simplest to start. Google sign-in later |
| Saving | Optimistic: change the screen, then save; reload on error | The tap feels instant; a failed save does not leave a wrong screen |
| Keys | `SUPABASE_URL` + publishable key in `env.json`. Never the secret key | The publishable key is safe in the app only because RLS is on |

## 8. Errors

- `MovieApi` throws `Exception` when `statusCode != 200`.
- `moviesPageProvider` turns it into an error state, and `PagedMovieCard` shows a ⟳ button that refetches that page.
- No internet → same path (the request throws).

## 9. Run

```
flutter run -d chrome --dart-define-from-file=env.json
```
`env.json`: `{"TMDB_KEY": "...", "SUPABASE_URL": "...", "SUPABASE_ANON_KEY": "<publishable key>"}`

Android APK: `flutter build apk --release --dart-define-from-file=env.json`

## 10. Not now

Filtering the lists by movie/TV. Titles in the lists keep the language they were saved in.
