# Pokédex — Flutter Technical Challenge (Mobile + Web)

[![CI](https://github.com/Nicopla880/pokedex_app/actions/workflows/ci.yml/badge.svg)](https://github.com/Nicopla880/pokedex_app/actions/workflows/ci.yml)

Pokédex with a paginated list, detail view, search and offline support on top of [PokéAPI](https://pokeapi.co/).

## Screenshots

| Web (list) | Web (detail) |
|---|---|
| <img src="docs/screenshots/web-list.png" width="480" alt="Web list"> | <img src="docs/screenshots/web-detail.png" width="480" alt="Web detail"> |

| Android (list) | Android (detail) |
|---|---|
| <img src="docs/screenshots/android-list.png" width="240" alt="Android list"> | <img src="docs/screenshots/android-detail.png" width="240" alt="Android detail"> |

## Requirements

Flutter 3.47.0 or newer (Dart 3.13+). Verified on Flutter 3.47.9 (Dart 3.13.7).

## How to run

```bash
flutter pub get
flutter run                  # iOS / Android (device or emulator)
flutter run -d chrome        # Web
flutter test                 # unit and widget tests
dart analyze                 # very_good_analysis
```

The GitHub Actions workflow (`.github/workflows/ci.yml`) runs the same checks on every push and pull request: formatting, `flutter analyze`, `flutter test` and a release web build.

No code generation is used: `build_runner` is not needed. The launcher icons and splash screens are generated from `assets/icon` and `assets/splash` with `dart run flutter_launcher_icons` and `dart run flutter_native_splash:create` (already applied and committed).

## Stack

| Topic | Package |
|---|---|
| State | `flutter_bloc` (Cubit) |
| Networking | `dio` (behind the `ApiClient` interface, implemented by `DioClient`) |
| DI | `get_it` (manual registration) |
| Local cache | `hive_ce` |
| Errors | `fpdart` (`Either<Failure, T>`) |
| Navigation | `go_router` |
| Images | `cached_network_image` |
| Loading placeholders | `shimmer` |
| Lint | `very_good_analysis` |
| App icon / splash | `flutter_launcher_icons`, `flutter_native_splash` (config in `pubspec.yaml`, sources in `assets/`) |
| Tests | `flutter_test`, `bloc_test`, `mocktail` |

## Structure

```
lib/
  core/          # ApiClient + DioClient, errors, constants, base UseCase
  di/            # composition root (get_it registration)
  domain/        # entities, PokemonRepository interface, use cases, search matcher (pure Dart)
  data/          # models (hand-written fromJson/toJson), remote/local datasources, repo impl
  presentation/
    theme/       # AppTheme, colors, spacing, radii
    widgets/     # reusable components + responsive breakpoints
    formatters/  # shared presentation formatting helpers
    router/      # go_router + composition of pages and cubits
    pokedex/     # cubit + page + list widgets
    search/      # search cubit + search bar and results widgets
    detail/      # cubit + page + detail widgets
```

Dependencies: `presentation → domain ← data`. The domain knows nothing about Flutter, Dio or Hive. Only the composition root (`lib/di/`) and the router, which resolves cubits from it, know the concrete implementations.

## Challenge questions

### Architecture and scalability
Clean Architecture in three layers (domain / data / presentation). The domain defines contracts (`PokemonRepository`, use cases) and the data layer implements them, so the API, the local storage or the UI can be swapped without touching the rest. Adding a new feature (search was added this way: a matcher and use case in the domain, an index method in the repository, and its own cubit) means adding entities, a use case and a cubit without modifying existing code. Since the logic lives outside the widgets, the same codebase serves mobile and web. I chose a layer-based structure rather than a feature-based one because there is only one real feature; with more features I would migrate to `features/<name>/{domain,data,presentation}`.

### Trade-offs due to the 1-day timebox
- No codegen (`freezed`, `json_serializable`, `injectable`): more hand-written code, but zero `build_runner` and less friction.
- Key-based cache with JSON strings instead of a relational database: simple, and enough for this scope.
- No favorites; no integration tests or golden tests.
- The app ignores the OS font size (`FixedTextScale`) to keep the layout predictable in the time available. It is a deliberate accessibility trade-off: a clamp (for example up to 1.3x) is the better long-term answer.
- Search filters a locally cached full index instead of calling the API per keystroke (details below).
- List image built from the id (see below) instead of fetching every detail.
- Light/dark theme follows the system automatically, with no manual selector.

### State management and side effects
Flow: **UI → Cubit → UseCase → Repository → DataSource**. The widget only triggers cubit methods (`loadInitial`, `loadMore`, `refresh`, `retry`) and rebuilds with `BlocBuilder`. Cubits depend on the `UseCase` abstraction, never on Dio/Hive, and pages only consume the cubit provided by the router (`BlocProvider`), so widgets never touch the service locator. Errors travel as `Failure` (`Either`), so the UI knows nothing about infrastructure exceptions. Cubits are created with `get_it` factories, so each screen gets its own instance and tests can inject mocks. `refresh` and `loadMore` share a single in-flight guard with request ids, so stale responses are discarded, and cubits never emit after being closed.

### Offline and cache
- **What is stored:** every list page, every visited detail and the search index, as JSON in a Hive box (`page_{limit}_{offset}`, `detail_{id}`, `pokemon_index`) together with `savedAt` and `schemaVersion`.
- **Strategy:** *network-first*. If the network responds, the data is shown and the cache is updated. If it fails due to network, timeout, 5xx, 408 or 429, the cache is used and the UI shows an "offline" banner while any loaded page came from the cache. A 404 or any other 4xx does not fall back to the cache.
- **Versioning/invalidation:** if `schemaVersion` changes (or the JSON is corrupt) the entry is discarded and deleted. `savedAt` is stored so a TTL can be added; today entries do not expire by time.
- **Conflicts:** remote data always wins; the cache is only served when there is no network. Since the API is read-only, there are no local writes to reconcile.
- **Limitation:** offline only works for what was previously visited online (no full prefetch). Persisted data covers text only: images rely on `cached_network_image`, which has a disk cache on mobile but only the browser HTTP cache on web, so thumbnails may be missing offline on web.
- **Search index:** PokéAPI cannot filter, so the first search downloads the full lightweight index (`/pokemon?limit=100000`, about 1300 names, roughly 60 KB), caches it in Hive with the same versioned envelope and keeps it in memory for the session. Matching (by name, partial name, number or `#25`) is a pure domain function, so search also works offline once the index was cached.
- **Resilience:** if the Hive box is corrupted at startup it is deleted and recreated.

### Flutter Web
- Different layouts by width (`ResponsiveBuilder`: mobile / tablet / desktop) and a grid with 2–5 columns; content is centered with a max width on large screens.
- Landscape supported: orientation is not locked and the detail view switches to two columns when there is room.
- `go_router` with the path URL strategy provides real URLs (`/pokemon/25`) and the browser back button. The address bar follows in-app navigation (`GoRouter.optionURLReflectsImperativeAPIs`) and deep links work: a directly opened detail shows a back button that falls back to the home screen, and invalid ids show a not-found screen. Serving the build needs an SPA fallback to `index.html`.
- The web manifest does not lock the orientation. Known gap: pull-to-refresh does not respond to mouse drags on web, so refreshing there needs a touch gesture; an explicit refresh action would be the fix.
- Desktop interaction: hover effect and click cursor on cards.
- Search: a field in the AppBar (Escape and system back close it) with a 300 ms debounce, stale-request protection and results in the same grid.
- Polish: shimmer skeletons while loading, a detail screen tinted by the Pokémon's primary type, stat bars that fill in, cards that fade in once (never replayed on scroll) and a short route transition. Entry animations are skipped when the OS asks for reduced motion, and cards, chips and stat bars expose semantic labels.
- A bottom fade (`ScrollFade`) hints that a list or detail view continues below. It only shows while there is more content, and it is skipped on desktop widths where scrollbars already signal it.
- Performance: grid built with `GridView.builder` (lazy), cached images and pagination of 20 items. When the first page does not fill a tall viewport, the next page loads automatically so infinite scroll never stalls.
- **Expected limitations:** CORS and images from another domain (the sprite comes from GitHub raw, which allows it); Hive on web uses IndexedDB, with weaker persistence guarantees than on mobile; initial bundle size. Mitigations: own proxy/CDN for images, deferred loading and the WASM renderer.

### Quality: 3 clean-code decisions
1. **Typed errors in two steps:** `DioClient` and the datasources turn Dio/Hive errors into `AppException`s, and `PokemonRepositoryImpl` maps them to the sealed `Failure` (`lib/core/error/failure.dart`), so presentation never sees infrastructure exceptions.
2. **Dependency inversion:** the remote datasource depends on `ApiClient`, not on Dio, and `DioClient` accepts an optional `Dio?`, which allows testing without a network (`test/core/dio_client_test.dart`).
3. **Small widgets, shared formatting:** `PokemonCard`, `AppErrorView`, `StatBar`, etc. in `presentation/widgets/`; name, number and stat-label formatting lives once in `presentation/formatters/pokemon_formatters.dart`, and the logic lives in the cubits. Every file is under 400 lines.

### Testing
177 tests: models (parsing of PokéAPI JSON), `DioClient` (error mapping for every Dio error type), local datasource (invalid version and corrupt JSON), repository (online saves cache, offline falls back, 404/4xx do not, 408/429 do), cubits (success, error, empty, pagination, no duplicates, retry, offline, closed cubit, stale requests after refresh), screens with mocked cubits, router (deep link, invalid id, back button), search (matcher, index caching, debounce and stale requests in the cubit, the search flow in the UI), and widgets (card, error view, responsive, skeletons, animations that play once, semantics, fixed text scale, scroll fade). I prioritized the logic where things are most likely to break: pagination and the online/offline strategy. The next tests I would add: an integration test of the list → detail flow on a real device/browser and golden tests for the cards.

### Git
Small commits per layer/task using [Conventional Commits](https://www.conventionalcommits.org/) (`feat:`, `fix:`, `refactor:`, `chore:`, `docs:`), one per reviewable unit (scaffold, data, theme/widgets, screens, DI, review fixes, README). Tests ship in the same commit as the code they cover.

### Next steps (prioritized)
1. **Cache TTL (stale-while-revalidate):** `savedAt` is already stored. Compare it with a max age (for example 24 h) in `PokemonLocalDataSourceImpl` (it already accepts an injectable clock, so it is testable), serve the stale entry immediately and refresh it in the background, then emit the updated page.
2. **Previous/next navigation in the detail view:** a `PageView` over the ids of the loaded list (or the search index) passed through the router, preloading the neighbouring details and keeping the Hero. A directly opened `/pokemon/25` would fall back to a single page.
3. **Integration and golden tests:** an `integration_test` of the list → detail → back flow with a fake `ApiClient` registered in the composition root, plus golden tests for `PokemonCard` in light and dark. Both would run in the existing CI workflow.
4. **Persisted favorites:** a `FavoritesRepository` interface in the domain, a Hive box of ids in the data layer and a `FavoritesCubit` toggling them, with a heart on the cards and a favorites filter in the list.
5. **Accessibility and theming:** replace `FixedTextScale` with a clamp (`TextScaler.clamp(maxScaleFactor: 1.3)`) and derive the card extent from the scaled text again, and add a `ThemeCubit` with a persisted light/dark/system selector.
