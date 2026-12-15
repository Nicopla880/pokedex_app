# Pokédex — Flutter Technical Challenge (Mobile + Web)

Pokédex with a paginated list, detail view and offline support on top of [PokéAPI](https://pokeapi.co/).

## How to run

```bash
flutter pub get
flutter run                  # iOS / Android (device or emulator)
flutter run -d chrome        # Web
flutter test                 # unit and widget tests
dart analyze                 # very_good_analysis
```

No code generation is used: `build_runner` is not needed.

## Stack

| Topic | Package |
|---|---|
| State | `flutter_bloc` (Cubit) |
| Networking | `dio` (wrapped in `DioClient`) |
| DI | `get_it` (manual registration) |
| Local cache | `hive_ce` |
| Errors | `fpdart` (`Either<Failure, T>`) |
| Navigation | `go_router` |
| Images | `cached_network_image` |
| Lint | `very_good_analysis` |
| Tests | `flutter_test`, `bloc_test`, `mocktail` |

## Structure

```
lib/
  core/          # DioClient, errors, constants, DI, base UseCase
  domain/        # entities, PokemonRepository interface, use cases (pure Dart)
  data/          # models (hand-written fromJson/toJson), remote/local datasources, repo impl
  presentation/
    theme/       # AppTheme, colors, spacing, radii
    widgets/     # reusable components + responsive breakpoints
    router/      # go_router
    pokedex/     # cubit + page + list widgets
    detail/      # cubit + page + detail widgets
```

Dependencies: `presentation → domain ← data`. The domain knows nothing about Flutter, Dio or Hive.

## Challenge questions

### Architecture and scalability
Clean Architecture in three layers (domain / data / presentation). The domain defines contracts (`PokemonRepository`, use cases) and the data layer implements them, so the API, the local storage or the UI can be swapped without touching the rest. Adding a new feature (e.g. favorites, search) means adding entities, a use case and a cubit without modifying existing code. Since the logic lives outside the widgets, the same codebase serves mobile and web. I chose a layer-based structure rather than a feature-based one because there is only one real feature; with more features I would migrate to `features/<name>/{domain,data,presentation}`.

### Trade-offs due to the 1-day timebox
- No codegen (`freezed`, `json_serializable`, `injectable`): more hand-written code, but zero `build_runner` and less friction.
- Key-based cache with JSON strings instead of a relational database: simple, and enough for this scope.
- No search or favorites; no integration tests or golden tests.
- List image built from the id (see below) instead of fetching every detail.
- Light/dark theme follows the system automatically, with no manual selector.

### State management and side effects
Flow: **UI → Cubit → UseCase → Repository → DataSource**. The widget only triggers cubit methods (`loadInitial`, `loadMore`, `refresh`, `retry`) and rebuilds with `BlocBuilder`. The cubit depends on use cases (domain interfaces), never on Dio/Hive. Errors travel as `Failure` (`Either`), so the UI knows nothing about infrastructure exceptions. Cubits are injected with `get_it` as factories, so each screen gets its own instance and tests can inject mocks. Decoupling between layers is ensured because each layer depends on abstractions.

### Offline and cache
- **What is stored:** every list page and every visited detail, as JSON in a Hive box (`page_{limit}_{offset}`, `detail_{id}`) together with `savedAt` and `schemaVersion`.
- **Strategy:** *network-first*. If the network responds, the data is shown and the cache is updated. If it fails due to network, timeout or 5xx, the cache is used and the UI shows an "offline" banner. A 404 does not fall back to the cache.
- **Versioning/invalidation:** if `schemaVersion` changes (or the JSON is corrupt) the entry is discarded and deleted. `savedAt` is stored so a TTL can be added; today entries do not expire by time.
- **Conflicts:** remote data always wins; the cache is only served when there is no network. Since the API is read-only, there are no local writes to reconcile.
- **Limitation:** offline only works for what was previously visited online (no full prefetch).

### Flutter Web
- Different layouts by width (`ResponsiveBuilder`: mobile / tablet / desktop) and a grid with 2–5 columns; content is centered with a max width on large screens.
- Landscape supported: orientation is not locked and the detail view switches to two columns when there is room.
- `go_router` provides real URLs (`/pokemon/25`), browser back button and deep links.
- Desktop interaction: mouse cursor and hover effect on cards.
- Performance: grid built with `GridView.builder` (lazy), cached images and pagination of 20 items.
- **Expected limitations:** CORS and images from another domain (the sprite comes from GitHub raw, which allows it); Hive on web uses IndexedDB, with weaker persistence guarantees than on mobile; initial bundle size. Mitigations: own proxy/CDN for images, deferred loading and the WASM renderer.

### Quality: 3 clean-code decisions
1. **Typed errors:** `Failure` is a `sealed class` (`lib/core/error/failure.dart`) and the repository translates Dio/Hive exceptions in `PokemonRepositoryImpl`, so presentation never sees infrastructure exceptions.
2. **Injection and constructors:** `DioClient` accepts an optional `Dio?` and the datasources receive their dependencies through the constructor, which allows testing without a network (`test/core/dio_client_test.dart`).
3. **Small, logic-free widgets:** `PokemonCard`, `AppErrorView`, `StatBar`, etc. in `presentation/widgets/`; screens are split into widgets under 400 lines and the logic lives in the cubits.

### Testing
54 tests: models (parsing of real PokéAPI JSON), `DioClient` (error mapping), local datasource (invalid version and corrupt JSON), repository (online saves cache, offline uses cache, no cache fails, 404), cubits (success, error, empty, pagination, no duplicates, retry, offline) and base widgets (card, error view, responsive). I prioritized the logic where things are most likely to break: pagination and the online/offline strategy. The next tests I would add: widget tests for `PokedexPage`/`DetailPage` with a mocked cubit, and an integration test of the list → detail flow.

### Git
Small commits per layer/task using [Conventional Commits](https://www.conventionalcommits.org/) (`feat:`, `test:`, `chore:`, `docs:`), one per reviewable unit (scaffold, domain, data, theme/widgets, screens, DI, README).

### Next steps (prioritized)
1. **Cache TTL:** use `savedAt` to refresh stale entries in the background.
2. **Search by name/id:** direct detail endpoint + local filter over cached data.
3. **Widget tests for the screens, and integration tests.**
4. **Persisted favorites** in a separate box.
5. **Theme selector and accessibility** (semantics, large font sizes).
