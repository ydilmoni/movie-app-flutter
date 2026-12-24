# Design System — Movie App

> Status: v0.2 · 2026-11-05 · Dark only · Look: Spotify-style dark + green, a poster grid that adapts to screen width

## 1. Principles

1. **Posters first.** The poster is the content. Text is small and quiet under it.
2. **One accent color.** Green means "yours / active": favorites, selected tab, spinner. Nothing else is green.
3. **Dark and calm.** Near-black background, gray surfaces, no gradients or shadows.

## 2. Colors

Use the token name in code (`AppColors.accent`), never a raw hex.

| Token | Hex | Use |
|---|---|---|
| `background` | `#121212` | App background |
| `surface` | `#181818` | Bottom bar |
| `surfaceHigh` | `#282828` | Search field, poster placeholder, card border |
| `textPrimary` | `#FFFFFF` | Titles |
| `textSecondary` | `#B3B3B3` | Year, hints, empty heart, unselected tab |
| `accent` | `#1DB954` | Filled heart, favorite card border, selected tab, spinner |
| `error` | `#E24B4A` | `colorScheme.error` (not used directly yet) |

## 3. Typography

Rubik (bundled in `assets/fonts`: Regular, Medium 500, Bold 700), set once with `fontFamily` in `appTheme`. It covers Hebrew and English, so Flutter web does not wait for a downloaded fallback font. Material default sizes, no custom text styles yet.
- Movie title: default size, 1 line, ellipsis.
- Year: default size, `textSecondary`.

## 4. Spacing and shape

All in `lib/theme/app_theme.dart`. Widgets never write a raw number for spacing, radius or icon size.

| Token | Value | Use |
|---|---|---|
| `AppSpacing.xxs` | 2 | Card border to poster |
| `AppSpacing.xs` | 4 | Tight gaps (title to date, small button padding) |
| `AppSpacing.sm` | 8 | Grid gap, tile gap, icon to text |
| `AppSpacing.md` | 12 | Grid edges, tile padding |
| `AppSpacing.lg` | 16 | Between sections, page padding |
| `AppSpacing.xl` | 24 | Big separations |
| `AppRadius.card` | 8 | Cards and tiles |
| `AppRadius.poster` | 6 | Poster inside a card (`card - xxs`, so the corners stay parallel) |
| `AppRadius.pill` | 24 | Search field |
| `AppSizes.iconSm / iconMd / iconLg` | 18 / 22 / 32 | Season-episode buttons / poster buttons / heart |
| `AppSizes.textSmall` | 12 | Small labels (`22 ep`) |

## 5. Components

**Movie tile** (`widgets/movie_card.dart`)
```
┌───────────┐  1px border: surfaceHigh, accent when favorite
│  poster   │  fills the height left above the text row
│           │
├───────────┤
│ ♥ Title…  │  heart 32px left of title, top-aligned; title 1 line, ellipsis
│   2026    │  textSecondary
└───────────┘
```
- Poster: `https://image.tmdb.org/t/p/w342{poster_path}`, `BoxFit.cover`, poster radius. It is `Expanded`, not a fixed 2:3 box, so the card never overflows its grid cell at any screen width. No poster → `surfaceHigh` box with a film icon.
- Heart: empty `textSecondary` / filled `accent`. The border turns `accent` too, so a favorite reads at a glance.

**Grid** (`widgets/movie_grid.dart`, shared by Home and Favorites): `GridView.extent`, max tile width 200 (2 columns on a phone, 5+ in landscape or on desktop), gap 8, page padding 12, `childAspectRatio` 0.58.

**Search field:** filled `surfaceHigh`, pill radius, hint "Search movies...", no border. Search runs on Enter.

**Poster buttons:** bookmark (Want to watch) top-left, cinema ticket (Watched) top-right, opposite corners so they are not confused. Icon 22 on a `black54` circle. Each has a tooltip.

**Mark icons:** SVG files in `assets/icons`, shown by `MarkIcon`. Off: `textSecondary` outline. On: filled `accent` with a dark check. Removed (message only): `accent` outline. The colors are inside the files, so a change to `AppColors.accent` needs a change there too.

**Message capsule:** `surfaceHigh` pill, centered, 12 above the bottom navigation (or the keyboard), 2 seconds. Shows the icon of the list that changed; `error` Wi-Fi-off icon when offline, `error` X for any other failure.

**Top bar:** `AppBar` with the title "Movie App" and, at the end, the profile circle: the Google photo, or the first letter on `accent`. It opens a `surfaceHigh` panel below it: photo, name and email, a language dropdown, sign out last.

**Movies | Series:** `SegmentedButton` in the search row, right of the field, text labels, no check icon. The language is in the profile panel, which leaves the search field ~165px on a phone.

**Bottom bar:** `surface` color, four fixed tabs (Home, Favorites, Watchlist, Watched). Selected = `accent`, unselected = `textSecondary`.

**States**
| State | Look |
|---|---|
| Loading | Centered spinner in `accent` |
| Error | Centered text `Error: …` |
| No results | Empty grid |
| Empty list | Centered text: "No favorites yet." / "Nothing to watch yet." / "Nothing watched yet." |

## 6. In Flutter

- Colors in `lib/theme/app_theme.dart`: `AppColors` + one `ThemeData` (`useMaterial3: true`, `ColorScheme.dark(...)`, bottom bar theme, input theme).
- `MaterialApp(theme: appTheme, debugShowCheckedModeBanner: false)`. Widgets read colors from the theme or `AppColors`, never write hex.

## 7. Not now

Light mode, animations, text style tokens, an error icon + "Try again" button, a "No movies found" message, a search icon in the field, a hero banner.
