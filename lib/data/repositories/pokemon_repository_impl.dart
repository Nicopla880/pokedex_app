import 'package:fpdart/fpdart.dart';
import 'package:pokedex_app/core/error/exceptions.dart';
import 'package:pokedex_app/core/error/failure.dart';
import 'package:pokedex_app/core/usecase/usecase.dart';
import 'package:pokedex_app/data/datasources/pokemon_local_datasource.dart';
import 'package:pokedex_app/data/datasources/pokemon_remote_datasource.dart';
import 'package:pokedex_app/data/models/pokemon_page_model.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';
import 'package:pokedex_app/domain/entities/pokemon_detail.dart';
import 'package:pokedex_app/domain/entities/pokemon_page.dart';
import 'package:pokedex_app/domain/repositories/pokemon_repository.dart';

/// Network-first: remote → cache.
///
/// This is the second translation layer: it maps the `AppException`s thrown
/// by the data sources (already translated from Dio by `DioClient`) to
/// `Failure`s. It falls back to the cache on transient errors only.
class PokemonRepositoryImpl implements PokemonRepository {
  PokemonRepositoryImpl(this._remote, this._local);

  final PokemonRemoteDataSource _remote;
  final PokemonLocalDataSource _local;

  /// In-memory memo of the index, set after the first successful result
  /// (remote or cache). The index is effectively static during a session, so
  /// later calls return it immediately without touching network or disk.
  List<Pokemon>? _indexMemo;

  /// Shares one request between concurrent callers.
  Future<Result<List<Pokemon>>>? _indexInFlight;

  @override
  Future<Result<PokemonPage>> getPokemonPage({
    required int limit,
    required int offset,
  }) => _networkFirst(
    fetch: () async {
      final model = await _remote.getPokemonPage(limit: limit, offset: offset);
      await _tryCache(
        () => _local.cachePage(limit: limit, offset: offset, page: model),
      );
      return model.toEntity(offset: offset);
    },
    readCache: () async => (await _local.getPage(
      limit: limit,
      offset: offset,
    ))?.toEntity(offset: offset, fromCache: true),
  );

  @override
  Future<Result<PokemonDetail>> getPokemonDetail(int id) => _networkFirst(
    fetch: () async {
      final model = await _remote.getPokemonDetail(id);
      await _tryCache(() => _local.cacheDetail(model));
      return model.toEntity();
    },
    readCache: () async =>
        (await _local.getDetail(id))?.toEntity(fromCache: true),
  );

  @override
  Future<Result<List<Pokemon>>> getPokemonIndex() {
    final memo = _indexMemo;
    if (memo != null) return Future.value(right(memo));
    return _indexInFlight ??= _loadIndex().whenComplete(
      () => _indexInFlight = null,
    );
  }

  Future<Result<List<Pokemon>>> _loadIndex() async {
    final result = await _networkFirst<List<Pokemon>>(
      fetch: () async {
        final model = await _remote.getPokemonIndex();
        await _tryCache(() => _local.cacheIndex(model));
        return _toEntities(model);
      },
      readCache: () async {
        final model = await _local.getIndex();
        return model == null ? null : _toEntities(model);
      },
    );
    result.map((index) => _indexMemo = index);
    return result;
  }

  List<Pokemon> _toEntities(PokemonPageModel model) =>
      List.unmodifiable(model.results.map((e) => e.toEntity()));

  Future<Result<T>> _networkFirst<T>({
    required Future<T> Function() fetch,
    required Future<T?> Function() readCache,
  }) async {
    try {
      return right(await fetch());
    } on NotFoundException {
      return left(const NotFoundFailure());
    } on NetworkException {
      return await _fallback(readCache, const NetworkFailure());
    } on ServerException catch (e) {
      if (_isTransient(e.statusCode)) {
        return await _fallback(readCache, const ServerFailure());
      }
      return left(const ServerFailure());
    }
  }

  /// Transient errors may succeed later, so stale cached data is better than
  /// an error: no status, 5xx, 408 (request timeout) and 429 (rate limited).
  /// Other 4xx (400, 403, ...) are client/contract errors that cached data
  /// would only hide.
  bool _isTransient(int? status) =>
      status == null || status >= 500 || status == 408 || status == 429;

  /// A failure to save to the cache must not invalidate a successful remote response.
  Future<void> _tryCache(Future<void> Function() save) async {
    try {
      await save();
    } on CacheException {
      // Intentionally ignored.
    }
  }

  Future<Result<T>> _fallback<T>(
    Future<T?> Function() readCache,
    Failure failure,
  ) async {
    try {
      final cached = await readCache();
      return cached == null ? left(failure) : right(cached);
    } on CacheException {
      return left(failure);
    }
  }
}
