# Pokédex — Prueba técnica Flutter (Mobile + Web)

Pokédex con listado paginado, detalle y soporte offline sobre [PokéAPI](https://pokeapi.co/).

## Cómo correrlo

```bash
flutter pub get
flutter run                  # iOS / Android (dispositivo o emulador)
flutter run -d chrome        # Web
flutter test                 # tests unitarios y de widgets
dart analyze                 # very_good_analysis
```

No usa generación de código: no hace falta `build_runner`.

## Stack

| Tema | Paquete |
|---|---|
| Estado | `flutter_bloc` (Cubit) |
| Red | `dio` (envuelto en `DioClient`) |
| DI | `get_it` (registro manual) |
| Caché local | `hive_ce` |
| Errores | `fpdart` (`Either<Failure, T>`) |
| Navegación | `go_router` |
| Imágenes | `cached_network_image` |
| Lint | `very_good_analysis` |
| Tests | `flutter_test`, `bloc_test`, `mocktail` |

## Estructura

```
lib/
  core/          # DioClient, errores, constantes, DI, UseCase base
  domain/        # entidades, interfaz PokemonRepository, use cases (Dart puro)
  data/          # modelos (fromJson/toJson a mano), datasources remoto/local, repo impl
  presentation/
    theme/       # AppTheme, colores, spacing, radios
    widgets/     # componentes reutilizables + breakpoints responsive
    router/      # go_router
    pokedex/     # cubit + página + widgets del listado
    detail/      # cubit + página + widgets del detalle
```

Dependencias: `presentation → domain ← data`. El dominio no conoce Flutter, Dio ni Hive.

## Preguntas del challenge

### Arquitectura y escalabilidad
Clean Architecture en tres capas (domain / data / presentation). El dominio define contratos (`PokemonRepository`, use cases) y la capa data los implementa, así que se puede cambiar la API, la base local o la UI sin tocar el resto. Agregar una feature nueva (ej. favoritos, búsqueda) implica sumar entidades, un use case y un cubit sin modificar lo existente. Como la lógica vive fuera de los widgets, la misma base sirve para mobile y web. Elegí estructura por capa y no por feature porque hay una sola feature real; con más features migraría a `features/<nombre>/{domain,data,presentation}`.

### Trade-offs por el timebox de 1 día
- Sin codegen (`freezed`, `json_serializable`, `injectable`): más código a mano, pero cero `build_runner` y menos fricción.
- Caché por clave con JSON en strings en lugar de una base relacional: simple, suficiente para este alcance.
- Sin búsqueda ni favoritos; sin tests de integración ni golden tests.
- Imagen del listado armada desde el id (ver abajo) en lugar de pedir cada detalle.
- Tema claro/oscuro automático según el sistema, sin selector manual.

### Gestión de estado y side-effects
Flujo: **UI → Cubit → UseCase → Repository → DataSource**. El widget solo dispara métodos del cubit (`loadInitial`, `loadMore`, `refresh`, `retry`) y se redibuja con `BlocBuilder`. El cubit depende de use cases (interfaces del dominio), nunca de Dio/Hive. Los errores viajan como `Failure` (`Either`), así la UI no conoce excepciones de infraestructura. Los cubits se inyectan con `get_it` como factory, por lo que cada pantalla tiene su instancia y los tests pueden inyectar mocks. El desacople entre capas se garantiza porque cada capa depende de abstracciones.

### Offline y caché
- **Qué se guarda:** cada página del listado y cada detalle consultado, como JSON en una box de Hive (`page_{limit}_{offset}`, `detail_{id}`) junto con `savedAt` y `schemaVersion`.
- **Estrategia:** *network-first*. Si la red responde, se muestra y se actualiza la caché. Si falla por red, timeout o 5xx, se usa la caché y la UI muestra un banner "sin conexión". Un 404 no cae a caché.
- **Versionado/invalidación:** si cambia `schemaVersion` (o el JSON está corrupto) la entrada se descarta y se borra. Se guarda `savedAt` para poder sumar un TTL; hoy no expira por tiempo.
- **Conflictos:** gana siempre el dato remoto; la caché solo se sirve cuando no hay red. Como la API es de solo lectura no hay escrituras locales que reconciliar.
- **Limitación:** solo hay offline para lo que se visitó antes online (no hay precarga completa).

### Flutter Web
- Layouts distintos por ancho (`ResponsiveBuilder`: mobile / tablet / desktop) y grilla con 2–5 columnas; el contenido se centra con ancho máximo en pantallas grandes.
- Landscape soportado: no se bloquea la orientación y el detalle pasa a dos columnas cuando hay espacio.
- `go_router` da URLs reales (`/pokemon/25`), botón atrás del navegador y deep links.
- Interacción desktop: cursor de mouse y efecto hover en las cards.
- Performance: grilla con `GridView.builder` (lazy), imágenes cacheadas y paginación de 20 ítems.
- **Limitaciones previstas:** CORS e imágenes desde otro dominio (el sprite viene de GitHub raw, que lo permite); Hive en web usa IndexedDB, con menos garantías de persistencia que en mobile; el tamaño inicial del bundle. Mitigaciones: proxy/CDN propio para imágenes, deferred loading y renderer WASM.

### Calidad: 3 decisiones de código limpio
1. **Errores tipados:** `Failure` es una `sealed class` (`lib/core/error/failure.dart`) y el repositorio traduce las excepciones de Dio/Hive en `PokemonRepositoryImpl`, así presentation no ve excepciones de infraestructura.
2. **Inyección y constructores:** `DioClient` acepta un `Dio?` opcional y los datasources reciben sus dependencias por constructor, lo que permite testear sin red (`test/core/dio_client_test.dart`).
3. **Widgets chicos y sin lógica:** `PokemonCard`, `AppErrorView`, `StatBar`, etc. en `presentation/widgets/`; las pantallas se dividen en widgets bajo 400 líneas y la lógica está en los cubits.

### Testing
50 tests: modelos (parseo de JSON reales de PokéAPI), `DioClient` (mapeo de errores), datasource local (versión inválida y JSON corrupto), repositorio (online guarda caché, offline usa caché, sin caché falla, 404), cubits (éxito, error, vacío, paginación, sin duplicados, retry, offline) y widgets base (card, error view, responsive). Prioricé la lógica donde más puede romperse: paginación y estrategia online/offline. Los próximos tests que agregaría: widget tests de `PokedexPage`/`DetailPage` con cubit mockeado, y un test de integración del flujo listado → detalle.

### Git
Commits chicos por capa/tarea con [Conventional Commits](https://www.conventionalcommits.org/) (`feat:`, `test:`, `chore:`, `docs:`), uno por unidad revisable (scaffold, dominio, data, tema/widgets, pantallas, DI, README).

### Pendientes (priorizados)
1. **TTL de caché:** usar `savedAt` para refrescar entradas viejas en segundo plano.
2. **Búsqueda por nombre/id:** endpoint de detalle directo + filtro local sobre lo cacheado.
3. **Tests de widgets de las pantallas e integración.**
4. **Favoritos persistidos** en una box aparte.
5. **Selector de tema y accesibilidad** (semántica, tamaños de fuente grandes).
